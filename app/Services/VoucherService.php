<?php

namespace App\Services;

use App\Models\Customer;
use App\Models\CustomerLedger;
use App\Models\Vendor;
use App\Models\VendorLedger;
use App\Models\Account;
use App\Models\AccountLedgerEntry;
use App\Models\ReceiptsVoucher;
use App\Models\PaymentVoucher;
use App\Models\ExpenseVoucher;
use App\Models\JournalVoucher;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Log;
use Carbon\Carbon;

class VoucherService
{
    public static string $lastError = '';

    /**
     * Safely delete AccountLedgerEntry rows belonging to a specific voucher without
     * colliding on voucher_id across voucher types/prefixes (e.g. RET-, DSR-, IBP-, IBR-)
     * or raw user reference_no strings (e.g. "UBL", "V # 1576").
     *
     * @return int[] Affected account IDs (already deduplicated, including $knownAccountIds)
     */
    private static function deleteVoucherLedgerEntries(
        string $voucherType,
        string $voucherNo,
        ?int $voucherId = null,
        array $knownAccountIds = []
    ): array {
        $validVoucherTypes = ['opening_balance', 'receipt', 'payment', 'expense', 'manual'];
        $cleanType = in_array($voucherType, $validVoucherTypes) ? $voucherType : 'manual';

        $allowedTypes = [$cleanType];
        if ($cleanType !== 'manual' && !empty($voucherNo)) {
            // Also clean any legacy manual reversal entries tagged with the exact voucher_no
            $allowedTypes[] = 'manual';
        }

        $query = AccountLedgerEntry::where(function ($q) use ($cleanType, $allowedTypes, $voucherNo, $voucherId) {
            if (!empty($voucherNo)) {
                $q->where(function ($q1) use ($allowedTypes, $voucherNo) {
                    $q1->where('voucher_no', $voucherNo)
                       ->whereIn('voucher_type', $allowedTypes);
                });
            }

            // Never match bare voucher_id across different prefixes like RET-11 vs PVID-011
            if ($voucherId) {
                $q->orWhere(function ($q2) use ($cleanType, $voucherNo, $voucherId) {
                    $q2->where('voucher_type', $cleanType)
                       ->where('voucher_id', $voucherId)
                       ->where(function ($q3) use ($voucherNo) {
                           $q3->whereNull('voucher_no')
                              ->orWhere('voucher_no', '');
                           if (!empty($voucherNo)) {
                               $q3->orWhere('voucher_no', $voucherNo);
                           }
                       });
                });
            }
        });

        $existingAccIds = (clone $query)->pluck('account_id')->toArray();
        $query->delete();

        return array_values(array_unique(array_filter(array_map('intval', array_merge($knownAccountIds, $existingAccIds)))));
    }

    /**
     * If a PaymentVoucher was auto-generated from a Purchase, remove its Purchase-linked VendorLedger payment rows
     * using the [PVID-xxx] tag (or exact single-payment amount fallback for legacy rows).
     *
     * @return int[] Affected vendor IDs
     */
    private static function cleanPurchaseLinkedVendorLedgers(PaymentVoucher $voucher, string $pvid, array $fallbackVendorIds = []): array
    {
        $affectedVendorIds = [];

        $tagged = VendorLedger::where('transaction_type', 'payment')
            ->where('description', 'like', "%[{$pvid}]%")
            ->get();

        if ($tagged->isNotEmpty()) {
            foreach ($tagged as $vl) {
                $affectedVendorIds[] = (int)$vl->vendor_id;
                $vl->delete();
            }
            return array_values(array_unique(array_filter($affectedVendorIds)));
        }

        // Legacy Purchase PV fallback: match by Purchase invoice_no in remarks/reference_no (branch-aware)
        $purchase = self::findLinkedPurchaseForVoucher($voucher);
        if ($purchase && $purchase->vendor_id) {
            $candidates = VendorLedger::where('vendor_id', $purchase->vendor_id)
                ->where('reference_id', (string)$purchase->id)
                ->where('transaction_type', 'payment')
                ->get();

            $pvTotal = (float)$voucher->total_amount;
            $candSum = (float)$candidates->sum('debit_amount');

            if ($candidates->isNotEmpty() && abs($candSum - $pvTotal) <= 0.05) {
                foreach ($candidates as $vl) {
                    $affectedVendorIds[] = (int)$vl->vendor_id;
                    $vl->delete();
                }
            } else {
                foreach ($candidates as $vl) {
                    if (abs((float)$vl->debit_amount - $pvTotal) <= 0.05) {
                        $affectedVendorIds[] = (int)$vl->vendor_id;
                        $vl->delete();
                        break;
                    }
                }
            }
        }

        return array_values(array_unique(array_filter(array_merge($affectedVendorIds, $fallbackVendorIds))));
    }

    /**
     * Find a non-deleted Purchase linked to a PaymentVoucher via remarks or reference_no.
     */
    private static function findLinkedPurchaseForVoucher(PaymentVoucher $voucher): ?\App\Models\Purchase
    {
        $invoiceNo = null;
        if (!empty($voucher->remarks) && preg_match('/Purchase\s+(?:Invoice|Inv\s*#?):\s*([A-Za-z0-9\-]+)/i', (string)$voucher->remarks, $m)) {
            $invoiceNo = trim($m[1]);
        }

        if (!$invoiceNo) {
            foreach (self::safeDecodeArray($voucher->reference_no) as $ref) {
                $refStr = trim((string)$ref);
                if (preg_match('/^P-INV-[A-Za-z0-9\-]+$/i', $refStr)) {
                    $invoiceNo = $refStr;
                    break;
                }
            }
        }

        if (!$invoiceNo) {
            return null;
        }

        $branchId = (int)($voucher->branch_id ?? 0);
        if ($branchId > 0) {
            $scoped = \App\Models\Purchase::whereNull('deleted_at')
                ->where('branch_id', $branchId)
                ->where('invoice_no', $invoiceNo)
                ->first();
            if ($scoped) {
                return $scoped;
            }
        }

        return \App\Models\Purchase::whereNull('deleted_at')
            ->where('invoice_no', $invoiceNo)
            ->first();
    }

    /**
     * Keep linked Purchase paid_amount / due_amount in sync when its PaymentVoucher is voided or unvoided.
     */
    private static function syncLinkedPurchaseOnVoucherChange(PaymentVoucher $voucher, float $amountDelta): void
    {
        $purchase = self::findLinkedPurchaseForVoucher($voucher);
        if (!$purchase) {
            return;
        }

        $netAmount = (float)$purchase->net_amount;
        $newPaid = max(0.0, min($netAmount, (float)$purchase->paid_amount + $amountDelta));
        $newDue  = max(0.0, $netAmount - $newPaid);

        $purchase->paid_amount = $newPaid;
        $purchase->due_amount  = $newDue;
        $purchase->save();
    }

    /* =========================================================================
     * 1. RECEIPTS VOUCHER (CRV / BRV)
     * ========================================================================= */

    /**
     * Reverse a Receipt Voucher completely.
     * Cleanly removes ledger entries and recalculates party & account balances.
     */
    public static function reverseReceiptVoucher(ReceiptsVoucher $voucher, $userId, bool $isVoid = true): bool
    {
        DB::beginTransaction();
        try {
            $totalAmount = (float) $voucher->total_amount;
            $rvid        = (string) $voucher->rvid;
            $branchId    = (int)($voucher->branch_id ?? (auth()->check() ? auth()->user()->branch_id : 1));

            // 1. REVERSE ACCOUNT SIDE: Extract accounts and delete AccountLedgerEntry strictly for this receipt voucher
            $accounts = self::safeDecodeArray($voucher->row_account_id);
            if (empty($accounts) && !empty($voucher->row_account_id) && is_numeric($voucher->row_account_id)) {
                $accounts = [(int)$voucher->row_account_id];
            }

            $affectedAccountIds = self::deleteVoucherLedgerEntries('receipt', $rvid, $voucher->id ?: null, $accounts);

            // 2. REVERSE PARTY SIDE (Clean delete of customer/vendor ledgers and recalculation)
            $partyIds     = self::safeDecodeArray($voucher->party_id);
            $partyTypes   = self::safeDecodeArray($voucher->type);
            $partyAmounts = self::safeDecodeArray($voucher->party_amount);

            if (empty($partyIds) && !empty($voucher->party_id)) {
                $partyIds     = [$voucher->party_id];
                $partyTypes   = [$voucher->type];
                $partyAmounts = [(float)$voucher->total_amount];
            }

            // Collect & delete ALL customer/vendor ledger rows referencing $rvid (even if party changed earlier)
            $affectedCustomerIds = CustomerLedger::where('reference_id', $rvid)->pluck('customer_id')->toArray();
            CustomerLedger::where('reference_id', $rvid)->delete();

            $affectedVendorRows = VendorLedger::where('reference_id', $rvid)->get(['vendor_id', 'branch_id']);
            VendorLedger::where('reference_id', $rvid)->delete();

            foreach ($partyIds as $idx => $pId) {
                if (!$pId) continue;
                $pType = $partyTypes[$idx] ?? ($partyTypes[0] ?? 'customer');
                if ($pType === 'customer' || $pType === 'walkin' || $pType === 'SALE_RECEIPT') {
                    $affectedCustomerIds[] = (int)$pId;
                } elseif ($pType === 'vendor') {
                    $affectedVendorRows->push((object)['vendor_id' => (int)$pId, 'branch_id' => $branchId]);
                } elseif (is_numeric($pType) || is_numeric($pId)) {
                    $affectedAccountIds[] = (int)(is_numeric($pId) ? $pId : $pType);
                }
            }

            foreach (array_unique(array_filter(array_map('intval', $affectedCustomerIds))) as $cId) {
                self::recalculateCustomerLedger($cId);
            }
            $vendorPairs = [];
            foreach ($affectedVendorRows as $vr) {
                $key = ((int)$vr->vendor_id) . ':' . ((int)($vr->branch_id ?? 0));
                $vendorPairs[$key] = [(int)$vr->vendor_id, (int)($vr->branch_id ?? 0)];
            }
            foreach ($vendorPairs as [$vId, $vBr]) {
                self::recalculateVendorLedger($vId, $vBr);
            }

            // Recalculate running balance for affected accounts
            foreach (array_unique(array_filter(array_map('intval', $affectedAccountIds))) as $accId) {
                AccountLedgerEntry::recalculateRunningBalance($accId);
            }

            // 3. Mark Voucher Status
            if ($isVoid) {
                $voucher->processed = 0;
                $voucher->status    = 'voided';
                $voucher->save();
            }

            DB::commit();
            return true;
        } catch (\Exception $e) {
            DB::rollBack();
            self::$lastError = $e->getMessage();
            Log::error("Receipt Voucher Reversal Error: " . $e->getMessage());
            return false;
        }
    }

