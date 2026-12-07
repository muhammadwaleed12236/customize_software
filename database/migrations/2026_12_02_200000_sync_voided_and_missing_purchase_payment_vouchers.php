<?php

use App\Models\Account;
use App\Models\AccountLedgerEntry;
use App\Models\PaymentVoucher;
use App\Models\Purchase;
use App\Models\VendorLedger;
use App\Services\VoucherService;
use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    /**
     * Reconcile purchases with voided or missing PaymentVouchers and sync ledgers.
     */
    public function up(): void
    {
        DB::transaction(function () {
            $affectedVendorPairs = [];
            $affectedAccountIds = [];

            // 1. Sync purchases whose linked PaymentVoucher(s) were voided
            $voidedPvs = PaymentVoucher::where('status', 'voided')->get();
            foreach ($voidedPvs as $pv) {
                $invoiceNo = $this->extractPurchaseInvoiceNo($pv);
                if (!$invoiceNo) {
                    continue;
                }

                $purchase = $this->findPurchase((int)($pv->branch_id ?? 0), $invoiceNo);
                if (!$purchase) {
                    continue;
                }

                // Delete any leftover VendorLedger payment rows for this voided voucher/purchase
                $deletedTagged = VendorLedger::where('transaction_type', 'payment')
                    ->where('description', 'like', "%[{$pv->pvid}]%")
                    ->delete();

                $activePaid = $this->sumActivePurchaseVouchers($purchase);
                if ($deletedTagged === 0 && $activePaid <= 0.0) {
                    VendorLedger::where('reference_id', (string)$purchase->id)
                        ->where('transaction_type', 'payment')
                        ->delete();
                }

                $netAmount = (float)$purchase->net_amount;
                $newPaid = max(0.0, min($netAmount, $activePaid));
                $newDue = max(0.0, $netAmount - $newPaid);

                if (abs((float)$purchase->paid_amount - $newPaid) > 0.01 || abs((float)$purchase->due_amount - $newDue) > 0.01) {
                    $purchase->paid_amount = $newPaid;
                    $purchase->due_amount = $newDue;
                    $purchase->save();
                }

                if ($purchase->vendor_id) {
                    $key = ((int)$purchase->vendor_id) . ':' . ((int)($purchase->branch_id ?? 0));
                    $affectedVendorPairs[$key] = [(int)$purchase->vendor_id, (int)($purchase->branch_id ?? 0)];
                }
            }

            // 2. Restore missing PaymentVoucher + AccountLedgerEntry for active paid purchases
            $paidPurchases = Purchase::whereNull('deleted_at')
                ->where('paid_amount', '>', 0)
                ->get();

            foreach ($paidPurchases as $purchase) {
                $invoiceNo = (string)$purchase->invoice_no;
                if ($invoiceNo === '') {
                    continue;
                }

                $branchId = (int)($purchase->branch_id ?? 1);
                $hasAnyPv = PaymentVoucher::where('branch_id', $branchId)
                    ->where(function ($q) use ($invoiceNo) {
                        $q->where('remarks', 'Payment for Purchase Invoice: ' . $invoiceNo)
                          ->orWhere('remarks', 'like', 'Payment for Purchase Invoice: ' . $invoiceNo . ' (%')
                          ->orWhere('reference_no', $invoiceNo)
                          ->orWhere('reference_no', 'like', '%"' . $invoiceNo . '"%');
                    })
                    ->exists();

                if ($hasAnyPv) {
                    continue;
                }

                // Find Cash in Hand account for this branch
                $cashAccount = Account::where('branch_id', $branchId)
                    ->where('title', 'like', '%cash in hand%')
                    ->first();
                if (!$cashAccount) {
                    $cashAccount = Account::where('branch_id', $branchId)
                        ->where('head_id', 1)
                        ->first();
                }
                if (!$cashAccount) {
                    continue;
                }

                $paidAmount = (float)$purchase->paid_amount;
                $purchaseDateYmd = $purchase->purchase_date
                    ? \Carbon\Carbon::parse($purchase->purchase_date)->format('Y-m-d')
                    : now()->format('Y-m-d');
                $entryDateYmd = $purchase->updated_at
                    ? \Carbon\Carbon::parse($purchase->updated_at)->format('Y-m-d')
                    : $purchaseDateYmd;

                $pvid = PaymentVoucher::generateInvoiceNo();
                $pv = PaymentVoucher::create([
                    'pvid'             => $pvid,
                    'branch_id'        => $branchId,
                    'receipt_date'     => $purchaseDateYmd,
                    'entry_date'       => $entryDateYmd,
                    'type'             => $purchase->vendor_id ? 'vendor' : 'local_market',
                    'party_id'         => $purchase->vendor_id ? (string)$purchase->vendor_id : null,
                    'remarks'          => 'Payment for Purchase Invoice: ' . $invoiceNo,
                    'narration_id'     => json_encode(['1']),
                    'reference_no'     => json_encode([$invoiceNo]),
                    'row_account_head' => json_encode([(int)($cashAccount->head_id ?? 1)]),
                    'row_account_id'   => json_encode([(string)$cashAccount->id]),
                    'discount_value'   => json_encode([0]),
                    'amount'           => json_encode([$paidAmount]),
                    'total_amount'     => $paidAmount,
                    'status'           => 'active',
                    'processed'        => 1,
                ]);

                VoucherService::postLedgerEntry(
                    (int)$cashAccount->id,
                    'payment',
                    $pvid,
                    $pv->id,
                    $purchaseDateYmd,
                    'Payment for Purchase Invoice: ' . $invoiceNo,
                    0,
                    $paidAmount,
                    null,
                    true,
                    false
                );

                $affectedAccountIds[(int)$cashAccount->id] = (int)$cashAccount->id;

                if ($purchase->vendor_id) {
                    $key = ((int)$purchase->vendor_id) . ':' . $branchId;
                    $affectedVendorPairs[$key] = [(int)$purchase->vendor_id, $branchId];
                }
            }

            foreach ($affectedVendorPairs as [$vId, $vBr]) {
                VoucherService::recalculateVendorLedger($vId, $vBr);
            }
            foreach ($affectedAccountIds as $accId) {
                AccountLedgerEntry::recalculateRunningBalance($accId);
            }
        });
    }

    public function down(): void
    {
        // Data reconciliation migration — non-destructive no-op on rollback.
    }

    private function extractPurchaseInvoiceNo(PaymentVoucher $pv): ?string
    {
        if (!empty($pv->remarks) && preg_match('/Purchase\s+(?:Invoice|Inv\s*#?):\s*([A-Za-z0-9\-]+)/i', (string)$pv->remarks, $m)) {
            return trim($m[1]);
        }
        foreach (VoucherService::safeDecodeArray($pv->reference_no) as $ref) {
            $refStr = trim((string)$ref);
            if (preg_match('/^P-INV-[A-Za-z0-9\-]+$/i', $refStr)) {
                return $refStr;
            }
        }
        return null;
    }

    private function findPurchase(int $branchId, string $invoiceNo): ?Purchase
    {
        if ($branchId > 0) {
            $scoped = Purchase::whereNull('deleted_at')
                ->where('branch_id', $branchId)
                ->where('invoice_no', $invoiceNo)
                ->first();
            if ($scoped) {
                return $scoped;
            }
        }
        return Purchase::whereNull('deleted_at')
            ->where('invoice_no', $invoiceNo)
            ->first();
    }

    private function sumActivePurchaseVouchers(Purchase $purchase): float
    {
        $invoiceNo = (string)$purchase->invoice_no;
        return (float)PaymentVoucher::where('branch_id', (int)$purchase->branch_id)
            ->where(function ($q) {
                $q->whereNull('status')->orWhere('status', '!=', 'voided');
            })
            ->where(function ($q) use ($invoiceNo) {
                $q->where('remarks', 'Payment for Purchase Invoice: ' . $invoiceNo)
                  ->orWhere('remarks', 'like', 'Payment for Purchase Invoice: ' . $invoiceNo . ' (%')
                  ->orWhere('reference_no', $invoiceNo)
                  ->orWhere('reference_no', 'like', '%"' . $invoiceNo . '"%');
            })
            ->sum('total_amount');
    }
};
