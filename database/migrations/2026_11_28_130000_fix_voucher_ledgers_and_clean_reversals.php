<?php

use App\Models\Account;
use App\Models\AccountLedgerEntry;
use App\Models\CustomerLedger;
use App\Models\ExpenseVoucher;
use App\Models\PaymentVoucher;
use App\Models\ReceiptsVoucher;
use App\Models\VendorLedger;
use App\Services\VoucherService;
use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        if (!Schema::hasTable('account_ledger_entries') || !Schema::hasTable('payment_vouchers')) {
            return;
        }

        DB::transaction(function () {
            $affectedAccountIds  = [];
            $affectedVendorIds   = [];
            $affectedCustomerIds = [];

            // 1. Remove legacy manual "Reversal of ..." ALE entries (e.g. EVID-010 ALE #2262-2264)
            $legacyRevAles = AccountLedgerEntry::where('description', 'like', 'Reversal of %')
                ->whereIn('voucher_type', ['manual', 'payment', 'receipt', 'expense'])
                ->get();
            foreach ($legacyRevAles as $ale) {
                $affectedAccountIds[] = (int) $ale->account_id;
                $ale->delete();
            }

            // Remove legacy 'reversal' rows in vendor_ledgers (keep any tied to JVID-* if active JV)
            if (Schema::hasTable('vendor_ledgers')) {
                $legacyRevVls = VendorLedger::where('transaction_type', 'reversal')
                    ->where(function ($q) {
                        $q->whereNull('reference_id')
                          ->orWhere('reference_id', 'not like', 'JVID-%');
                    })
                    ->get();
                foreach ($legacyRevVls as $vl) {
                    $affectedVendorIds[] = (int) $vl->vendor_id;
                    $vl->forceDelete();
                }
            }

            if (Schema::hasTable('customer_ledgers')) {
                $legacyRevCls = CustomerLedger::where('transaction_type', 'reversal')
                    ->where(function ($q) {
                        $q->whereNull('reference_id')
                          ->orWhere('reference_id', 'not like', 'JVID-%');
                    })
                    ->get();
                foreach ($legacyRevCls as $cl) {
                    $affectedCustomerIds[] = (int) $cl->customer_id;
                    $cl->delete();
                }
            }

            // 2. Remove stale ledger entries on ALL voided vouchers globally
            foreach (PaymentVoucher::where('status', 'voided')->get() as $voidPv) {
                $stale = AccountLedgerEntry::where('voucher_no', $voidPv->pvid)
                    ->whereIn('voucher_type', ['payment', 'manual'])
                    ->get();
                foreach ($stale as $s) {
                    $affectedAccountIds[] = (int) $s->account_id;
                    $s->delete();
                }
                if (Schema::hasTable('vendor_ledgers')) {
                    foreach (VendorLedger::where('reference_id', $voidPv->pvid)->get() as $vl) {
                        $affectedVendorIds[] = (int) $vl->vendor_id;
                        $vl->forceDelete();
                    }
                }
                if (Schema::hasTable('customer_ledgers')) {
                    foreach (CustomerLedger::where('reference_id', $voidPv->pvid)->get() as $cl) {
                        $affectedCustomerIds[] = (int) $cl->customer_id;
                        $cl->delete();
                    }
                }
            }

            foreach (ReceiptsVoucher::where('status', 'voided')->get() as $voidRv) {
                $stale = AccountLedgerEntry::where('voucher_no', $voidRv->rvid)
                    ->whereIn('voucher_type', ['receipt', 'manual'])
                    ->get();
                foreach ($stale as $s) {
                    $affectedAccountIds[] = (int) $s->account_id;
                    $s->delete();
                }
                if (Schema::hasTable('customer_ledgers')) {
                    foreach (CustomerLedger::where('reference_id', $voidRv->rvid)->get() as $cl) {
                        $affectedCustomerIds[] = (int) $cl->customer_id;
                        $cl->delete();
                    }
                }
                if (Schema::hasTable('vendor_ledgers')) {
                    foreach (VendorLedger::where('reference_id', $voidRv->rvid)->get() as $vl) {
                        $affectedVendorIds[] = (int) $vl->vendor_id;
                        $vl->forceDelete();
                    }
                }
            }

            foreach (ExpenseVoucher::where('status', 'voided')->get() as $voidEv) {
                $stale = AccountLedgerEntry::where('voucher_no', $voidEv->evid)
                    ->whereIn('voucher_type', ['expense', 'manual'])
                    ->get();
                foreach ($stale as $s) {
                    $affectedAccountIds[] = (int) $s->account_id;
                    $s->delete();
                }
                if (Schema::hasTable('vendor_ledgers')) {
                    foreach (VendorLedger::where('reference_id', $voidEv->evid)->get() as $vl) {
                        $affectedVendorIds[] = (int) $vl->vendor_id;
                        $vl->forceDelete();
                    }
                }
                if (Schema::hasTable('customer_ledgers')) {
                    foreach (CustomerLedger::where('reference_id', $voidEv->evid)->get() as $cl) {
                        $affectedCustomerIds[] = (int) $cl->customer_id;
                        $cl->delete();
                    }
                }
            }

            // 3. Ensure active Purchase-linked PVs have processed = 1 & status = 'active'
            PaymentVoucher::where(function ($q) {
                $q->whereNull('status')->orWhere('status', '!=', 'voided');
            })->where(function ($q) {
                $q->whereNull('processed')->orWhere('processed', 0);
            })->update([
                'processed' => 1,
                'status'    => 'active',
            ]);

            // 4. Repair active non-purchase Payment Vouchers with missing or mismatched ALE totals
            $activePvs = PaymentVoucher::where(function ($q) {
                $q->whereNull('status')->orWhere('status', '!=', 'voided');
            })->orderBy('id')->get();

            foreach ($activePvs as $pv) {
                $isPurchaseLinked = str_contains((string) $pv->remarks, 'Payment for Purchase');

                if ($isPurchaseLinked) {
                    // Ensure voucher_id is linked properly on Purchase PV ALEs without touching VendorLedger
                    AccountLedgerEntry::where('voucher_type', 'payment')
                        ->where('voucher_no', $pv->pvid)
                        ->whereNull('voucher_id')
                        ->update(['voucher_id' => $pv->id]);
                    continue;
                }

                $ales = AccountLedgerEntry::where('voucher_type', 'payment')
                    ->where('voucher_no', $pv->pvid)
                    ->get();

                $needsRepair = false;

                $rowAccs = VoucherService::safeDecodeArray($pv->row_account_id);
                if (empty($rowAccs) && is_numeric($pv->row_account_id)) {
                    $rowAccs = [(int) $pv->row_account_id];
                }
                $rowAmts = VoucherService::safeDecodeArray($pv->amount);
                if (empty($rowAmts) && is_numeric($pv->total_amount)) {
                    $rowAmts = [(float) $pv->total_amount];
                }

                $expectedByAcc = [];
                foreach ($rowAccs as $i => $aid) {
                    if (!$aid) continue;
                    $amt = isset($rowAmts[$i]) && is_numeric($rowAmts[$i])
                        ? (float) $rowAmts[$i]
                        : (count($rowAccs) === 1 ? (float) $pv->total_amount : 0.0);
                    $expectedByAcc[(int) $aid] = ($expectedByAcc[(int) $aid] ?? 0.0) + $amt;
                }

                foreach ($expectedByAcc as $aid => $expCr) {
                    $actCr = (float) $ales->where('account_id', $aid)->sum('credit');
                    if (abs($actCr - $expCr) > 0.01) {
                        $needsRepair = true;
                        break;
                    }
                }

                if (!$needsRepair) {
                    $pTypes = VoucherService::safeDecodeArray($pv->type);
                    $pIds   = VoucherService::safeDecodeArray($pv->party_id);
                    $pAmts  = VoucherService::safeDecodeArray($pv->party_amount);
                    if (empty($pIds) && !empty($pv->party_id)) {
                        $pIds   = [$pv->party_id];
                        $pTypes = [$pv->type];
                        $pAmts  = [(float) $pv->total_amount];
                    }

                    $expPartyAcc = [];
                    foreach ($pIds as $i => $pid) {
                        if (!$pid) continue;
                        $pt = strtolower(trim((string) ($pTypes[$i] ?? ($pTypes[0] ?? 'vendor'))));
                        if (is_numeric($pt) || in_array($pt, ['account', 'ledger']) || !in_array($pt, ['vendor', 'customer', 'walkin', 'sale_receipt', 'local_market'])) {
                            $pa = isset($pAmts[$i]) && is_numeric($pAmts[$i])
                                ? (float) $pAmts[$i]
                                : (count($pIds) === 1 ? (float) $pv->total_amount : 0.0);
                            $expPartyAcc[(int) $pid] = ($expPartyAcc[(int) $pid] ?? 0.0) + $pa;
                        }
                    }

                    foreach ($expPartyAcc as $pid => $expDr) {
                        $actDr = (float) $ales->where('account_id', $pid)->sum('debit');
                        if (abs($actDr - $expDr) > 0.01) {
                            $needsRepair = true;
                            break;
                        }
                    }
                }

                if ($needsRepair) {
                    foreach ($ales as $a) {
                        $affectedAccountIds[] = (int) $a->account_id;
                    }
                    VoucherService::applyPaymentVoucher($pv, [], 1);
                }
            }

            // 5. Repair active Expense Vouchers with corrupted debit/credit (e.g. EVID-018)
            $activeEvs = ExpenseVoucher::where(function ($q) {
                $q->whereNull('status')->orWhere('status', '!=', 'voided');
            })->orderBy('id')->get();

            foreach ($activeEvs as $ev) {
                $ales = AccountLedgerEntry::where('voucher_type', 'expense')
                    ->where('voucher_no', $ev->evid)
                    ->get();

                $rowAccs = VoucherService::safeDecodeArray($ev->row_account_id);
                $rowAmts = VoucherService::safeDecodeArray($ev->amount);
                $expRowDr = 0.0;
                $expRowCr = 0.0;
                foreach ($rowAccs as $i => $aid) {
                    if (!$aid) continue;
                    $amt = isset($rowAmts[$i]) && is_numeric($rowAmts[$i]) ? (float) $rowAmts[$i] : 0.0;
                    $acc = Account::with('head')->find((int) $aid);
                    $hName = strtolower($acc?->head?->name ?? '');
                    if (str_contains($hName, 'cash') || str_contains($hName, 'bank')) {
                        $expRowCr += $amt;
                    } else {
                        $expRowDr += $amt;
                    }
                }
                $actDr = (float) $ales->sum('debit');
                if (abs($actDr - $expRowDr) > 0.01 || ($expRowDr > 0 && $actDr <= 0.01)) {
                    foreach ($ales as $a) {
                        $affectedAccountIds[] = (int) $a->account_id;
                    }
                    if (empty($ev->branch_id)) {
                        $firstParty = VoucherService::safeDecodeArray($ev->party_id)[0] ?? $ev->party_id;
                        $pAcc = $firstParty ? Account::find((int) $firstParty) : null;
                        if ($pAcc && $pAcc->branch_id) {
                            $ev->branch_id = (int) $pAcc->branch_id;
                            $ev->save();
                        }
                    }
                    VoucherService::applyExpenseVoucher($ev, [], 1);
                }
            }

            // 6. Sync ALE branch_id with its owning Account branch_id (fixes stale branch_id=1 entries)
            $accountBranches = Account::pluck('branch_id', 'id');
            foreach ($accountBranches as $accId => $accBranchId) {
                if ($accBranchId) {
                    AccountLedgerEntry::where('account_id', $accId)
                        ->where('branch_id', '!=', (int) $accBranchId)
                        ->update(['branch_id' => (int) $accBranchId]);
                }
            }

            // 7. Recalculate affected vendor & customer ledgers + ALL account running balances
            foreach (array_unique(array_filter($affectedVendorIds)) as $vId) {
                VoucherService::recalculateVendorLedger($vId);
            }
            foreach (array_unique(array_filter($affectedCustomerIds)) as $cId) {
                VoucherService::recalculateCustomerLedger($cId);
            }
            foreach (Account::pluck('id') as $accId) {
                AccountLedgerEntry::recalculateRunningBalance((int) $accId);
            }
        });
    }

    public function down(): void
    {
        // Data integrity cleanup migration - no rollback
    }
};