    /**
     * Post ledger entries for a Receipt Voucher.
     * Supports both single party and multi-party rows.
     */
    public static function applyReceiptVoucher(ReceiptsVoucher $voucher, array $data, $userId): bool
    {
        $totalAmount = (float)($data['total_amount'] ?? $voucher->total_amount);
        $rvid        = (string)$voucher->rvid;
        $branchId    = (int)($data['branch_id'] ?? $voucher->branch_id ?? 1);
        $receiptDate = $data['receipt_date'] ?? $voucher->receipt_date ?? now()->toDateString();
        $remarks     = $data['remarks'] ?? $voucher->remarks ?? '';

        // Clear any existing ledger rows strictly belonging to this voucher (idempotent safety)
        $affectedAccountIds = self::deleteVoucherLedgerEntries('receipt', $rvid, $voucher->id ?: null);

        $affectedCustomerIds = CustomerLedger::where('reference_id', $rvid)->pluck('customer_id')->toArray();
        CustomerLedger::where('reference_id', $rvid)->delete();

        $affectedVendorRows = VendorLedger::where('reference_id', $rvid)->get(['vendor_id', 'branch_id']);
        VendorLedger::where('reference_id', $rvid)->delete();

        // Decode Party arrays
        $partyIds = is_array($data['party_id'] ?? null)
            ? $data['party_id']
            : (is_array($data['vendor_id'] ?? null) ? $data['vendor_id'] : self::safeDecodeArray($voucher->party_id));

        $partyTypes = is_array($data['party_type'] ?? null)
            ? $data['party_type']
            : (is_array($data['vendor_type'] ?? null)
                ? $data['vendor_type']
                : (is_array($data['type'] ?? null) ? $data['type'] : self::safeDecodeArray($voucher->type)));

        $partyAmounts = is_array($data['party_amount'] ?? null)
            ? $data['party_amount']
            : self::safeDecodeArray($voucher->party_amount);

        $partyDescriptions = is_array($data['party_description'] ?? null)
            ? $data['party_description']
            : (isset($voucher->party_description) ? self::safeDecodeArray($voucher->party_description) : []);

        if (empty($partyIds) && !empty($voucher->party_id)) {
            $partyIds     = [$voucher->party_id];
            $partyTypes   = [$voucher->type];
            $partyAmounts = [(float)$voucher->total_amount];
        }

        // 1. PARTY SIDE POSTING (CREDIT)
        foreach ($partyIds as $idx => $partyId) {
            if (!$partyId) continue;
            $partyType   = $partyTypes[$idx] ?? ($partyTypes[0] ?? 'customer');
            $partyAmount = isset($partyAmounts[$idx]) && is_numeric($partyAmounts[$idx])
                ? (float)$partyAmounts[$idx]
                : (count($partyIds) === 1 ? $totalAmount : 0);
            $pDesc = trim((string)($partyDescriptions[$idx] ?? ''));

            if ($partyAmount <= 0) continue;

            if ($partyType === 'customer' || $partyType === 'walkin' || $partyType === 'SALE_RECEIPT') {
                $lastLedger = CustomerLedger::where('customer_id', $partyId)
                    ->orderByRaw("COALESCE(created_at, '1970-01-01') DESC")
                    ->orderBy('id', 'desc')
                    ->first();

                $customer        = Customer::find($partyId);
                $previousBalance = $lastLedger ? (float)$lastLedger->closing_balance : (float)($customer->opening_balance ?? 0);

                CustomerLedger::create([
                    'customer_id'      => $partyId,
                    'admin_or_user_id' => $userId,
                    'previous_balance' => $previousBalance,
                    'opening_balance'  => $customer->opening_balance ?? 0,
                    'total_debit'      => 0,
                    'total_credit'     => $partyAmount,
                    'closing_balance'  => $previousBalance - $partyAmount,
                    'transaction_type' => 'receipt',
                    'reference_id'     => $rvid,
                    'description'      => "Receipt Voucher #{$rvid}" . ($remarks ? " - {$remarks}" : ""),
                    'created_at'       => !empty($voucher->receipt_date) ? (Carbon::parse($voucher->receipt_date)->isToday() ? now() : Carbon::parse($voucher->receipt_date)->setTime(12, 0, 0)) : now(),
                ]);

                $affectedCustomerIds[] = (int)$partyId;
            } elseif ($partyType === 'vendor') {
                $lastLedger = VendorLedger::where('vendor_id', $partyId)
                    ->where('branch_id', $branchId)
                    ->orderByRaw("COALESCE(transaction_date, DATE(created_at), '1970-01-01') DESC")
                    ->orderBy('id', 'desc')
                    ->first();

                $vendor          = Vendor::find($partyId);
                $previousBalance = $lastLedger ? (float)$lastLedger->closing_balance : (float)($vendor->opening_balance ?? 0);

                VendorLedger::create([
                    'vendor_id'        => $partyId,
                    'branch_id'        => $branchId,
                    'admin_or_user_id' => $userId,
                    'transaction_date' => $receiptDate,
                    'description'      => "Receipt Voucher #{$rvid}" . ($remarks ? " - {$remarks}" : ""),
                    'created_at'       => !empty($voucher->receipt_date) ? (Carbon::parse($voucher->receipt_date)->isToday() ? now() : Carbon::parse($voucher->receipt_date)->setTime(12, 0, 0)) : now(),
                    'opening_balance'  => $vendor->opening_balance ?? 0,
                    'previous_balance' => $previousBalance,
                    'debit_amount'     => 0,
                    'credit_amount'    => $partyAmount,
                    'closing_balance'  => $previousBalance + $partyAmount,
                    'transaction_type' => 'receipt',
                    'reference_id'     => $rvid,
                ]);

                $affectedVendorRows->push((object)['vendor_id' => (int)$partyId, 'branch_id' => $branchId]);
            } elseif (is_numeric($partyType) || in_array(strtolower(trim((string)$partyType)), ['account', 'ledger']) || !in_array(strtolower(trim((string)$partyType)), ['vendor', 'customer', 'walkin', 'sale_receipt'])) {
                $targetAccId = is_numeric($partyId) ? (int)$partyId : (int)$partyType;
                $account = Account::find($targetAccId);
                if ($account) {
                    $partySideDesc = "Receipt Voucher Party Side: " . ($pDesc !== '' ? ($pDesc . ($remarks ? " ({$remarks})" : '')) : ($remarks ?: 'N/A'));
                    self::postLedgerEntry(
                        $account->id,
                        'receipt',
                        $rvid,
                        $voucher->id,
                        $receiptDate,
                        $partySideDesc,
                        0,
                        $partyAmount,
                        $userId,
                        true,
                        true
                    );
                    $affectedAccountIds[] = (int)$account->id;
                }
            }
        }

        // 2. ACCOUNT SIDE POSTING (DEBIT - Cash / Bank Accounts)
        $rowAccountIds = is_array($data['row_account_id'] ?? null) 
            ? $data['row_account_id'] 
            : self::safeDecodeArray($voucher->row_account_id);
        $amounts = is_array($data['amount'] ?? null) 
            ? $data['amount'] 
            : self::safeDecodeArray($voucher->amount);

        $accountTotals = [];
        foreach ($rowAccountIds as $index => $accId) {
            $rowAmount = (float)($amounts[$index] ?? 0);
            if ($rowAmount > 0 && $accId) {
                $accountTotals[(int)$accId] = ($accountTotals[(int)$accId] ?? 0) + $rowAmount;
            }
        }

        foreach ($accountTotals as $accId => $totalAccAmount) {
            self::postLedgerEntry(
                $accId,
                'receipt',
                $rvid,
                $voucher->id,
                $receiptDate,
                "Receipt from Party: " . ($remarks ?: "Voucher #{$rvid}"),
                $totalAccAmount,
                0,
                $userId,
                true,
                true
            );
            $affectedAccountIds[] = (int)$accId;
        }

        foreach (array_unique(array_filter(array_map('intval', $affectedCustomerIds))) as $cId) {
            self::recalculateCustomerLedger($cId);
        }
        $vendorPairs = [];
        foreach ($affectedVendorRows as $vr) {
            $key = ((int)$vr->vendor_id) . ':' . ((int)($vr->branch_id ?? 0));
            $vendorPairs[$key] = [(int)$vr->vendor_id, (int)($vr->branch_id ?? 0)];
        }
        foreach ($vendorPairs as [$vId, $vBr]) {
            self::recalculateVendorLedger($vId, $vBr);
        }
        foreach (array_unique(array_filter(array_map('intval', $affectedAccountIds))) as $accId) {
            AccountLedgerEntry::recalculateRunningBalance($accId);
        }

        return true;
    }

    /**
     * Update an existing Receipt Voucher cleanly.
     * Reverses old ledger effects and re-applies new entries without duplicate reversal noise.
     */
    public static function updateReceiptVoucher(ReceiptsVoucher $voucher, array $data, $userId): bool
    {
        self::$lastError = '';
        DB::beginTransaction();
        try {
            // 1. Cleanly revert old ledger effects
            if (!self::reverseReceiptVoucher($voucher, $userId, false)) {
                DB::rollBack();
                return false;
            }

            // 2. Parse party arrays
            $partyTypes   = $data['party_type'] ?? (isset($data['vendor_type']) ? (is_array($data['vendor_type']) ? $data['vendor_type'] : [$data['vendor_type']]) : []);
            $partyIds     = $data['party_id'] ?? (isset($data['vendor_id']) ? (is_array($data['vendor_id']) ? $data['vendor_id'] : [$data['vendor_id']]) : []);
            $partyAmounts = $data['party_amount'] ?? [];
            $partyTels    = $data['party_tel'] ?? (isset($data['tel']) ? (is_array($data['tel']) ? $data['tel'] : [$data['tel']]) : []);

            if (empty($partyAmounts) && count($partyIds) === 1) {
                $partyAmounts = [(float)($data['total_amount'] ?? $voucher->total_amount)];
            }

            $narrationIds = is_array($data['narration_id'] ?? null) 
                ? $data['narration_id'] 
                : self::safeDecodeArray($voucher->narration_id);

            // 3. Update Voucher Record
            $voucher->update([
                'branch_id'        => (int)($data['branch_id'] ?? $voucher->branch_id ?? 1),
                'receipt_date'     => $data['receipt_date'] ?? $voucher->receipt_date,
                'type'             => json_encode($partyTypes),
                'party_id'         => json_encode($partyIds),
                'party_amount'     => json_encode($partyAmounts),
                'tel'              => json_encode($partyTels),
                'remarks'          => $data['remarks'] ?? $voucher->remarks,
                'narration_id'     => json_encode($narrationIds),
                'reference_no'     => json_encode($data['reference_no'] ?? self::safeDecodeArray($voucher->reference_no)),
                'row_account_head' => json_encode($data['row_account_head'] ?? self::safeDecodeArray($voucher->row_account_head)),
                'row_account_id'   => json_encode($data['row_account_id'] ?? self::safeDecodeArray($voucher->row_account_id)),
                'discount_value'   => json_encode($data['discount_value'] ?? self::safeDecodeArray($voucher->discount_value)),
                'rate'             => json_encode($data['rate'] ?? self::safeDecodeArray($voucher->rate)),
                'amount'           => json_encode($data['amount'] ?? self::safeDecodeArray($voucher->amount)),
                'total_amount'     => (float)($data['total_amount'] ?? $voucher->total_amount),
                'status'           => 'active',
                'processed'        => true,
            ]);

            // 4. Apply new ledger effects
            if (!self::applyReceiptVoucher($voucher, $data, $userId)) {
                DB::rollBack();
                return false;
            }

            DB::commit();
            return true;
        } catch (\Exception $e) {
            DB::rollBack();
            self::$lastError = $e->getMessage();
            Log::error("Receipt Voucher Update Error: " . $e->getMessage());
            return false;
        }
    }

