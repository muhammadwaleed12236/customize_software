<?php

namespace App\Http\Controllers;

use App\Models\Account;
use App\Models\AccountLedgerEntry;
use App\Models\Branch;
use App\Models\Customer;
use App\Models\CustomerLedger;
use App\Models\EmployeeLedger;
use App\Models\EmployeeReceiptVoucher;
use App\Models\ReceiptsVoucher;
use App\Models\SalesOfficer;
use App\Models\User;
use App\Services\VoucherService;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\DB;

class EmployeeReceiptVoucherController extends Controller
{
    private function isSuperAdmin(): bool
    {
        return Auth::check() && Auth::user()->hasAnyRole(['super admin', 'Super Admin']);
    }

    private function canViewAll(): bool
    {
        return $this->isSuperAdmin() || (Auth::check() && Auth::user()->can('employee.receipt.view.all'));
    }

    private function canPost(): bool
    {
        return $this->isSuperAdmin() || (Auth::check() && Auth::user()->can('employee.receipt.post'));
    }

    public function index(Request $request)
    {
        $user       = Auth::user();
        $isSuper    = $this->isSuperAdmin();
        $canViewAll = $this->canViewAll();
        $canPost    = $this->canPost();

        $query = EmployeeReceiptVoucher::with(['employee', 'customer', 'branch', 'account', 'poster'])
            ->orderBy('id', 'desc');

        if (!$isSuper && $user?->branch_id) {
            $query->where('branch_id', (int) $user->branch_id);
        }

        if (!$canViewAll) {
            $query->where('employee_id', (int) $user->id);
        } elseif ($request->filled('employee_id') && $request->employee_id !== 'all') {
            $query->where('employee_id', (int) $request->employee_id);
        }

        if ($request->filled('status') && in_array($request->status, ['pending', 'posted', 'rejected'])) {
            $query->where('status', $request->status);
        }

        if ($request->filled('date_from')) {
            $query->whereDate('collection_date', '>=', $request->date_from);
        }
        if ($request->filled('date_to')) {
            $query->whereDate('collection_date', '<=', $request->date_to);
        }

        $vouchers = $query->get();

        // KPI Summary
        $baseSummary = EmployeeReceiptVoucher::query()
            ->when(!$isSuper && $user?->branch_id, fn($q) => $q->where('branch_id', (int) $user->branch_id))
            ->when(!$canViewAll, fn($q) => $q->where('employee_id', (int) $user->id));

        $pendingAmount = (float) (clone $baseSummary)->where('status', 'pending')->sum('amount');
        $pendingCount  = (int) (clone $baseSummary)->where('status', 'pending')->count();
        $postedAmount  = (float) (clone $baseSummary)->where('status', 'posted')->sum('amount');

        $employees = SalesOfficer::when(!$isSuper && $user?->branch_id, fn($q) => $q->where('branch_id', (int) $user->branch_id))
            ->orderBy('name')->get();

        $accounts = SaleController::getCashBankAccountsQuery(!$isSuper ? $user?->branch_id : null)->get();

        return view('admin_panel.employee_receipts.index', compact(
            'vouchers',
            'employees',
            'accounts',
            'pendingAmount',
            'pendingCount',
            'postedAmount',
            'canViewAll',
            'canPost',
            'isSuper'
        ));
    }

    public function create()
    {
        $user       = Auth::user();
        $isSuper    = $this->isSuperAdmin();
        $canViewAll = $this->canViewAll();
        $branchId   = !$isSuper ? ($user?->branch_id ?? null) : null;

        $branches = $isSuper
            ? Branch::orderBy('name')->get()
            : Branch::where('id', $user?->branch_id)->get();

        $customers = Customer::when($branchId, fn($q) => $q->where('branch_id', $branchId))
            ->where(function ($q) {
                $q->whereNull('status')->orWhereNotIn('status', ['0', 'inactive']);
            })
            ->orderBy('customer_name')
            ->get();

        $employees = SalesOfficer::when($branchId, fn($q) => $q->where('branch_id', $branchId))->orderBy('name')->get();
        $matchedSalesman = null;
        if (!$canViewAll && $user) {
            $matchedSalesman = $employees->first(fn($so) => strtolower(trim($so->name)) === strtolower(trim($user->name)))
                ?? $employees->first();
        }

        $nextVoucherNo = EmployeeReceiptVoucher::generateVoucherNo();

        return view('admin_panel.employee_receipts.create', compact(
            'branches',
            'customers',
            'employees',
            'matchedSalesman',
            'nextVoucherNo',
            'canViewAll',
            'isSuper'
        ));
    }