    /**
     * Unvoid a previously voided Receipt Voucher.
     * Restores party ledgers (Customer / Vendor / Account) and General Account ledger entries,
     * recalculates running balances, and sets voucher status to active.
     */
    public static function unvoidReceiptVoucher(ReceiptsVoucher $voucher, $userId): bool
    {
        if ($voucher->status !== 'voided') {
            self::$lastError = 'Only voided vouchers can be unvoided.';
            return false;
        }

        DB::beginTransaction();
        try {
            // 1. Cleanly remove any leftover/dangling ledger entries if any exist
            if (!self::reverseReceiptVoucher($voucher, $userId, false)) {
                DB::rollBack();
                return false;
            }

            // 2. Re-apply all ledger effects (both party side and account side)
            $success = self::applyReceiptVoucher($voucher, [], $userId);
            if (!$success) {
                DB::rollBack();
                return false;
            }

            // 3. Restore voucher status to active and processed
            $voucher->processed = 1;
            $voucher->status    = 'active';
            $voucher->save();

            DB::commit();
            return true;
        } catch (\Exception $e) {
            DB::rollBack();
            self::$lastError = $e->getMessage();
            Log::error("Receipt Voucher Unvoid Error: " . $e->getMessage());
            return false;
        }
    }


    /* =========================================================================
     * 2. PAYMENT VOUCHER (CPV / BPV)
     * ========================================================================= */

    /**
     * Reverse a Payment Voucher completely.
     * Cleanly removes ledger entries and recalculates vendor & customer ledgers.
     */
    public static function reversePaymentVoucher(PaymentVoucher $voucher, $userId, bool $isVoid = true): bool
    {
        DB::beginTransaction();
        try {
            $totalAmount = (float) $voucher->total_amount;
            $pvid        = (string) $voucher->pvid;
            $branchId    = (int)($voucher->branch_id ?? (auth()->check() ? auth()->user()->branch_id : 1));

            // 1. REVERSE ROW ACCOUNTS: Extract accounts and delete AccountLedgerEntry strictly for this payment voucher
            $accounts = self::safeDecodeArray($voucher->row_account_id);
            if (empty($accounts) && !empty($voucher->row_account_id) && is_numeric($voucher->row_account_id)) {
                $accounts = [(int)$voucher->row_account_id];
            }

            $affectedAccountIds = self::deleteVoucherLedgerEntries('payment', $pvid, $voucher->id ?: null, $accounts);

            // 2. REVERSE PARTY SIDE (Vendor/Customer/Account ledgers)
            $partyIds     = self::safeDecodeArray($voucher->party_id);
            $partyTypes   = self::safeDecodeArray($voucher->type);

            if (empty($partyIds) && !empty($voucher->party_id)) {
                $partyIds   = [$voucher->party_id];
                $partyTypes = [$voucher->type];
            }

            $affectedVendorRows = VendorLedger::where('reference_id', $pvid)->get(['vendor_id', 'branch_id']);
            VendorLedger::where('reference_id', $pvid)->delete();

            // Clean any Purchase-linked VendorLedger payment rows (whose reference_id is $purchase->id)
            $purchaseVendorIds = self::cleanPurchaseLinkedVendorLedgers($voucher, $pvid);
            foreach ($purchaseVendorIds as $pvVendId) {
                $affectedVendorRows->push((object)['vendor_id' => (int)$pvVendId, 'branch_id' => $branchId]);
            }

            $affectedCustomerIds = CustomerLedger::where('reference_id', $pvid)->pluck('customer_id')->toArray();
            CustomerLedger::where('reference_id', $pvid)->delete();

            foreach ($partyIds as $idx => $pId) {
                if (!$pId) continue;
                $pType = $partyTypes[$idx] ?? ($partyTypes[0] ?? 'vendor');

                if ($pType === 'vendor') {
                    $affectedVendorRows->push((object)['vendor_id' => (int)$pId, 'branch_id' => $branchId]);
                } elseif ($pType === 'customer' || $pType === 'walkin') {
                    $affectedCustomerIds[] = (int)$pId;
                } elseif (is_numeric($pType) || in_array(strtolower(trim((string)$pType)), ['account', 'ledger']) || !in_array(strtolower(trim((string)$pType)), ['vendor', 'customer', 'walkin', 'sale_receipt', 'local_market'])) {
                    $affectedAccountIds[] = (int)(is_numeric($pId) ? $pId : $pType);
                }
            }

            $vendorPairs = [];
            foreach ($affectedVendorRows as $vr) {
                $key = ((int)$vr->vendor_id) . ':' . ((int)($vr->branch_id ?? 0));
                $vendorPairs[$key] = [(int)$vr->vendor_id, (int)($vr->branch_id ?? 0)];
            }
            foreach ($vendorPairs as [$vId, $vBr]) {
                self::recalculateVendorLedger($vId, $vBr);
            }

            foreach (array_unique(array_filter(array_map('intval', $affectedCustomerIds))) as $cId) {
                self::recalculateCustomerLedger($cId);
            }

            // Recalculate running balance for affected accounts
            foreach (array_unique(array_filter(array_map('intval', $affectedAccountIds))) as $accId) {
                AccountLedgerEntry::recalculateRunningBalance($accId);
            }

            // 3. Mark Voucher Status & sync linked Purchase if voiding
            if ($isVoid) {
                self::syncLinkedPurchaseOnVoucherChange($voucher, -$totalAmount);
                $voucher->processed = 0;
                $voucher->status    = 'voided';
                $voucher->save();
            }

            DB::commit();
            return true;
        } catch (\Exception $e) {
            DB::rollBack();
            self::$lastError = $e->getMessage();
            Log::error("Payment Voucher Reversal Error: " . $e->getMessage());
            return false;
        }
    }

    /**
     * Post ledger entries for a Payment Voucher.
     * Supports both single party and multi-party rows.
     */
    public static function applyPaymentVoucher(PaymentVoucher $voucher, array $data, $userId): bool
    {
        $totalAmount = (float)($data['total_amount'] ?? $voucher->total_amount);
        $pvid        = (string)$voucher->pvid;
        $branchId    = (int)($data['branch_id'] ?? $voucher->branch_id ?? (auth()->user()->branch_id ?? 1));
        $receiptDate = $data['receipt_date'] ?? $voucher->receipt_date ?? now()->toDateString();
        $remarks     = $data['remarks'] ?? $voucher->remarks ?? '';

        // Clear any existing ledger entries strictly belonging to this voucher (idempotent safety)
        $affectedAccountIds = self::deleteVoucherLedgerEntries('payment', $pvid, $voucher->id ?: null);

        $affectedVendorRows = VendorLedger::where('reference_id', $pvid)->get(['vendor_id', 'branch_id']);
        VendorLedger::where('reference_id', $pvid)->delete();

        $affectedCustomerIds = CustomerLedger::where('reference_id', $pvid)->pluck('customer_id')->toArray();
        CustomerLedger::where('reference_id', $pvid)->delete();

        // 1. EXTRACT & RESOLVE PARTIES INFORMATION
        $partyIds = is_array($data['party_id'] ?? null)
            ? $data['party_id']
            : (is_array($data['vendor_id'] ?? null) ? $data['vendor_id'] : self::safeDecodeArray($voucher->party_id));

        $partyTypes = is_array($data['party_type'] ?? null)
            ? $data['party_type']
            : (is_array($data['vendor_type'] ?? null)
                ? $data['vendor_type']
                : (is_array($data['type'] ?? null) ? $data['type'] : self::safeDecodeArray($voucher->type)));

        $partyAmounts = is_array($data['party_amount'] ?? null)
            ? $data['party_amount']
            : self::safeDecodeArray($voucher->party_amount);

        $partyDescriptions = is_array($data['party_description'] ?? null)
            ? $data['party_description']
            : self::safeDecodeArray($voucher->party_description);

        if (empty($partyIds) && !empty($voucher->party_id)) {
            $partyIds          = [$voucher->party_id];
            $partyTypes        = [$voucher->type];
            $partyAmounts      = [(float)$voucher->total_amount];
            $partyDescriptions = [!empty($voucher->party_description) ? (is_array($voucher->party_description) ? ($voucher->party_description[0] ?? '') : $voucher->party_description) : ''];
        }

        $partiesInfo = [];
        foreach ($partyIds as $idx => $partyId) {
            if (!$partyId) continue;
            $partyType   = $partyTypes[$idx] ?? ($partyTypes[0] ?? 'vendor');
            $partyAmount = isset($partyAmounts[$idx]) && is_numeric($partyAmounts[$idx])
                ? (float)$partyAmounts[$idx]
                : (count($partyIds) === 1 ? $totalAmount : 0);

            if ($partyAmount <= 0) continue;

            $partyName = '';
            if ($partyType === 'vendor') {
                $vendor = Vendor::find($partyId);
                $partyName = $vendor ? $vendor->name : "Vendor #{$partyId}";
            } elseif ($partyType === 'customer' || $partyType === 'walkin') {
                $customer = Customer::find($partyId);
                $partyName = $customer ? $customer->customer_name : "Customer #{$partyId}";
            } else {
                $acc = Account::find($partyId);
                $partyName = $acc ? $acc->title : "Account #{$partyId}";
            }

            $partyDesc = trim((string)($partyDescriptions[$idx] ?? ''));

            $partiesInfo[] = [
                'type'        => $partyType,
                'id'          => $partyId,
                'name'        => $partyName,
                'amount'      => $partyAmount,
                'description' => $partyDesc,
            ];
        }

        // 2. ROW ACCOUNTS POSTING (CREDIT - Paid from Bank/Cash)
        $rowAccountIds = is_array($data['row_account_id'] ?? null) 
            ? $data['row_account_id'] 
            : self::safeDecodeArray($voucher->row_account_id);
        $amounts = is_array($data['amount'] ?? null) 
            ? $data['amount'] 
            : self::safeDecodeArray($voucher->amount);

        $accountTotals = [];
        foreach ($rowAccountIds as $index => $accId) {
            $rowAmount = isset($amounts[$index]) ? (float)$amounts[$index] : 0;
            if ($rowAmount > 0 && $accId) {
                $accountTotals[(int)$accId] = ($accountTotals[(int)$accId] ?? 0) + $rowAmount;
            }
        }

        if (count($partiesInfo) > 1) {
            // Multiple parties: distribute across parties so Account Ledger shows separate rows per party
            $remainingParties = [];
            foreach ($partiesInfo as $pItem) {
                $remainingParties[] = $pItem;
            }

            foreach ($accountTotals as $accId => $totalAccAmount) {
                $accRemaining = $totalAccAmount;

                foreach ($remainingParties as &$pItem) {
                    if ($accRemaining <= 0.00001) break;
                    if ($pItem['amount'] <= 0.00001) continue;

                    $take = min($accRemaining, $pItem['amount']);
                    $accRemaining -= $take;
                    $pItem['amount'] -= $take;

                    $pDesc = !empty($pItem['description']) ? $pItem['description'] : '';
                    $desc = "Payment Voucher #{$pvid}" . ($pItem['name'] ? " - {$pItem['name']}" : "");
                    if ($pDesc) {
                        $desc .= " - {$pDesc}";
                    }
                    if ($remarks) {
                        $desc .= " ({$remarks})";
                    }

                    self::postLedgerEntry(
                        $accId,
                        'payment',
                        $pvid,
                        $voucher->id,
                        $receiptDate,
                        $desc,
                        0,
                        $take,
                        $userId,
                        true,
                        true
                    );
                }
                unset($pItem);

                // If any residual unallocated amount remains
                if ($accRemaining > 0.00001) {
                    $desc = "Payment Voucher #{$pvid}" . ($remarks ? " - {$remarks}" : "");
                    self::postLedgerEntry(
                        $accId,
                        'payment',
                        $pvid,
                        $voucher->id,
                        $receiptDate,
                        $desc,
                        0,
                        $accRemaining,
                        $userId,
                        true,
                        true
                    );
                }

                $affectedAccountIds[] = (int)$accId;
            }
        } else {
            // Single party or no party: post single entry per paying account
            $partyName = !empty($partiesInfo[0]['name']) ? $partiesInfo[0]['name'] : '';
            $partyDesc = !empty($partiesInfo[0]['description']) ? $partiesInfo[0]['description'] : '';
            $desc = "Payment Voucher #{$pvid}" . ($partyName ? " - {$partyName}" : "");
            if ($partyDesc) {
                $desc .= " - {$partyDesc}";
            }
            if ($remarks) {
                $desc .= " ({$remarks})";
            }

            foreach ($accountTotals as $accId => $totalAccAmount) {
                self::postLedgerEntry(
                    $accId,
                    'payment',
                    $pvid,
                    $voucher->id,
                    $receiptDate,
                    $desc,
                    0,
                    $totalAccAmount,
                    $userId,
                    true,
                    true
                );
                $affectedAccountIds[] = (int)$accId;
            }
        }

        // 3. PARTY SIDE POSTING (DEBIT - Vendor payable reduced / Customer receivable increased)
        foreach ($partiesInfo as $p) {
            $partyId     = $p['id'];
            $partyType   = $p['type'];
            $partyAmount = $p['amount'];
            $pDesc       = $p['description'] ?? '';

            if ($partyType === 'vendor') {
                $lastLedger = VendorLedger::where('vendor_id', $partyId)
                    ->where('branch_id', $branchId)
                    ->orderByRaw("COALESCE(transaction_date, DATE(created_at), '1970-01-01') DESC")
                    ->orderBy('id', 'desc')
                    ->first();

                $vendor          = Vendor::find($partyId);
                $previousBalance = $lastLedger ? (float)$lastLedger->closing_balance : (float)($vendor->opening_balance ?? 0);

                VendorLedger::create([
                    'vendor_id'        => $partyId,
                    'branch_id'        => $branchId,
                    'admin_or_user_id' => $userId,
                    'transaction_date' => $receiptDate,
                    'description'      => "Payment Voucher #{$pvid}" . ($pDesc ? " - {$pDesc}" : "") . ($remarks ? " - {$remarks}" : ""),
                    'created_at'       => !empty($voucher->receipt_date) ? (Carbon::parse($voucher->receipt_date)->isToday() ? now() : Carbon::parse($voucher->receipt_date)->setTime(12, 0, 0)) : now(),
                    'opening_balance'  => $previousBalance,
                    'previous_balance' => $previousBalance,
                    'debit_amount'     => $partyAmount,
                    'credit_amount'    => 0,
                    'closing_balance'  => $previousBalance - $partyAmount,
                    'transaction_type' => 'payment',
                    'reference_id'     => $pvid,
                ]);

                $affectedVendorRows->push((object)['vendor_id' => (int)$partyId, 'branch_id' => $branchId]);
            } elseif ($partyType === 'customer' || $partyType === 'walkin') {
                $lastLedger = CustomerLedger::where('customer_id', $partyId)
                    ->orderByRaw("COALESCE(created_at, '1970-01-01') DESC")
                    ->orderBy('id', 'desc')
                    ->first();

                $customer        = Customer::find($partyId);
                $previousBalance = $lastLedger ? (float)$lastLedger->closing_balance : (float)($customer->opening_balance ?? 0);

                CustomerLedger::create([
                    'customer_id'      => $partyId,
                    'admin_or_user_id' => $userId,
                    'previous_balance' => $previousBalance,
                    'opening_balance'  => $previousBalance,
                    'total_debit'      => $partyAmount,
                    'total_credit'     => 0,
                    'closing_balance'  => $previousBalance + $partyAmount,
                    'transaction_type' => 'payment',
                    'reference_id'     => $pvid,
                    'description'      => "Payment Voucher #{$pvid}" . ($pDesc ? " - {$pDesc}" : "") . ($remarks ? " - {$remarks}" : ""),
                    'created_at'       => !empty($voucher->receipt_date) ? (Carbon::parse($voucher->receipt_date)->isToday() ? now() : Carbon::parse($voucher->receipt_date)->setTime(12, 0, 0)) : now(),
                ]);

                $affectedCustomerIds[] = (int)$partyId;
            } elseif (is_numeric($partyType) || in_array(strtolower(trim((string)$partyType)), ['account', 'ledger']) || !in_array(strtolower(trim((string)$partyType)), ['vendor', 'customer', 'walkin', 'sale_receipt', 'local_market'])) {
                $targetAccId = is_numeric($partyId) ? (int)$partyId : (int)$partyType;
                $account = Account::find($targetAccId);
                if ($account) {
                    $partySideDesc = "Payment Voucher Party Side: " . ($pDesc !== '' ? ($pDesc . ($remarks ? " ({$remarks})" : '')) : ($remarks ?: 'N/A'));
                    self::postLedgerEntry(
                        $account->id,
                        'payment',
                        $pvid,
                        $voucher->id,
                        $receiptDate,
                        $partySideDesc,
                        $partyAmount,
                        0,
                        $userId,
                        true,
                        true
                    );
                    $affectedAccountIds[] = (int)$account->id;
                }
            }
        }

        $vendorPairs = [];
        foreach ($affectedVendorRows as $vr) {
            $key = ((int)$vr->vendor_id) . ':' . ((int)($vr->branch_id ?? 0));
            $vendorPairs[$key] = [(int)$vr->vendor_id, (int)($vr->branch_id ?? 0)];
        }
        foreach ($vendorPairs as [$vId, $vBr]) {
            self::recalculateVendorLedger($vId, $vBr);
        }
        foreach (array_unique(array_filter(array_map('intval', $affectedCustomerIds))) as $cId) {
            self::recalculateCustomerLedger($cId);
        }
        foreach (array_unique(array_filter(array_map('intval', $affectedAccountIds))) as $accId) {
            AccountLedgerEntry::recalculateRunningBalance($accId);
        }

        return true;
    }

    /**
     * Update an existing Payment Voucher cleanly.
     */
    public static function updatePaymentVoucher(PaymentVoucher $voucher, array $data, $userId): bool
    {
        self::$lastError = '';
        DB::beginTransaction();
        try {
            // 1. Revert old ledger effects
            if (!self::reversePaymentVoucher($voucher, $userId, false)) {
                DB::rollBack();
                return false;
            }

            // 2. Parse party arrays
            $partyTypes   = $data['party_type'] ?? (isset($data['vendor_type']) ? (is_array($data['vendor_type']) ? $data['vendor_type'] : [$data['vendor_type']]) : []);
            $partyIds     = $data['party_id'] ?? (isset($data['vendor_id']) ? (is_array($data['vendor_id']) ? $data['vendor_id'] : [$data['vendor_id']]) : []);
            $partyAmounts = $data['party_amount'] ?? [];
            $partyTels    = $data['party_tel'] ?? (isset($data['tel']) ? (is_array($data['tel']) ? $data['tel'] : [$data['tel']]) : []);

            if (empty($partyAmounts) && count($partyIds) === 1) {
                $partyAmounts = [(float)($data['total_amount'] ?? $voucher->total_amount)];
            }

            $narrationIds = is_array($data['narration_id'] ?? null) 
                ? $data['narration_id'] 
                : self::safeDecodeArray($voucher->narration_id);

            // 3. Update Voucher Record
            $voucher->update([
                'branch_id'        => (int)($data['branch_id'] ?? $voucher->branch_id ?? 1),
                'receipt_date'     => $data['receipt_date'] ?? $voucher->receipt_date,
                'type'             => json_encode($partyTypes),
                'party_id'         => json_encode($partyIds),
                'party_amount'     => json_encode($partyAmounts),
                'party_description' => json_encode($data['party_description'] ?? self::safeDecodeArray($voucher->party_description)),
                'tel'              => json_encode($partyTels),
                'remarks'          => $data['remarks'] ?? $voucher->remarks,
                'narration_id'     => json_encode($narrationIds),
                'reference_no'     => json_encode($data['reference_no'] ?? self::safeDecodeArray($voucher->reference_no)),
                'row_account_head' => json_encode($data['row_account_head'] ?? self::safeDecodeArray($voucher->row_account_head)),
                'row_account_id'   => json_encode($data['row_account_id'] ?? self::safeDecodeArray($voucher->row_account_id)),
                'discount_value'   => json_encode($data['discount_value'] ?? self::safeDecodeArray($voucher->discount_value)),
                'amount'           => json_encode($data['amount'] ?? self::safeDecodeArray($voucher->amount)),
                'total_amount'     => (float)($data['total_amount'] ?? $voucher->total_amount),
                'status'           => 'active',
                'processed'        => true,
            ]);

            // 4. Apply new ledger effects
            if (!self::applyPaymentVoucher($voucher, $data, $userId)) {
                DB::rollBack();
                return false;
            }

            DB::commit();
            return true;
        } catch (\Exception $e) {
            DB::rollBack();
            self::$lastError = $e->getMessage();
            Log::error("Payment Voucher Update Error: " . $e->getMessage());
            return false;
        }
    }