    public function store(Request $request)
    {
        $user       = Auth::user();
        $isSuper    = $this->isSuperAdmin();
        $canViewAll = $this->canViewAll();

        $request->validate([
            'customer_id'     => 'required|exists:customers,id',
            'collection_date' => 'required|date',
            'payment_mode'    => 'required|in:cash,cheque,pdc,online',
            'amount'          => 'required|numeric|min:0.01',
            'instrument_no'   => 'nullable|string|max:100',
            'instrument_date' => 'nullable|date',
            'remarks'         => 'nullable|string|max:500',
        ]);

        // Strict permission check: non-admin/non-view-all employees can only submit for themselves
        $employeeId = ($canViewAll && $request->filled('employee_id'))
            ? (int) $request->input('employee_id')
            : (int) $user->id;

        $customer = Customer::findOrFail((int) $request->input('customer_id'));
        $branchId = $isSuper
            ? (int) ($request->input('branch_id') ?: $customer->branch_id ?: $user->branch_id ?: 1)
            : (int) ($user->branch_id ?: $customer->branch_id ?: 1);

        $voucher = null;
        DB::transaction(function () use ($request, $employeeId, $customer, $branchId, $user, &$voucher) {
            $voucherNo = EmployeeReceiptVoucher::generateVoucherNo();
            $modeLabel = strtoupper($request->input('payment_mode'));
            $amount    = round((float) $request->input('amount'), 2);
            $colDate   = $request->input('collection_date');

            $voucher = EmployeeReceiptVoucher::create([
                'voucher_no'      => $voucherNo,
                'branch_id'       => $branchId,
                'employee_id'     => $employeeId,
                'customer_id'     => $customer->id,
                'collection_date' => $colDate,
                'collection_time' => now()->format('H:i:s'),
                'payment_mode'    => $request->input('payment_mode'),
                'instrument_no'   => $request->input('instrument_no'),
                'instrument_date' => $request->input('instrument_date') ?: null,
                'amount'          => $amount,
                'status'          => 'pending',
                'remarks'         => $request->input('remarks'),
                'created_by'      => $user->id,
            ]);

            // Record ONLY in Employee Personal Recovery Ledger (Customer & Shop Cash stay untouched until Posted!)
            EmployeeLedger::create([
                'employee_id'      => $employeeId,
                'branch_id'        => $branchId,
                'reference_id'     => $voucher->id,
                'transaction_type' => 'collection',
                'transaction_date' => $colDate,
                'description'      => "Collection {$voucherNo} from {$customer->customer_name} ({$modeLabel}" . ($voucher->instrument_no ? " #{$voucher->instrument_no}" : '') . ")",
                'debit'            => $amount,
                'credit'           => 0,
                'running_balance'  => 0,
                'created_by'       => $user->id,
            ]);

            EmployeeLedger::recalculateBalance($employeeId);
        });

        $redirectRoute = (Auth::user()->hasRole('super admin') || Auth::user()->canAny(['employee.receipt.view', 'employee.receipt.post']))
            ? 'employee.receipts.index'
            : 'employee.receipts.create';

        return redirect()
            ->route($redirectRoute)
            ->with('success', "Voucher {$voucher->voucher_no} submitted! Added to salesman recovery ledger (pending accountant receive).");
    }