    /**
     * Unvoid a previously voided Payment Voucher.
     * Restores party ledgers (Vendor / Customer / Account) and General Account ledger entries,
     * recalculates running balances, and sets voucher status to active.
     */
    public static function unvoidPaymentVoucher(PaymentVoucher $voucher, $userId): bool
    {
        if ($voucher->status !== 'voided') {
            self::$lastError = 'Only voided vouchers can be unvoided.';
            return false;
        }

        DB::beginTransaction();
        try {
            // 1. Cleanly remove any leftover/dangling ledger entries if any exist
            if (!self::reversePaymentVoucher($voucher, $userId, false)) {
                DB::rollBack();
                return false;
            }

            // 2. Re-apply all ledger effects (both row accounts and party side)
            $success = self::applyPaymentVoucher($voucher, [], $userId);
            if (!$success) {
                DB::rollBack();
                return false;
            }

            // 3. Restore voucher status to active and processed, and restore linked Purchase paid/due
            self::syncLinkedPurchaseOnVoucherChange($voucher, (float)$voucher->total_amount);
            $voucher->processed = 1;
            $voucher->status    = 'active';
            $voucher->save();

            DB::commit();
            return true;
        } catch (\Exception $e) {
            DB::rollBack();
            self::$lastError = $e->getMessage();
            Log::error("Payment Voucher Unvoid Error: " . $e->getMessage());
            return false;
        }
    }


    /* =========================================================================
     * 3. EXPENSE VOUCHER (EV)
     * ========================================================================= */

    /**
     * Reverse an Expense Voucher completely.
     */
    public static function reverseExpenseVoucher(ExpenseVoucher $voucher, $userId, bool $isVoid = true): bool
    {
        DB::beginTransaction();
        try {
            $evid        = (string) $voucher->evid;
            $branchId    = (int)($voucher->branch_id ?? (auth()->check() ? auth()->user()->branch_id : 1));

            // 1. REVERSE EXPENSE ACCOUNTS: Delete AccountLedgerEntry strictly for this expense voucher
            $accounts = self::safeDecodeArray($voucher->row_account_id);
            if (empty($accounts) && !empty($voucher->row_account_id) && is_numeric($voucher->row_account_id)) {
                $accounts = [(int)$voucher->row_account_id];
            }

            $affectedAccountIds = self::deleteVoucherLedgerEntries('expense', $evid, $voucher->id ?: null, $accounts);

            // 2. REVERSE PAYMENT SOURCE / PARTY SIDE
            $partyIds   = self::safeDecodeArray($voucher->party_id);
            $partyTypes = self::safeDecodeArray($voucher->type);

            if (empty($partyIds) && !empty($voucher->party_id)) {
                $partyIds   = [$voucher->party_id];
                $partyTypes = [$voucher->type];
            }

            $affectedVendorRows = VendorLedger::where('reference_id', $evid)->get(['vendor_id', 'branch_id']);
            VendorLedger::where('reference_id', $evid)->delete();

            $affectedCustomerIds = CustomerLedger::where('reference_id', $evid)->pluck('customer_id')->toArray();
            CustomerLedger::where('reference_id', $evid)->delete();

            foreach ($partyIds as $idx => $pId) {
                if (!$pId) continue;
                $pType = $partyTypes[$idx] ?? ($partyTypes[0] ?? 'vendor');

                if ($pType === 'vendor') {
                    $affectedVendorRows->push((object)['vendor_id' => (int)$pId, 'branch_id' => $branchId]);
                } elseif ($pType === 'customer' || $pType === 'walkin') {
                    $affectedCustomerIds[] = (int)$pId;
                } else {
                    $accountId = is_numeric($pId) ? (int)$pId : (int)$pType;
                    $affectedAccountIds[] = $accountId;
                }
            }

            $vendorPairs = [];
            foreach ($affectedVendorRows as $vr) {
                $key = ((int)$vr->vendor_id) . ':' . ((int)($vr->branch_id ?? 0));
                $vendorPairs[$key] = [(int)$vr->vendor_id, (int)($vr->branch_id ?? 0)];
            }
            foreach ($vendorPairs as [$vId, $vBr]) {
                self::recalculateVendorLedger($vId, $vBr);
            }

            foreach (array_unique(array_filter(array_map('intval', $affectedCustomerIds))) as $cId) {
                self::recalculateCustomerLedger($cId);
            }

            // Recalculate running balance for affected accounts
            foreach (array_unique(array_filter(array_map('intval', $affectedAccountIds))) as $accId) {
                AccountLedgerEntry::recalculateRunningBalance($accId);
            }

            // 3. Mark Voucher Status
            if ($isVoid) {
                $voucher->processed = 0;
                $voucher->status    = 'voided';
                $voucher->save();
            }

            DB::commit();
            return true;
        } catch (\Exception $e) {
            DB::rollBack();
            self::$lastError = $e->getMessage();
            Log::error("Expense Voucher Reversal Error: " . $e->getMessage());
            return false;
        }
    }