    public function post(Request $request, $id)
    {
        if (!$this->canPost()) {
            abort(403, 'You do not have permission to receive/post employee receipt vouchers.');
        }

        $request->validate([
            'account_id' => 'required|exists:accounts,id',
        ]);

        $accountId = (int) $request->input('account_id');
        $user      = Auth::user();

        try {
            $resultMsg = '';
            DB::transaction(function () use ($id, $accountId, $user, &$resultMsg) {
                $voucher = EmployeeReceiptVoucher::with(['employee', 'customer'])
                    ->lockForUpdate()
                    ->findOrFail($id);

                if ($voucher->status !== 'pending') {
                    throw new \RuntimeException("Voucher {$voucher->voucher_no} is already {$voucher->status}.");
                }

                $account = Account::findOrFail($accountId);
                $amount  = (float) $voucher->amount;
                $postDate = now()->toDateString();
                $postTs   = now();
                $empName  = $voucher->employee?->name ?? ('Emp #' . $voucher->employee_id);
                $custName = $voucher->customer?->customer_name ?? ('Cust #' . $voucher->customer_id);
                $modeLabel = strtoupper($voucher->payment_mode);

                // 1. Employee Ledger -> CREDIT (minus from employee cash-in-hand)
                EmployeeLedger::create([
                    'employee_id'      => $voucher->employee_id,
                    'branch_id'        => $voucher->branch_id,
                    'reference_id'     => $voucher->id,
                    'transaction_type' => 'settlement',
                    'transaction_date' => $postDate,
                    'description'      => "Received by Accounts ({$account->title}) — {$voucher->voucher_no} ({$custName})",
                    'debit'            => 0,
                    'credit'           => $amount,
                    'running_balance'  => 0,
                    'created_by'       => $user->id,
                ]);
                EmployeeLedger::recalculateBalance((int) $voucher->employee_id);

                // 2. Create official ReceiptsVoucher record for full ERP history
                $rvid = ReceiptsVoucher::generateRVID($user->id);
                $rv = ReceiptsVoucher::create([
                    'branch_id'        => $voucher->branch_id,
                    'rvid'             => $rvid,
                    'receipt_date'     => $postDate,
                    'entry_date'       => $postDate,
                    'type'             => 'customer',
                    'party_id'         => $voucher->customer_id,
                    'tel'              => $voucher->customer?->mobile ?? '',
                    'party_amount'     => $amount,
                    'remarks'          => "Employee Recovery {$voucher->voucher_no} by {$empName} ({$modeLabel})" . ($voucher->remarks ? " — {$voucher->remarks}" : ''),
                    'reference_no'     => $voucher->instrument_no ?: $voucher->voucher_no,
                    'row_account_head' => json_encode([$account->head_id]),
                    'row_account_id'   => json_encode([$account->id]),
                    'amount'           => json_encode([$amount]),
                    'total_amount'     => $amount,
                    'processed'        => true,
                ]);

                // 3. Customer Ledger -> CREDIT (customer owes less)
                CustomerLedger::create([
                    'customer_id'      => $voucher->customer_id,
                    'transaction_type' => 'Receipt Voucher',
                    'reference_id'     => $rv->id,
                    'description'      => "Receipt {$rvid} (via {$empName} / {$voucher->voucher_no} - {$modeLabel})",
                    'admin_or_user_id' => $user->id,
                    'opening_balance'  => 0,
                    'previous_balance' => 0,
                    'total_debit'      => 0,
                    'total_credit'     => $amount,
                    'closing_balance'  => 0,
                    'created_at'       => $postTs,
                    'updated_at'       => $postTs,
                ]);
                VoucherService::recalculateCustomerLedger((int) $voucher->customer_id);

                // 4. Shop Cash/Bank Account Ledger -> DEBIT (money received into shop account)
                VoucherService::postLedgerEntry(
                    $account->id,
                    'receipt',
                    $rvid,
                    $rv->id,
                    $postDate,
                    "Employee Recovery {$voucher->voucher_no} ({$empName} ← {$custName}, {$modeLabel})",
                    $amount,
                    0,
                    $user->id,
                    true,
                    true
                );

                // 5. Mark Employee Receipt Voucher as Posted (immutable)
                $voucher->update([
                    'status'             => 'posted',
                    'account_id'         => $account->id,
                    'receipt_voucher_id' => $rv->id,
                    'posted_by'          => $user->id,
                    'posted_at'          => $postTs,
                ]);

                $resultMsg = "Voucher {$voucher->voucher_no} received & posted! Employee ledger reduced, Customer ledger adjusted, and {$account->title} credited ({$rvid}).";
            });

            return back()->with('success', $resultMsg);
        } catch (\Exception $e) {
            return back()->with('error', 'Failed to post voucher: ' . $e->getMessage());
        }
    }

    public function reject(Request $request, $id)
    {
        if (!$this->canPost()) {
            abort(403, 'You do not have permission to reject employee receipt vouchers.');
        }

        $reason = trim((string) $request->input('rejection_reason', 'Rejected by accounts'));

        try {
            DB::transaction(function () use ($id, $reason) {
                $voucher = EmployeeReceiptVoucher::lockForUpdate()->findOrFail($id);
                if ($voucher->status !== 'pending') {
                    throw new \RuntimeException("Voucher {$voucher->voucher_no} is already {$voucher->status}.");
                }

                // Reverse employee ledger debit cleanly
                EmployeeLedger::create([
                    'employee_id'      => $voucher->employee_id,
                    'branch_id'        => $voucher->branch_id,
                    'reference_id'     => $voucher->id,
                    'transaction_type' => 'reversal',
                    'transaction_date' => now()->toDateString(),
                    'description'      => "Rejected {$voucher->voucher_no}: {$reason}",
                    'debit'            => 0,
                    'credit'           => (float) $voucher->amount,
                    'running_balance'  => 0,
                    'created_by'       => Auth::id(),
                ]);
                EmployeeLedger::recalculateBalance((int) $voucher->employee_id);

                $voucher->update([
                    'status'           => 'rejected',
                    'rejection_reason' => $reason,
                    'posted_by'        => Auth::id(),
                    'posted_at'        => now(),
                ]);
            });

            return back()->with('success', 'Voucher rejected and reversed from employee ledger.');
        } catch (\Exception $e) {
            return back()->with('error', 'Failed to reject voucher: ' . $e->getMessage());
        }
    }

    public function ledger(Request $request)
    {
        $user       = Auth::user();
        $isSuper    = $this->isSuperAdmin();
        $canViewAll = $this->canViewAll();

        $employees = SalesOfficer::when(!$isSuper && $user?->branch_id, fn($q) => $q->where('branch_id', (int) $user->branch_id))
            ->orderBy('name')->get();

        $selectedEmployeeId = $canViewAll
            ? ($request->filled('employee_id') && $request->employee_id !== 'all' ? (int) $request->employee_id : null)
            : (int) $user->id;

        $entriesQuery = EmployeeLedger::with(['employee', 'branch'])
            ->orderBy('transaction_date', 'asc')
            ->orderBy('id', 'asc');

        if (!$isSuper && $user?->branch_id) {
            $entriesQuery->where('branch_id', (int) $user->branch_id);
        }
        if ($selectedEmployeeId) {
            $entriesQuery->where('employee_id', $selectedEmployeeId);
        }
        if ($request->filled('date_from')) {
            $entriesQuery->whereDate('transaction_date', '>=', $request->date_from);
        }
        if ($request->filled('date_to')) {
            $entriesQuery->whereDate('transaction_date', '<=', $request->date_to);
        }

        $entries = $entriesQuery->get();

        // Summary per employee (Pending balance with each employee)
        $employeeBalances = EmployeeLedger::select(
            'employee_id',
            DB::raw('SUM(debit) as total_collected'),
            DB::raw('SUM(credit) as total_settled'),
            DB::raw('SUM(debit) - SUM(credit) as pending_balance')
        )
            ->when(!$isSuper && $user?->branch_id, fn($q) => $q->where('branch_id', (int) $user->branch_id))
            ->when(!$canViewAll, fn($q) => $q->where('employee_id', (int) $user->id))
            ->groupBy('employee_id')
            ->with('employee')
            ->get();

        return view('admin_panel.employee_receipts.ledger', compact(
            'employees',
            'selectedEmployeeId',
            'entries',
            'employeeBalances',
            'canViewAll'
        ));
    }

    public function print($id)
    {
        $voucher = EmployeeReceiptVoucher::with(['employee', 'customer', 'branch', 'account', 'poster'])->findOrFail($id);

        if (!$this->canViewAll() && (int) $voucher->employee_id !== (int) Auth::id()) {
            abort(403, 'Unauthorized access to this voucher.');
        }

        return view('admin_panel.employee_receipts.print', compact('voucher'));
    }
}