    /**
     * Post ledger entries for an Expense Voucher.
     * Supports both single party and multi-party rows.
     */
    public static function applyExpenseVoucher(ExpenseVoucher $voucher, array $data, $userId): bool
    {
        $totalAmount = (float)($data['total_amount'] ?? $voucher->total_amount);
        $evid        = (string)$voucher->evid;
        $branchId    = (int)($data['branch_id'] ?? $voucher->branch_id ?? (auth()->user()->branch_id ?? 1));
        $entryDate   = $data['entry_date'] ?? $voucher->entry_date ?? now()->toDateString();
        $remarks     = $data['remarks'] ?? $voucher->remarks ?? '';

        // Clear any existing ledger entries strictly belonging to this voucher (idempotent safety)
        $affectedAccountIds = self::deleteVoucherLedgerEntries('expense', $evid, $voucher->id ?: null);

        $affectedVendorRows = VendorLedger::where('reference_id', $evid)->get(['vendor_id', 'branch_id']);
        VendorLedger::where('reference_id', $evid)->delete();

        $affectedCustomerIds = CustomerLedger::where('reference_id', $evid)->pluck('customer_id')->toArray();
        CustomerLedger::where('reference_id', $evid)->delete();

        // 1. EXPENSE ACCOUNTS POSTING (DEBIT - Expense rows increased)
        $rowAccountIds = is_array($data['row_account_id'] ?? null) 
            ? $data['row_account_id'] 
            : self::safeDecodeArray($voucher->row_account_id);
        $amounts = is_array($data['amount'] ?? null) 
            ? $data['amount'] 
            : self::safeDecodeArray($voucher->amount);

        // Pre-parse party info and descriptions for ledger entries
        $partyIds = is_array($data['party_id'] ?? null)
            ? $data['party_id']
            : (is_array($data['vendor_id'] ?? null) ? $data['vendor_id'] : self::safeDecodeArray($voucher->party_id));

        $partyTypes = is_array($data['party_type'] ?? null)
            ? $data['party_type']
            : (is_array($data['vendor_type'] ?? null)
                ? $data['vendor_type']
                : (is_array($data['type'] ?? null) ? $data['type'] : self::safeDecodeArray($voucher->type)));

        $partyAmounts = is_array($data['party_amount'] ?? null)
            ? $data['party_amount']
            : self::safeDecodeArray($voucher->party_amount);

        $partyDescriptions = is_array($data['party_description'] ?? null)
            ? $data['party_description']
            : self::safeDecodeArray($voucher->party_description);

        if (empty($partyIds) && !empty($voucher->party_id)) {
            $partyIds          = [$voucher->party_id];
            $partyTypes        = [$voucher->type];
            $partyAmounts      = [(float)$voucher->total_amount];
            $partyDescriptions = [!empty($voucher->party_description) ? (is_array($voucher->party_description) ? ($voucher->party_description[0] ?? '') : $voucher->party_description) : ''];
        }

        // Build party / description summary for the expense account ledger entry
        $partySummaryList = [];
        foreach ($partyIds as $idx => $pId) {
            if (!$pId) continue;
            $pType = $partyTypes[$idx] ?? ($partyTypes[0] ?? 'vendor');
            $pName = '';
            if ($pType === 'vendor') {
                $v = Vendor::find($pId);
                $pName = $v?->name ?? "Vendor #{$pId}";
            } elseif ($pType === 'customer' || $pType === 'walkin') {
                $c = Customer::find($pId);
                $pName = $c?->customer_name ?? "Customer #{$pId}";
            } else {
                $a = Account::find($pId);
                $pName = $a?->title ?? "Account #{$pId}";
            }
            $pDesc = trim((string)($partyDescriptions[$idx] ?? ''));
            $itemStr = $pName;
            if ($pDesc !== '') {
                $itemStr .= ($itemStr ? " - " : "") . $pDesc;
            }
            if ($itemStr) {
                $partySummaryList[] = $itemStr;
            }
        }
        $partySummaryStr = implode(', ', $partySummaryList);

        $rowDescriptions = is_array($data['row_description'] ?? null)
            ? $data['row_description']
            : (isset($voucher->row_description) ? self::safeDecodeArray($voucher->row_description) : []);

        $groupedRows = [];
        foreach ($rowAccountIds as $index => $accId) {
            $rowAmount = isset($amounts[$index]) ? (float)$amounts[$index] : 0;
            if ($rowAmount > 0 && $accId) {
                $accId   = (int)$accId;
                $rowDesc = trim((string)($rowDescriptions[$index] ?? ''));
                $key     = $accId . '___' . $rowDesc;
                if (!isset($groupedRows[$key])) {
                    $groupedRows[$key] = [
                        'account_id'  => $accId,
                        'description' => $rowDesc,
                        'amount'      => 0,
                    ];
                }
                $groupedRows[$key]['amount'] += $rowAmount;
            }
        }

        foreach ($groupedRows as $item) {
            $accId          = $item['account_id'];
            $totalAccAmount = $item['amount'];
            $rDesc          = $item['description'];

            $rowEntryDesc = "Expense Voucher #{$evid}";
            if ($rDesc !== '') {
                $rowEntryDesc .= " - {$rDesc}";
            }
            if ($partySummaryStr !== '') {
                $rowEntryDesc .= " - {$partySummaryStr}";
            }
            if ($remarks) {
                $rowEntryDesc .= " ({$remarks})";
            }

            $rowAccount = Account::with('head')->find($accId);
            $rowHead = strtolower($rowAccount?->head?->name ?? '');
            $isRowCashOrBank = str_contains($rowHead, 'cash') || str_contains($rowHead, 'bank');

            $rowDebit  = $isRowCashOrBank ? 0 : $totalAccAmount;
            $rowCredit = $isRowCashOrBank ? $totalAccAmount : 0;

            self::postLedgerEntry(
                $accId,
                'expense',
                $evid,
                $voucher->id,
                $entryDate,
                $rowEntryDesc,
                $rowDebit,
                $rowCredit,
                $userId,
                true,
                true
            );
            $affectedAccountIds[] = (int)$accId;
        }

        // 2. PAYMENT SOURCE / PARTY SIDE POSTING (CREDIT - Funds decreased)
        foreach ($partyIds as $idx => $partyId) {
            if (!$partyId) continue;
            $partyType   = $partyTypes[$idx] ?? ($partyTypes[0] ?? 'vendor');
            $partyAmount = isset($partyAmounts[$idx]) && is_numeric($partyAmounts[$idx])
                ? (float)$partyAmounts[$idx]
                : (count($partyIds) === 1 ? $totalAmount : 0);

            if ($partyAmount <= 0) continue;

            $pDesc = trim((string)($partyDescriptions[$idx] ?? ''));

            if ($partyType === 'vendor') {
                $lastLedger = VendorLedger::where('vendor_id', $partyId)
                    ->where('branch_id', $branchId)
                    ->orderBy('id', 'desc')
                    ->first();

                $vendor          = Vendor::find($partyId);
                $previousBalance = $lastLedger ? (float)$lastLedger->closing_balance : (float)($vendor->opening_balance ?? 0);

                VendorLedger::create([
                    'vendor_id'        => $partyId,
                    'branch_id'        => $branchId,
                    'admin_or_user_id' => $userId,
                    'transaction_date' => $entryDate,
                    'description'      => "Expense Voucher #{$evid}" . ($pDesc ? " - {$pDesc}" : "") . ($remarks ? " - {$remarks}" : ""),
                    'opening_balance'  => $previousBalance,
                    'previous_balance' => $previousBalance,
                    'debit_amount'     => 0,
                    'credit_amount'    => $partyAmount,
                    'closing_balance'  => $previousBalance + $partyAmount,
                    'transaction_type' => 'expense',
                    'reference_id'     => $evid,
                ]);

                $affectedVendorRows->push((object)['vendor_id' => (int)$partyId, 'branch_id' => $branchId]);
            } elseif ($partyType === 'customer' || $partyType === 'walkin') {
                $lastLedger = CustomerLedger::where('customer_id', $partyId)
                    ->orderBy('id', 'desc')
                    ->first();

                $customer        = Customer::find($partyId);
                $previousBalance = $lastLedger ? (float)$lastLedger->closing_balance : (float)($customer->opening_balance ?? 0);

                CustomerLedger::create([
                    'customer_id'      => $partyId,
                    'admin_or_user_id' => $userId,
                    'previous_balance' => $previousBalance,
                    'opening_balance'  => $previousBalance,
                    'total_debit'      => 0,
                    'total_credit'     => $partyAmount,
                    'closing_balance'  => $previousBalance + $partyAmount,
                    'transaction_type' => 'expense',
                    'reference_id'     => $evid,
                    'description'      => "Expense Voucher #{$evid}" . ($pDesc ? " - {$pDesc}" : "") . ($remarks ? " - {$remarks}" : ""),
                ]);

                $affectedCustomerIds[] = (int)$partyId;
            } else {
                // GL Account (e.g. Cash in Hand / Bank Account)
                $accountId = is_numeric($partyId) ? (int)$partyId : (int)$partyType;
                $account   = Account::with('head')->find($accountId);
                if ($account) {
                    $sourceDesc = "Expense Voucher #{$evid}";
                    if ($pDesc !== '') {
                        $sourceDesc .= " - {$pDesc}";
                    }
                    if ($remarks) {
                        $sourceDesc .= " ({$remarks})";
                    }

                    $partyHead = strtolower($account->head?->name ?? '');
                    $isPartyExpense = str_contains($partyHead, 'expe');
                    $partyDebit  = $isPartyExpense ? $partyAmount : 0;
                    $partyCredit = $isPartyExpense ? 0 : $partyAmount;

                    self::postLedgerEntry(
                        $account->id,
                        'expense',
                        $evid,
                        $voucher->id,
                        $entryDate,
                        $sourceDesc,
                        $partyDebit,
                        $partyCredit,
                        $userId,
                        true,
                        true
                    );
                    $affectedAccountIds[] = (int)$account->id;
                }
            }
        }

        $vendorPairs = [];
        foreach ($affectedVendorRows as $vr) {
            $key = ((int)$vr->vendor_id) . ':' . ((int)($vr->branch_id ?? 0));
            $vendorPairs[$key] = [(int)$vr->vendor_id, (int)($vr->branch_id ?? 0)];
        }
        foreach ($vendorPairs as [$vId, $vBr]) {
            self::recalculateVendorLedger($vId, $vBr);
        }
        foreach (array_unique(array_filter(array_map('intval', $affectedCustomerIds))) as $cId) {
            self::recalculateCustomerLedger($cId);
        }
        foreach (array_unique(array_filter(array_map('intval', $affectedAccountIds))) as $accId) {
            AccountLedgerEntry::recalculateRunningBalance($accId);
        }

        return true;
    }

    /**
     * Update an existing Expense Voucher cleanly.
     */
    public static function updateExpenseVoucher(ExpenseVoucher $voucher, array $data, $userId): bool
    {
        self::$lastError = '';
        DB::beginTransaction();
        try {
            // 1. Revert old ledger effects
            if (!self::reverseExpenseVoucher($voucher, $userId, false)) {
                DB::rollBack();
                return false;
            }

            // 2. Parse party arrays
            $partyTypes   = $data['party_type'] ?? (isset($data['vendor_type']) ? (is_array($data['vendor_type']) ? $data['vendor_type'] : [$data['vendor_type']]) : []);
            $partyIds     = $data['party_id'] ?? (isset($data['vendor_id']) ? (is_array($data['vendor_id']) ? $data['vendor_id'] : [$data['vendor_id']]) : []);
            $partyAmounts = $data['party_amount'] ?? [];
            $partyTels    = $data['party_tel'] ?? (isset($data['tel']) ? (is_array($data['tel']) ? $data['tel'] : [$data['tel']]) : []);

            if (empty($partyAmounts) && count($partyIds) === 1) {
                $partyAmounts = [(float)($data['total_amount'] ?? $voucher->total_amount)];
            }

            $narrationIds = is_array($data['narration_id'] ?? null) 
                ? $data['narration_id'] 
                : self::safeDecodeArray($voucher->narration_id);

            // 3. Update Voucher Record
            $voucher->update([
                'branch_id'        => (int)($data['branch_id'] ?? $voucher->branch_id ?? 1),
                'entry_date'       => $data['entry_date'] ?? $voucher->entry_date,
                'type'             => json_encode($partyTypes),
                'party_id'         => json_encode($partyIds),
                'party_amount'     => json_encode($partyAmounts),
                'party_description' => json_encode($data['party_description'] ?? self::safeDecodeArray($voucher->party_description)),
                'tel'              => json_encode($partyTels),
                'remarks'          => $data['remarks'] ?? $voucher->remarks,
                'narration_id'     => json_encode($narrationIds),
                'row_account_head' => json_encode($data['row_account_head'] ?? self::safeDecodeArray($voucher->row_account_head)),
                'row_account_id'   => json_encode($data['row_account_id'] ?? self::safeDecodeArray($voucher->row_account_id)),
                'row_description'  => json_encode($data['row_description'] ?? self::safeDecodeArray($voucher->row_description ?? [])),
                'amount'           => json_encode($data['amount'] ?? self::safeDecodeArray($voucher->amount)),
                'total_amount'     => (float)($data['total_amount'] ?? $voucher->total_amount),
                'status'           => 'active',
                'processed'        => true,
            ]);

            // 4. Apply new ledger effects
            if (!self::applyExpenseVoucher($voucher, $data, $userId)) {
                DB::rollBack();
                return false;
            }

            DB::commit();
            return true;
        } catch (\Exception $e) {
            DB::rollBack();
            self::$lastError = $e->getMessage();
            Log::error("Expense Voucher Update Error: " . $e->getMessage());
            return false;
        }
    }


    /* =========================================================================
     * 4. JOURNAL VOUCHER (JV)
     * ========================================================================= */

    /**
     * Reverse a Journal Voucher completely.
     * Cleanly deletes JV ledger rows and recalculates balances (zero noisy reversal rows).
     */
    public static function reverseJournalVoucher(JournalVoucher $voucher, $userId, bool $isVoid = true): bool
    {
        DB::beginTransaction();
        try {
            $jvid     = (string)$voucher->jvid;
            $branchId = (int)($voucher->branch_id ?? (auth()->check() ? auth()->user()->branch_id : 0));

            $affectedAccountIds = self::deleteVoucherLedgerEntries('manual', $jvid, $voucher->id ?: null);

            $vlQuery = VendorLedger::where(function ($q) use ($jvid) {
                $q->where('reference_id', $jvid)
                  ->orWhere('description', 'like', "Journal Voucher #{$jvid}%");
            });
            $affectedVendorRows = (clone $vlQuery)->get(['vendor_id', 'branch_id']);
            $vlQuery->delete();

            $clQuery = CustomerLedger::where(function ($q) use ($jvid) {
                $q->where('reference_id', $jvid)
                  ->orWhere('description', 'like', "Journal Voucher #{$jvid}%");
            });
            $affectedCustomerIds = (clone $clQuery)->pluck('customer_id')->toArray();
            $clQuery->delete();

            if ($voucher->debit_party_type === 'vendor') {
                $affectedVendorRows->push((object)['vendor_id' => (int)$voucher->debit_party_id, 'branch_id' => $branchId]);
            } elseif ($voucher->debit_party_type === 'customer') {
                $affectedCustomerIds[] = (int)$voucher->debit_party_id;
            } elseif ($voucher->debit_party_type === 'account' || is_numeric($voucher->debit_party_type)) {
                $affectedAccountIds[] = (int)$voucher->debit_party_id;
            }

            if ($voucher->credit_party_type === 'customer') {
                $affectedCustomerIds[] = (int)$voucher->credit_party_id;
            } elseif ($voucher->credit_party_type === 'vendor') {
                $affectedVendorRows->push((object)['vendor_id' => (int)$voucher->credit_party_id, 'branch_id' => $branchId]);
            } elseif ($voucher->credit_party_type === 'account' || is_numeric($voucher->credit_party_type)) {
                $affectedAccountIds[] = (int)$voucher->credit_party_id;
            }

            $vendorPairs = [];
            foreach ($affectedVendorRows as $vr) {
                $key = ((int)$vr->vendor_id) . ':' . ((int)($vr->branch_id ?? 0));
                $vendorPairs[$key] = [(int)$vr->vendor_id, (int)($vr->branch_id ?? 0)];
            }
            foreach ($vendorPairs as [$vId, $vBr]) {
                self::recalculateVendorLedger($vId, $vBr);
            }
            foreach (array_unique(array_filter(array_map('intval', $affectedCustomerIds))) as $cId) {
                self::recalculateCustomerLedger($cId);
            }
            foreach (array_unique(array_filter(array_map('intval', $affectedAccountIds))) as $accId) {
                AccountLedgerEntry::recalculateRunningBalance($accId);
            }

            // Mark Status
            if ($isVoid) {
                $voucher->status = 'voided';
                $voucher->save();
            }

            DB::commit();
            return true;
        } catch (\Exception $e) {
            DB::rollBack();
            self::$lastError = $e->getMessage();
            Log::error("JV Reversal Error: " . $e->getMessage());
            return false;
        }
    }

    /**
     * Post ledger entries for a Journal Voucher.
     */
    public static function applyJournalVoucher(JournalVoucher $voucher, array $data, $userId): bool
    {
        $amount          = (float)($data['amount'] ?? $voucher->amount);
        $jvid            = (string)$voucher->jvid;
        $voucherDate     = $data['voucher_date'] ?? $voucher->voucher_date ?? now()->toDateString();
        $branchId        = (int)($data['branch_id'] ?? $voucher->branch_id ?? 0);
        $remarks         = $data['remarks'] ?? $voucher->remarks ?? '';
        $debitPartyType  = $data['debit_party_type'] ?? $voucher->debit_party_type;
        $debitPartyId    = $data['debit_party_id'] ?? $voucher->debit_party_id;
        $creditPartyType = $data['credit_party_type'] ?? $voucher->credit_party_type;
        $creditPartyId   = $data['credit_party_id'] ?? $voucher->credit_party_id;

        $affectedAccountIds = self::deleteVoucherLedgerEntries('manual', $jvid, $voucher->id ?: null);

        $vlQuery = VendorLedger::where(function ($q) use ($jvid) {
            $q->where('reference_id', $jvid)
              ->orWhere('description', 'like', "Journal Voucher #{$jvid}%");
        });
        $affectedVendorRows = (clone $vlQuery)->get(['vendor_id', 'branch_id']);
        $vlQuery->delete();

        $clQuery = CustomerLedger::where(function ($q) use ($jvid) {
            $q->where('reference_id', $jvid)
              ->orWhere('description', 'like', "Journal Voucher #{$jvid}%");
        });
        $affectedCustomerIds = (clone $clQuery)->pluck('customer_id')->toArray();
        $clQuery->delete();

        // 1. DEBIT SIDE POSTING
        if ($debitPartyType === 'vendor') {
            $lastLedger = VendorLedger::where('vendor_id', $debitPartyId)
                ->where('branch_id', $branchId)
                ->orderBy('id', 'desc')
                ->first();

            $vendor          = Vendor::find($debitPartyId);
            $previousBalance = $lastLedger ? (float)$lastLedger->closing_balance : (float)($vendor->opening_balance ?? 0);

            VendorLedger::create([
                'vendor_id'        => $debitPartyId,
                'branch_id'        => $branchId,
                'admin_or_user_id' => $userId,
                'transaction_date' => $voucherDate,
                'description'      => "Journal Voucher #{$jvid} — Debit" . ($remarks ? " - {$remarks}" : ""),
                'opening_balance'  => $vendor->opening_balance ?? 0,
                'previous_balance' => $previousBalance,
                'debit_amount'     => $amount,
                'credit_amount'    => 0,
                'closing_balance'  => $previousBalance - $amount,
                'transaction_type' => 'journal',
                'reference_id'     => $jvid,
            ]);
            $affectedVendorRows->push((object)['vendor_id' => (int)$debitPartyId, 'branch_id' => $branchId]);
        } elseif ($debitPartyType === 'customer') {
            $lastLedger = CustomerLedger::where('customer_id', $debitPartyId)
                ->orderBy('id', 'desc')
                ->first();

            $customer        = Customer::find($debitPartyId);
            $previousBalance = $lastLedger ? (float)$lastLedger->closing_balance : (float)($customer->opening_balance ?? 0);

            CustomerLedger::create([
                'customer_id'      => $debitPartyId,
                'admin_or_user_id' => $userId,
                'previous_balance' => $previousBalance,
                'opening_balance'  => $customer->opening_balance ?? 0,
                'total_debit'      => $amount,
                'total_credit'     => 0,
                'closing_balance'  => $previousBalance + $amount,
                'transaction_type' => 'journal',
                'reference_id'     => $jvid,
                'description'      => "Journal Voucher #{$jvid} — Debit" . ($remarks ? " - {$remarks}" : ""),
            ]);
            $affectedCustomerIds[] = (int)$debitPartyId;
        } elseif ($debitPartyType === 'account' || is_numeric($debitPartyType)) {
            $accId   = $debitPartyId;
            $account = Account::find($accId);
            if ($account) {
                self::postLedgerEntry(
                    $account->id,
                    'manual',
                    $jvid,
                    $voucher->id,
                    $voucherDate,
                    "Journal Voucher #{$jvid} — Debit: " . ($remarks ?: 'N/A'),
                    $amount,
                    0,
                    $userId,
                    true,
                    true
                );
                $affectedAccountIds[] = (int)$account->id;
            }
        }

        // 2. CREDIT SIDE POSTING
        if ($creditPartyType === 'customer') {
            $lastLedger = CustomerLedger::where('customer_id', $creditPartyId)
                ->orderBy('id', 'desc')
                ->first();

            $customer        = Customer::find($creditPartyId);
            $previousBalance = $lastLedger ? (float)$lastLedger->closing_balance : (float)($customer->opening_balance ?? 0);

            CustomerLedger::create([
                'customer_id'      => $creditPartyId,
                'admin_or_user_id' => $userId,
                'previous_balance' => $previousBalance,
                'opening_balance'  => $customer->opening_balance ?? 0,
                'total_debit'      => 0,
                'total_credit'     => $amount,
                'closing_balance'  => $previousBalance - $amount,
                'transaction_type' => 'journal',
                'reference_id'     => $jvid,
                'description'      => "Journal Voucher #{$jvid} — Credit" . ($remarks ? " - {$remarks}" : ""),
            ]);
            $affectedCustomerIds[] = (int)$creditPartyId;
        } elseif ($creditPartyType === 'vendor') {
            $lastLedger = VendorLedger::where('vendor_id', $creditPartyId)
                ->where('branch_id', $branchId)
                ->orderBy('id', 'desc')
                ->first();

            $vendor          = Vendor::find($creditPartyId);
            $previousBalance = $lastLedger ? (float)$lastLedger->closing_balance : (float)($vendor->opening_balance ?? 0);

            VendorLedger::create([
                'vendor_id'        => $creditPartyId,
                'branch_id'        => $branchId,
                'admin_or_user_id' => $userId,
                'transaction_date' => $voucherDate,
                'description'      => "Journal Voucher #{$jvid} — Credit" . ($remarks ? " - {$remarks}" : ""),
                'opening_balance'  => $vendor->opening_balance ?? 0,
                'previous_balance' => $previousBalance,
                'debit_amount'     => 0,
                'credit_amount'    => $amount,
                'closing_balance'  => $previousBalance + $amount,
                'transaction_type' => 'journal',
                'reference_id'     => $jvid,
            ]);
            $affectedVendorRows->push((object)['vendor_id' => (int)$creditPartyId, 'branch_id' => $branchId]);
        } elseif ($creditPartyType === 'account' || is_numeric($creditPartyType)) {
            $accId   = $creditPartyId;
            $account = Account::find($accId);
            if ($account) {
                self::postLedgerEntry(
                    $account->id,
                    'manual',
                    $jvid,
                    $voucher->id,
                    $voucherDate,
                    "Journal Voucher #{$jvid} — Credit: " . ($remarks ?: 'N/A'),
                    0,
                    $amount,
                    $userId,
                    true,
                    true
                );
                $affectedAccountIds[] = (int)$account->id;
            }
        }

        $vendorPairs = [];
        foreach ($affectedVendorRows as $vr) {
            $key = ((int)$vr->vendor_id) . ':' . ((int)($vr->branch_id ?? 0));
            $vendorPairs[$key] = [(int)$vr->vendor_id, (int)($vr->branch_id ?? 0)];
        }
        foreach ($vendorPairs as [$vId, $vBr]) {
            self::recalculateVendorLedger($vId, $vBr);
        }
        foreach (array_unique(array_filter(array_map('intval', $affectedCustomerIds))) as $cId) {
            self::recalculateCustomerLedger($cId);
        }
        foreach (array_unique(array_filter(array_map('intval', $affectedAccountIds))) as $accId) {
            AccountLedgerEntry::recalculateRunningBalance($accId);
        }

        return true;
    }


    /* =========================================================================
     * 5. GENERAL LEDGER HELPER (AccountLedgerEntry)
     * ========================================================================= */

    /**
     * Post an entry into account_ledger_entries and maintain cumulative running balance.
     */
    public static function postLedgerEntry(
        int    $accountId,
        string $voucherType,
        string $voucherNo,
        ?int   $voucherId,
        string $date,
        ?string $description,
        float  $debit,
        float  $credit,
        $userId = null,
        bool   $allowMultiple = false,
        bool   $forceInsert = false
    ): void {
        $account = Account::find($accountId);
        if (!$account) return;

        // Get last running balance for this account
        $lastEntry = AccountLedgerEntry::where('account_id', $accountId)
            ->orderByDesc('id')
            ->first();

        if ($lastEntry) {
            $previousBalance = (float)$lastEntry->running_balance;
        } else {
            // Base balance
            $openingBalance = (float)($account->opening_balance ?? 0);

            if ($openingBalance != 0) {
                $obEntryNo = AccountLedgerEntry::generateEntryNo($accountId, 'opening_balance');
                AccountLedgerEntry::create([
                    'account_id'        => $accountId,
                    'branch_id'         => $account->branch_id ?? 0,
                    'voucher_type'      => 'opening_balance',
                    'voucher_no'        => null,
                    'voucher_id'        => null,
                    'entry_no'          => $obEntryNo,
                    'transaction_date'  => $account->opening_date ? (is_string($account->opening_date) ? substr($account->opening_date, 0, 10) : $account->opening_date->format('Y-m-d')) : ($account->created_at ? $account->created_at->format('Y-m-d') : now()->toDateString()),
                    'description'       => 'Opening Balance',
                    'debit'             => $openingBalance >= 0 ? $openingBalance : 0,
                    'credit'            => $openingBalance < 0 ? abs($openingBalance) : 0,
                    'running_balance'   => $openingBalance,
                    'created_by'        => $userId ?? auth()->id(),
                ]);
            }

            $previousBalance = $openingBalance;
        }

        // Account normal balance type calculation
        if (trim(strtolower($account->type ?? 'debit')) === 'credit') {
            $newBalance = $previousBalance + $credit - $debit;
        } else {
            $newBalance = $previousBalance + $debit - $credit;
        }

        $validVoucherTypes = ['opening_balance', 'receipt', 'payment', 'expense', 'manual'];
        $cleanVoucherType = in_array($voucherType, $validVoucherTypes) ? $voucherType : 'manual';

        // ✅ SAFE IDEMPOTENCY CHECK: Always scope by voucher_no when provided to prevent cross-table ID collisions (e.g. RET-11 vs PVID-011)
        if (!$forceInsert && ($voucherId || !empty($voucherNo))) {
            $query = AccountLedgerEntry::where('account_id', $accountId)
                ->where('voucher_type', $cleanVoucherType);

            if (!empty($voucherNo)) {
                $query->where(function ($q) use ($voucherNo, $voucherId) {
                    $q->where('voucher_no', $voucherNo);
                    if ($voucherId) {
                        $q->orWhere(function ($q2) use ($voucherId) {
                            $q2->where('voucher_id', $voucherId)
                               ->where(function ($q3) {
                                   $q3->whereNull('voucher_no')->orWhere('voucher_no', '');
                               });
                        });
                    }
                });
            } else {
                $query->where('voucher_id', $voucherId);
            }

            if ($allowMultiple && !empty($description)) {
                $query->where('description', $description);
            }

            $existing = $query->first();

            if ($existing) {
                $existing->update([
                    'voucher_no'       => $voucherNo,
                    'voucher_id'       => $voucherId ?? $existing->voucher_id,
                    'transaction_date' => $date,
                    'description'      => $description ?? ucfirst($cleanVoucherType) . ' Voucher #' . $voucherNo,
                    'debit'            => $debit,
                    'credit'           => $credit,
                ]);
                AccountLedgerEntry::recalculateRunningBalance($accountId);
                return;
            }
        }

        $entryNo = AccountLedgerEntry::generateEntryNo($accountId, $cleanVoucherType);

        AccountLedgerEntry::create([
            'account_id'        => $accountId,
            'branch_id'         => $account->branch_id ?? 0,
            'voucher_type'      => $cleanVoucherType,
            'voucher_no'        => $voucherNo,
            'voucher_id'        => $voucherId,
            'entry_no'          => $entryNo,
            'transaction_date'  => $date,
            'description'       => $description ?? ucfirst($cleanVoucherType) . ' Voucher #' . $voucherNo,
            'debit'             => $debit,
            'credit'            => $credit,
            'running_balance'   => $newBalance,
            'created_by'        => $userId ?? auth()->id(),
        ]);

        AccountLedgerEntry::recalculateRunningBalance($accountId);
    }

    /**
     * Safely decode database column into an array.
     * Handles:
     * - Already an array -> returns array_values
     * - JSON encoded array string -> returns decoded array
     * - JSON encoded scalar (e.g. "4", "500") -> returns [4], [500]
     * - Non-JSON string (e.g. "Cash/Bank", "INV-001") -> returns ["Cash/Bank"], ["INV-001"]
     * - Numeric/scalar value -> returns [value]
     * - Null / empty -> returns []
     */
    public static function safeDecodeArray($value): array
    {
        if (is_array($value)) {
            return array_values($value);
        }
        if ($value === null || $value === '') {
            return [];
        }
        if (is_string($value)) {
            $trimmed = trim($value);
            if ($trimmed === '' || $trimmed === 'null') {
                return [];
            }
            $decoded = json_decode($trimmed, true);
            if (json_last_error() === JSON_ERROR_NONE) {
                if (is_array($decoded)) {
                    return array_values($decoded);
                }
                if ($decoded !== null && $decoded !== '') {
                    return [$decoded];
                }
                return [];
            }
            // If not valid JSON, treat as raw single value string (e.g. "Cash/Bank" or "INV-0005")
            return [$trimmed];
        }
        // Numbers, etc.
        return [$value];
    }

    /**
     * Get the specific amount allocated to a party from a voucher.
     * Supports both multi-party JSON arrays and legacy single-party scalars.
     */
    public static function getPartyAmount($voucher, $partyId, ?string $expectedType = null): float
    {
        $vObj = is_array($voucher) ? (object)$voucher : $voucher;

        $partyTypes   = self::safeDecodeArray($vObj->type ?? null);
        $partyIds     = self::safeDecodeArray($vObj->party_id ?? null);
        $partyAmounts = self::safeDecodeArray($vObj->party_amount ?? null);

        // If single scalar legacy voucher
        if (empty($partyIds) && !empty($vObj->party_id)) {
            if ((string)$vObj->party_id === (string)$partyId) {
                if ($expectedType) {
                    $pType = (string)($vObj->type ?? '');
                    if ($pType && $pType !== $expectedType && !($expectedType === 'customer' && in_array($pType, ['customer', 'walkin', 'SALE_RECEIPT']))) {
                        return 0.0;
                    }
                }
                return (float)($vObj->total_amount ?? $vObj->debit_amount ?? $vObj->credit_amount ?? 0);
            }
            return 0.0;
        }

        $total = 0.0;
        foreach ($partyIds as $idx => $pId) {
            if ((string)$pId === (string)$partyId) {
                if ($expectedType) {
                    $pType = $partyTypes[$idx] ?? ($partyTypes[0] ?? null);
                    if ($pType && $pType !== $expectedType && !($expectedType === 'customer' && in_array($pType, ['customer', 'walkin', 'SALE_RECEIPT']))) {
                        continue;
                    }
                }

                $amt = isset($partyAmounts[$idx]) && is_numeric($partyAmounts[$idx])
                    ? (float)$partyAmounts[$idx]
                    : (count($partyIds) === 1 ? (float)($vObj->total_amount ?? $vObj->debit_amount ?? $vObj->credit_amount ?? 0) : 0.0);
                $total += $amt;
            }
        }

        return (float)$total;
    }

    /**
     * Scope a database query to match a specific party in single or multi-party vouchers.
     */
    public static function scopePartyQuery($query, $partyId, string $column = 'party_id')
    {
        return $query->where(function ($q) use ($partyId, $column) {
            $q->where($column, (string)$partyId)
              ->orWhere($column, $partyId)
              ->orWhere($column, 'LIKE', '%"' . $partyId . '"%')
              ->orWhere($column, 'LIKE', '%[' . $partyId . ',%')
              ->orWhere($column, 'LIKE', '%, ' . $partyId . ',%')
              ->orWhere($column, 'LIKE', '%, ' . $partyId . ']%')
              ->orWhere($column, 'LIKE', '%[' . $partyId . ']%');
        });
    }

    /**
     * Recalculate customer running balance from start to finish in strict chronological order
     */
    public static function recalculateCustomerLedger(int $customerId): void
    {
        $customer = Customer::find($customerId);
        if (!$customer) return;

        $entries = CustomerLedger::where('customer_id', $customerId)
            ->orderByRaw("COALESCE(created_at, '1970-01-01') ASC")
            ->orderBy('id', 'asc')
            ->get();
        $running = (float)($customer->opening_balance ?? 0);

        foreach ($entries as $entry) {
            $entry->previous_balance = $running;
            $running = $running + (float)$entry->total_debit - (float)$entry->total_credit;
            $entry->closing_balance = $running;
            $entry->save();

            // Sync sales table so invoices match the recalculated ledger
            if ($entry->transaction_type === 'Sale' && is_numeric($entry->reference_id)) {
                DB::table('sales')->where('id', (int)$entry->reference_id)->update([
                    'previous_balance' => $entry->previous_balance,
                    'total_balance'    => $entry->closing_balance,
                ]);
            }
        }
    }

    /**
     * Recalculate vendor running balance from start to finish in strict chronological order
     */
    public static function recalculateVendorLedger(int $vendorId, int $branchId = 0): void
    {
        $vendor = Vendor::find($vendorId);
        if (!$vendor) return;

        $query = VendorLedger::where('vendor_id', $vendorId)
            ->orderByRaw("CASE WHEN transaction_type IS NULL AND reference_id IS NULL THEN 0 ELSE 1 END ASC")
            ->orderByRaw("COALESCE(transaction_date, DATE(created_at), '1970-01-01') ASC")
            ->orderBy('id', 'asc');
        if ($branchId > 0) {
            $query->where('branch_id', $branchId);
        }
        $entries = $query->get();

        // If VendorController already inserted an explicit opening row (transaction_type IS NULL and reference_id IS NULL),
        // starting $running at $vendor->opening_balance would double-count it.
        $hasOpeningRow = $entries->contains(function ($e) {
            return empty($e->transaction_type) && empty($e->reference_id);
        });
        $includeOpening = !$hasOpeningRow && ($branchId <= 0 || (int)($vendor->branch_id ?? 0) === $branchId);
        $running = $includeOpening ? (float)($vendor->opening_balance ?? 0) : 0.0;

        foreach ($entries as $entry) {
            $entry->previous_balance = $running;
            $running = $running - (float)$entry->debit_amount + (float)$entry->credit_amount;
            $entry->closing_balance = $running;
            $entry->running_balance = $running;
            $entry->save();
        }
    }
}


