<?php

namespace Tests\Feature;

use App\Http\Controllers\AccountsHeadController;
use App\Models\Account;
use App\Models\AccountHead;
use App\Models\AccountLedgerEntry;
use App\Models\Branch;
use App\Models\Customer;
use App\Models\CustomerLedger;
use App\Models\ExpenseVoucher;
use App\Models\JournalVoucher;
use App\Models\PaymentVoucher;
use App\Models\Purchase;
use App\Models\ReceiptsVoucher;
use App\Models\Sale;
use App\Models\SalesReturn;
use App\Models\User;
use App\Models\Vendor;
use App\Models\VendorLedger;
use App\Services\VoucherService;
use Illuminate\Support\Facades\DB;
use Spatie\Permission\Models\Role;
use Tests\TestCase;

class VoucherSystemTest extends TestCase
{
    protected User $admin;
    protected Branch $branchA;
    protected Branch $branchB;
    protected AccountHead $cashHead;
    protected AccountHead $expenseHead;
    protected Account $cashAccA;
    protected Account $bankAccA;
    protected Account $partyGlAccB;
    protected Account $expenseAccA;
    protected Vendor $vendorA;
    protected Vendor $vendorB;
    protected Customer $customerA;

    protected function setUp(): void
    {
        parent::setUp();

        if (DB::connection()->getDatabaseName() !== 'binsult1_aminsons_test') {
            $this->fail('Refusing to run destructive test suite outside isolated binsult1_aminsons_test database.');
        }

        DB::statement('SET FOREIGN_KEY_CHECKS=0');
        foreach ([
            'account_ledger_entries',
            'payment_vouchers',
            'receipts_vouchers',
            'expense_vouchers',
            'journal_vouchers',
            'vendor_ledgers',
            'customer_ledgers',
            'purchases',
            'purchase_items',
            'vendor_remainings',
            'sales',
            'sales_returns',
            'branch_transactions',
            'accounts',
            'account_heads',
            'vendors',
            'customers',
            'narrations',
            'model_has_roles',
            'users',
            'branches',
        ] as $tbl) {
            if (DB::getSchemaBuilder()->hasTable($tbl)) {
                DB::table($tbl)->truncate();
            }
        }
        DB::statement('SET FOREIGN_KEY_CHECKS=1');

        app()[\Spatie\Permission\PermissionRegistrar::class]->forgetCachedPermissions();

        $this->branchA = Branch::create(['id' => 11, 'name' => 'Branch A']);
        $this->branchB = Branch::create(['id' => 12, 'name' => 'Branch B']);

        $this->admin = User::create([
            'name'      => 'Test Super Admin',
            'email'     => 'admin@test.local',
            'password'  => bcrypt('password'),
            'branch_id' => $this->branchA->id,
        ]);

        Role::firstOrCreate(['name' => 'super admin', 'guard_name' => 'web']);
        $this->admin->assignRole('super admin');
        $this->actingAs($this->admin);

        // Preserve ID=1 for Cash head & ID=2 for Expence head so real production conventions match
        $this->cashHead = AccountHead::create(['id' => 1, 'name' => 'Cash', 'status' => 'active']);
        $this->expenseHead = AccountHead::create(['id' => 2, 'name' => 'Expence', 'status' => 'active']);

        $this->cashAccA = Account::create([
            'id'              => 1,
            'branch_id'       => $this->branchA->id,
            'head_id'         => $this->cashHead->id,
            'title'           => 'Cash in Hand',
            'account_code'    => 'B11-CASH-001',
            'type'            => 'debit',
            'opening_balance' => 500000,
            'status'          => 1,
        ]);

        $this->bankAccA = Account::create([
            'id'              => 12,
            'branch_id'       => $this->branchA->id,
            'head_id'         => $this->cashHead->id,
            'title'           => 'Bank HBL',
            'account_code'    => 'B11-BNK-001',
            'type'            => 'debit',
            'opening_balance' => 300000,
            'status'          => 1,
        ]);

        $this->partyGlAccB = Account::create([
            'id'              => 24,
            'branch_id'       => $this->branchB->id,
            'head_id'         => $this->cashHead->id,
            'title'           => 'Branch B Safe',
            'account_code'    => 'B12-SAFE-001',
            'type'            => 'debit',
            'opening_balance' => 100000,
            'status'          => 1,
        ]);

        $this->expenseAccA = Account::create([
            'id'              => 3,
            'branch_id'       => $this->branchA->id,
            'head_id'         => $this->expenseHead->id,
            'title'           => 'Tea & Refreshments',
            'account_code'    => 'B11-EXP-001',
            'type'            => 'debit',
            'opening_balance' => 0,
            'status'          => 1,
        ]);

        // Vendor A with an explicit VendorController-style opening balance row (no double counting test!)
        $this->vendorA = Vendor::create([
            'branch_id'       => $this->branchA->id,
            'name'            => 'Vendor Alpha',
            'phone'           => '03001111111',
            'opening_balance' => 100000,
        ]);
        VendorLedger::create([
            'vendor_id'        => $this->vendorA->id,
            'branch_id'        => $this->branchA->id,
            'admin_or_user_id' => $this->admin->id,
            'opening_balance'  => 100000,
            'previous_balance' => 0,
            'debit_amount'     => 0,
            'credit_amount'    => 100000,
            'closing_balance'  => 100000,
            'running_balance'  => 100000,
        ]);

        $this->vendorB = Vendor::create([
            'branch_id'       => $this->branchA->id,
            'name'            => 'Vendor Beta',
            'phone'           => '03002222222',
            'opening_balance' => 40000,
        ]);

        $this->customerA = Customer::create([
            'branch_id'       => $this->branchA->id,
            'customer_name'   => 'Customer One',
            'mobile'          => '03003333333',
            'opening_balance' => 60000,
            'customer_type'   => 'Main Customer',
        ]);
    }

    public function test_payment_voucher_multi_row_same_account_and_same_party_gl_does_not_overwrite(): void
    {
        // Multi-row payment: 2 cash rows hitting the SAME Cash account (50k + 30k)
        // AND 2 party rows hitting the SAME GL account with empty/identical descriptions (50k + 30k)
        $res = $this->post('/Payment/vochers/stote', [
            'receipt_date'      => '2026-11-20',
            'branch_id'         => $this->branchA->id,
            'narration_id'      => ['1', '1'],
            'reference_no'      => ['UBL', 'UBL'],
            'row_account_head'  => [$this->cashHead->id, $this->cashHead->id],
            'row_account_id'    => [$this->cashAccA->id, $this->cashAccA->id],
            'discount_value'    => [0, 0],
            'amount'            => [50000, 30000],
            'party_type'        => [(string) $this->cashHead->id, (string) $this->cashHead->id],
            'party_id'          => [$this->partyGlAccB->id, $this->partyGlAccB->id],
            'party_amount'      => [50000, 30000],
            'party_description' => ['', ''],
            'party_tel'         => ['', ''],
            'total_amount'      => 80000,
            'remarks'           => 'Same account & same party test',
        ]);

        $res->assertSessionHas('success');
        $pv = PaymentVoucher::firstOrFail();

        $cashCredits = (float) AccountLedgerEntry::where('account_id', $this->cashAccA->id)
            ->where('voucher_type', 'payment')
            ->where('voucher_no', $pv->pvid)
            ->sum('credit');
        $partyDebits = (float) AccountLedgerEntry::where('account_id', $this->partyGlAccB->id)
            ->where('voucher_type', 'payment')
            ->where('voucher_no', $pv->pvid)
            ->sum('debit');

        $this->assertEqualsWithDelta(80000.0, $cashCredits, 0.01);
        $this->assertEqualsWithDelta(80000.0, $partyDebits, 0.01);
        $this->assertEqualsWithDelta(420000.0, AccountLedgerEntry::getClosingBalance($this->cashAccA->id), 0.01);
        $this->assertEqualsWithDelta(180000.0, AccountLedgerEntry::getClosingBalance($this->partyGlAccB->id), 0.01);

        // Edit the PV via PUT route and verify clean replacement with zero duplicates or Reversal noise
        $editRes = $this->put("/payment-vouchers/{$pv->id}", [
            'receipt_date'      => '2026-11-21',
            'branch_id'         => $this->branchA->id,
            'narration_id'      => ['1', '1'],
            'reference_no'      => ['UBL', 'UBL'],
            'row_account_head'  => [$this->cashHead->id, $this->cashHead->id],
            'row_account_id'    => [$this->cashAccA->id, $this->cashAccA->id],
            'discount_value'    => [0, 0],
            'amount'            => [45000, 25000],
            'party_type'        => [(string) $this->cashHead->id, (string) $this->cashHead->id],
            'party_id'          => [$this->partyGlAccB->id, $this->partyGlAccB->id],
            'party_amount'      => [45000, 25000],
            'party_description' => ['Line 1', 'Line 1'],
            'party_tel'         => ['', ''],
            'total_amount'      => 70000,
            'remarks'           => 'Updated amount',
        ]);

        $editRes->assertSessionHas('success');
        $this->assertEqualsWithDelta(70000.0, (float) AccountLedgerEntry::where('account_id', $this->cashAccA->id)->where('voucher_no', $pv->pvid)->sum('credit'), 0.01);
        $this->assertEqualsWithDelta(70000.0, (float) AccountLedgerEntry::where('account_id', $this->partyGlAccB->id)->where('voucher_no', $pv->pvid)->sum('debit'), 0.01);
        $this->assertEqualsWithDelta(430000.0, AccountLedgerEntry::getClosingBalance($this->cashAccA->id), 0.01);
        $this->assertEqualsWithDelta(170000.0, AccountLedgerEntry::getClosingBalance($this->partyGlAccB->id), 0.01);
        $this->assertSame(0, AccountLedgerEntry::where('description', 'like', '%Reversal%')->count());
    }

    public function test_cross_table_id_collision_with_sale_return_expense_and_receipt_is_isolated(): void
    {
        // Force ID=11 across PaymentVoucher, ExpenseVoucher, ReceiptsVoucher, AND SalesReturn
        $pv = PaymentVoucher::create([
            'id'                => 11,
            'pvid'              => 'PVID-011',
            'branch_id'         => $this->branchA->id,
            'receipt_date'      => '2026-11-10',
            'entry_date'        => '2026-11-10',
            'type'              => json_encode(['vendor']),
            'party_id'          => json_encode([$this->vendorA->id]),
            'party_amount'      => json_encode([25000]),
            'party_description' => json_encode(['Vendor part A']),
            'row_account_head'  => json_encode([$this->cashHead->id]),
            'row_account_id'    => json_encode([$this->cashAccA->id]),
            'amount'            => json_encode([25000]),
            'total_amount'      => 25000,
            'status'            => 'active',
            'processed'         => true,
        ]);
        VoucherService::applyPaymentVoucher($pv, [], $this->admin->id);

        $ev = ExpenseVoucher::create([
            'id'               => 11,
            'evid'             => 'EVID-011',
            'branch_id'        => $this->branchA->id,
            'entry_date'       => '2026-11-10',
            'type'             => json_encode([(string) $this->cashHead->id]),
            'party_id'         => json_encode([$this->cashAccA->id]),
            'party_amount'     => json_encode([2000]),
            'row_account_head' => json_encode([$this->expenseHead->id]),
            'row_account_id'   => json_encode([$this->expenseAccA->id]),
            'amount'           => json_encode([2000]),
            'total_amount'     => 2000,
            'status'           => 'active',
            'processed'        => true,
        ]);
        VoucherService::applyExpenseVoucher($ev, [], $this->admin->id);

        $rv = ReceiptsVoucher::create([
            'id'               => 11,
            'rvid'             => 'RVID-011',
            'branch_id'        => $this->branchA->id,
            'receipt_date'     => '2026-11-10',
            'entry_date'       => '2026-11-10',
            'type'             => json_encode(['customer']),
            'party_id'         => json_encode([$this->customerA->id]),
            'party_amount'     => json_encode([10000]),
            'row_account_head' => json_encode([$this->cashHead->id]),
            'row_account_id'   => json_encode([$this->cashAccA->id]),
            'amount'           => json_encode([10000]),
            'total_amount'     => 10000,
            'status'           => 'active',
            'processed'        => true,
        ]);
        VoucherService::applyReceiptVoucher($rv, [], $this->admin->id);

        $srId = DB::table('sales_returns')->insertGetId([
            'id'         => 11,
            'branch_id'  => $this->branchA->id,
            'is_direct'  => 1,
            'reference'  => 'RET-20261110120000',
            'cash'       => 5000,
            'total_net'  => 5000,
            'created_at' => '2026-11-10 12:00:00',
            'updated_at' => '2026-11-10 12:00:00',
        ]);

        // Cash refund of SaleReturn #11 uses voucher_type='payment' and voucher_id=11 (same ID as PVID-011!)
        VoucherService::postLedgerEntry(
            $this->cashAccA->id,
            'payment',
            'RET-20261110120000',
            $srId,
            '2026-11-10',
            'Sale Return Cash Refund — RET-20261110120000',
            0,
            5000,
            $this->admin->id
        );

        // PVID-011 must STILL exist intact alongside RET-20261110120000!
        $this->assertSame(1, AccountLedgerEntry::where('voucher_no', 'PVID-011')->where('account_id', $this->cashAccA->id)->count());
        $this->assertSame(1, AccountLedgerEntry::where('voucher_no', 'RET-20261110120000')->where('account_id', $this->cashAccA->id)->count());

        // Updating SaleReturn #11 date must ONLY update RET-*, NEVER PVID-011
        $this->put("/sale-returns/{$srId}", [
            'return_date' => '2026-11-15',
            'return_note' => 'Updated return date',
        ])->assertRedirect();

        $this->assertSame('2026-11-15', AccountLedgerEntry::where('voucher_no', 'RET-20261110120000')->firstOrFail()->transaction_date->format('Y-m-d'));
        $this->assertSame('2026-11-10', AccountLedgerEntry::where('voucher_no', 'PVID-011')->firstOrFail()->transaction_date->format('Y-m-d'));

        // Voiding EVID-011 and RVID-011 (both id=11) must NEVER touch PVID-011 or RET-20261110120000!
        $this->delete("/expense-vouchers/{$ev->id}")->assertRedirect();
        $this->delete("/recepit-vochers/{$rv->id}")->assertRedirect();

        $this->assertSame(1, AccountLedgerEntry::where('voucher_no', 'PVID-011')->count());
        $this->assertSame(1, AccountLedgerEntry::where('voucher_no', 'RET-20261110120000')->count());

        // Running CleanDuplicateAccountLedgerEntries must NOT delete RET-* or multi-row entries
        $this->artisan('ledger:clean-duplicates')->assertExitCode(0);
        $this->assertSame(1, AccountLedgerEntry::where('voucher_no', 'PVID-011')->count());
        $this->assertSame(1, AccountLedgerEntry::where('voucher_no', 'RET-20261110120000')->count());

        // 500,000 OB - 25,000 (PVID-011) - 5,000 (RET) = 470,000
        $this->assertEqualsWithDelta(470000.0, AccountLedgerEntry::getClosingBalance($this->cashAccA->id), 0.01);
    }

    public function test_shared_reference_no_never_collides_on_void_or_sync(): void
    {
        $pv1Res = $this->post('/Payment/vochers/stote', [
            'receipt_date'     => '2026-11-05',
            'branch_id'        => $this->branchA->id,
            'narration_id'     => ['1'],
            'reference_no'     => ['UBL'],
            'row_account_head' => [$this->cashHead->id],
            'row_account_id'   => [$this->cashAccA->id],
            'amount'           => [10000],
            'party_type'       => ['vendor'],
            'party_id'         => [$this->vendorA->id],
            'party_amount'     => [10000],
            'total_amount'     => 10000,
        ]);
        $pv1Res->assertSessionHas('success');

        $pv2Res = $this->post('/Payment/vochers/stote', [
            'receipt_date'     => '2026-11-08',
            'branch_id'        => $this->branchA->id,
            'narration_id'     => ['1'],
            'reference_no'     => ['UBL'],
            'row_account_head' => [$this->cashHead->id],
            'row_account_id'   => [$this->cashAccA->id],
            'amount'           => [15000],
            'party_type'       => ['vendor'],
            'party_id'         => [$this->vendorA->id],
            'party_amount'     => [15000],
            'total_amount'     => 15000,
        ]);
        $pv2Res->assertSessionHas('success');

        $pvs = PaymentVoucher::orderBy('id')->get();
        $this->assertCount(2, $pvs);

        // Sync must preserve each voucher's own date instead of matching raw 'UBL'
        AccountsHeadController::syncAccountLedger($this->cashAccA);
        $this->assertSame('2026-11-05', AccountLedgerEntry::where('voucher_no', $pvs[0]->pvid)->firstOrFail()->transaction_date->format('Y-m-d'));
        $this->assertSame('2026-11-08', AccountLedgerEntry::where('voucher_no', $pvs[1]->pvid)->firstOrFail()->transaction_date->format('Y-m-d'));

        // Voiding pv1 must NOT delete pv2 even though both share reference_no 'UBL'
        $this->delete("/payment-vouchers/{$pvs[0]->id}")->assertSessionHas('success');

        $this->assertSame(0, AccountLedgerEntry::where('voucher_no', $pvs[0]->pvid)->count());
        $this->assertSame(1, AccountLedgerEntry::where('voucher_no', $pvs[1]->pvid)->count());
        $this->assertEqualsWithDelta(485000.0, AccountLedgerEntry::getClosingBalance($this->cashAccA->id), 0.01);
        // Vendor A opening (100,000) - pv2 (15,000) = 85,000 (not double-counted opening!)
        $this->assertEqualsWithDelta(85000.0, (float) VendorLedger::where('vendor_id', $this->vendorA->id)->latest('id')->value('closing_balance'), 0.01);
    }

    public function test_payment_voucher_edit_void_unvoid_and_vendor_swap_lifecycle(): void
    {
        $this->post('/Payment/vochers/stote', [
            'receipt_date'     => '2026-11-12',
            'branch_id'        => $this->branchA->id,
            'narration_id'     => ['1'],
            'reference_no'     => ['V # 1576'],
            'row_account_head' => [$this->cashHead->id],
            'row_account_id'   => [$this->cashAccA->id],
            'amount'           => [20000],
            'party_type'       => ['vendor'],
            'party_id'         => [$this->vendorA->id],
            'party_amount'     => [20000],
            'total_amount'     => 20000,
        ])->assertSessionHas('success');

        $pv = PaymentVoucher::firstOrFail();

        // Edit: switch paying account to Bank & swap party from Vendor A -> Vendor B (12k) + Customer A (8k)
        $this->put("/payment-vouchers/{$pv->id}", [
            'receipt_date'     => '2026-11-13',
            'branch_id'        => $this->branchA->id,
            'narration_id'     => ['1'],
            'reference_no'     => ['V # 1576'],
            'row_account_head' => [$this->cashHead->id],
            'row_account_id'   => [$this->bankAccA->id],
            'amount'           => [20000],
            'party_type'       => ['vendor', 'customer'],
            'party_id'         => [$this->vendorB->id, $this->customerA->id],
            'party_amount'     => [12000, 8000],
            'total_amount'     => 20000,
        ])->assertSessionHas('success');

        // Cash A must be restored to 500k, Vendor A restored to 100k
        $this->assertSame(0, AccountLedgerEntry::where('account_id', $this->cashAccA->id)->where('voucher_no', $pv->pvid)->count());
        $this->assertEqualsWithDelta(500000.0, AccountLedgerEntry::getClosingBalance($this->cashAccA->id), 0.01);
        $this->assertEqualsWithDelta(100000.0, (float) VendorLedger::where('vendor_id', $this->vendorA->id)->latest('id')->value('closing_balance'), 0.01);

        // Bank A: 300k - 20k = 280k; Vendor B: 40k - 12k = 28k; Customer A: 60k + 8k = 68k
        $this->assertEqualsWithDelta(280000.0, AccountLedgerEntry::getClosingBalance($this->bankAccA->id), 0.01);
        $this->assertEqualsWithDelta(28000.0, (float) VendorLedger::where('vendor_id', $this->vendorB->id)->latest('id')->value('closing_balance'), 0.01);
        $this->assertEqualsWithDelta(68000.0, (float) CustomerLedger::where('customer_id', $this->customerA->id)->latest('id')->value('closing_balance'), 0.01);

        // Void -> everything reversed cleanly
        $this->delete("/payment-vouchers/{$pv->id}")->assertSessionHas('success');
        $this->assertSame('voided', $pv->fresh()->status);
        $this->assertEqualsWithDelta(300000.0, AccountLedgerEntry::getClosingBalance($this->bankAccA->id), 0.01);
        $this->assertSame(0, VendorLedger::where('reference_id', $pv->pvid)->count());
        $this->assertSame(0, CustomerLedger::where('reference_id', $pv->pvid)->count());

        // Unvoid -> everything restored cleanly
        $this->post("/payment-vouchers/{$pv->id}/unvoid")->assertSessionHas('success');
        $this->assertSame('active', $pv->fresh()->status);
        $this->assertEqualsWithDelta(280000.0, AccountLedgerEntry::getClosingBalance($this->bankAccA->id), 0.01);
        $this->assertEqualsWithDelta(28000.0, (float) VendorLedger::where('vendor_id', $this->vendorB->id)->latest('id')->value('closing_balance'), 0.01);
        $this->assertEqualsWithDelta(68000.0, (float) CustomerLedger::where('customer_id', $this->customerA->id)->latest('id')->value('closing_balance'), 0.01);
    }

    public function test_receipt_and_expense_multi_row_same_account_store_edit_void_unvoid(): void
    {
        // Receipt Voucher with 2 rows crediting the SAME party GL account with identical empty descriptions
        $this->post('/recepit/vochers/stote', [
            'receipt_date'     => '2026-11-14',
            'branch_id'        => $this->branchA->id,
            'narration_id'     => ['1', '1'],
            'reference_no'     => ['R1', 'R2'],
            'row_account_head' => [$this->cashHead->id, $this->cashHead->id],
            'row_account_id'   => [$this->cashAccA->id, $this->bankAccA->id],
            'amount'           => [10000, 15000],
            'party_type'       => [(string) $this->cashHead->id, (string) $this->cashHead->id],
            'party_id'         => [$this->partyGlAccB->id, $this->partyGlAccB->id],
            'party_amount'     => [10000, 15000],
            'total_amount'     => 25000,
        ])->assertSessionHas('success');

        $rv = ReceiptsVoucher::firstOrFail();
        $this->assertEqualsWithDelta(25000.0, (float) AccountLedgerEntry::where('account_id', $this->partyGlAccB->id)->where('voucher_no', $rv->rvid)->sum('credit'), 0.01);
        $this->assertEqualsWithDelta(75000.0, AccountLedgerEntry::getClosingBalance($this->partyGlAccB->id), 0.01);

        // Void & Unvoid RV
        $this->delete("/recepit-vochers/{$rv->id}")->assertSessionHas('success');
        $this->assertEqualsWithDelta(100000.0, AccountLedgerEntry::getClosingBalance($this->partyGlAccB->id), 0.01);
        $this->post("/recepit-vochers/{$rv->id}/unvoid")->assertSessionHas('success');
        $this->assertEqualsWithDelta(75000.0, AccountLedgerEntry::getClosingBalance($this->partyGlAccB->id), 0.01);

        // Expense Voucher with 2 rows hitting the SAME Expense account & 2 source rows hitting SAME Cash account
        $this->post('/expense/vochers/stote', [
            'entry_date'        => '2026-11-14',
            'branch_id'         => $this->branchA->id,
            'narration_id'      => ['1', '1'],
            'row_account_head'  => [$this->expenseHead->id, $this->expenseHead->id],
            'row_account_id'    => [$this->expenseAccA->id, $this->expenseAccA->id],
            'row_description'   => ['Lunch', 'Lunch'],
            'amount'            => [1200, 800],
            'party_type'        => [(string) $this->cashHead->id, (string) $this->cashHead->id],
            'party_id'          => [$this->cashAccA->id, $this->cashAccA->id],
            'party_description' => ['Cashbox', 'Cashbox'],
            'party_amount'      => [1200, 800],
            'total_amount'      => 2000,
        ])->assertSessionHas('success');

        $ev = ExpenseVoucher::firstOrFail();
        $this->assertEqualsWithDelta(2000.0, (float) AccountLedgerEntry::where('account_id', $this->expenseAccA->id)->where('voucher_no', $ev->evid)->sum('debit'), 0.01);
        $this->assertEqualsWithDelta(2000.0, (float) AccountLedgerEntry::where('account_id', $this->cashAccA->id)->where('voucher_no', $ev->evid)->sum('credit'), 0.01);
    }

    public function test_sale_destroy_with_receipt_id_collision_does_not_delete_payment_voucher_ale(): void
    {
        $pv = PaymentVoucher::create([
            'id'               => 5,
            'pvid'             => 'PVID-005',
            'branch_id'        => $this->branchA->id,
            'receipt_date'     => '2026-11-15',
            'entry_date'       => '2026-11-15',
            'type'             => json_encode(['vendor']),
            'party_id'         => json_encode([$this->vendorA->id]),
            'party_amount'     => json_encode([5000]),
            'row_account_head' => json_encode([$this->cashHead->id]),
            'row_account_id'   => json_encode([$this->cashAccA->id]),
            'amount'           => json_encode([5000]),
            'total_amount'     => 5000,
            'status'           => 'active',
            'processed'        => true,
        ]);
        VoucherService::applyPaymentVoucher($pv, [], $this->admin->id);

        $sale = Sale::create([
            'branch_id'   => $this->branchA->id,
            'invoice_no'  => 'INVSLE-0005',
            'customer_id' => $this->customerA->id,
            'party_type'  => 'cash',
            'total_net'   => 12000,
            'status'      => 'posted',
        ]);

        $rv = ReceiptsVoucher::create([
            'id'             => 5, // Same ID=5 as PVID-005
            'rvid'           => 'rvid001-00005',
            'branch_id'      => $this->branchA->id,
            'sale_id'        => $sale->id,
            'reference_no'   => $sale->invoice_no,
            'type'           => 'SALE_RECEIPT',
            'party_id'       => $this->customerA->id,
            'row_account_id' => json_encode([$this->cashAccA->id]),
            'amount'         => json_encode([12000]),
            'total_amount'   => 12000,
            'status'         => 'active',
            'processed'      => true,
        ]);
        VoucherService::postLedgerEntry(
            $this->cashAccA->id,
            'receipt',
            $sale->invoice_no,
            $rv->id,
            '2026-11-15',
            'Sale Receipt',
            12000,
            0,
            $this->admin->id
        );

        $this->delete("/sales/{$sale->id}")->assertRedirect();

        // Sale receipt ALE deleted, PVID-005 ALE preserved intact!
        $this->assertSame(0, AccountLedgerEntry::where('voucher_no', $sale->invoice_no)->count());
        $this->assertSame(1, AccountLedgerEntry::where('voucher_no', 'PVID-005')->count());
        $this->assertEqualsWithDelta(495000.0, AccountLedgerEntry::getClosingBalance($this->cashAccA->id), 0.01);
    }

    public function test_purchase_pay_and_destroy_syncs_payment_voucher_and_ale_cleanly(): void
    {
        $purchase = Purchase::create([
            'branch_id'     => $this->branchA->id,
            'vendor_id'     => $this->vendorA->id,
            'invoice_no'    => 'P-INV-0099',
            'purchase_date' => '2026-11-16',
            'subtotal'      => 30000,
            'net_amount'    => 30000,
            'paid_amount'   => 0,
            'due_amount'    => 30000,
        ]);

        VendorLedger::create([
            'vendor_id'        => $this->vendorA->id,
            'branch_id'        => $this->branchA->id,
            'admin_or_user_id' => $this->admin->id,
            'transaction_type' => 'purchase',
            'reference_id'     => $purchase->id,
            'transaction_date' => '2026-11-16',
            'description'      => 'Purchase Invoice #P-INV-0099',
            'opening_balance'  => 100000,
            'previous_balance' => 100000,
            'credit_amount'    => 30000,
            'closing_balance'  => 130000,
        ]);

        $this->post("/purchase/{$purchase->id}/pay", [
            'account_id' => $this->cashAccA->id,
            'amount'     => 10000,
            'date'       => '2026-11-17',
            'note'       => 'Partial purchase payment',
        ])->assertRedirect();

        $pv = PaymentVoucher::where('reference_no', 'like', '%P-INV-0099%')->firstOrFail();
        $this->assertSame('active', $pv->status);
        $this->assertEquals(1, (int) $pv->processed);
        $ale = AccountLedgerEntry::where('voucher_no', $pv->pvid)->firstOrFail();
        $this->assertSame($pv->id, (int) $ale->voucher_id);
        $this->assertEqualsWithDelta(490000.0, AccountLedgerEntry::getClosingBalance($this->cashAccA->id), 0.01);

        // Destroying Purchase must also clean its PaymentVoucher, ALEs, and VendorLedger
        $this->delete("/purchase/{$purchase->id}")->assertRedirect();

        $this->assertNull(PaymentVoucher::find($pv->id));
        $this->assertSame(0, AccountLedgerEntry::where('voucher_no', $pv->pvid)->count());
        $this->assertEqualsWithDelta(500000.0, AccountLedgerEntry::getClosingBalance($this->cashAccA->id), 0.01);
        $this->assertEqualsWithDelta(100000.0, (float) VendorLedger::where('vendor_id', $this->vendorA->id)->latest('id')->value('closing_balance'), 0.01);
    }

    public function test_journal_voucher_store_update_void_supports_accounts_and_cleans_up(): void
    {
        $this->post('/journal-vouchers/store', [
            'voucher_date'      => '2026-11-18',
            'branch_id'         => $this->branchA->id,
            'debit_party_type'  => 'vendor',
            'debit_party_id'    => $this->vendorA->id,
            'credit_party_type' => 'account',
            'credit_party_id'   => $this->cashAccA->id,
            'amount'            => 15000,
            'remarks'           => 'JV Settlement',
        ])->assertRedirect();

        $jv = JournalVoucher::firstOrFail();
        $this->assertEqualsWithDelta(485000.0, AccountLedgerEntry::getClosingBalance($this->cashAccA->id), 0.01);
        $this->assertEqualsWithDelta(85000.0, (float) VendorLedger::where('vendor_id', $this->vendorA->id)->latest('id')->value('closing_balance'), 0.01);

        // Update amount & switch debit to Customer
        $this->put("/journal-vouchers/{$jv->id}", [
            'voucher_date'      => '2026-11-19',
            'branch_id'         => $this->branchA->id,
            'debit_party_type'  => 'customer',
            'debit_party_id'    => $this->customerA->id,
            'credit_party_type' => 'account',
            'credit_party_id'   => $this->bankAccA->id,
            'amount'            => 20000,
            'remarks'           => 'JV Revised',
        ])->assertRedirect();

        $this->assertEqualsWithDelta(500000.0, AccountLedgerEntry::getClosingBalance($this->cashAccA->id), 0.01);
        $this->assertEqualsWithDelta(100000.0, (float) VendorLedger::where('vendor_id', $this->vendorA->id)->latest('id')->value('closing_balance'), 0.01);
        $this->assertEqualsWithDelta(280000.0, AccountLedgerEntry::getClosingBalance($this->bankAccA->id), 0.01);
        $this->assertEqualsWithDelta(80000.0, (float) CustomerLedger::where('customer_id', $this->customerA->id)->latest('id')->value('closing_balance'), 0.01);

        // Destroy JV -> clean reversal without stale Reversal rows
        $this->delete("/journal-vouchers/{$jv->id}")->assertRedirect();
        $this->assertEqualsWithDelta(300000.0, AccountLedgerEntry::getClosingBalance($this->bankAccA->id), 0.01);
        $this->assertSame(0, AccountLedgerEntry::where('description', 'like', '%Reversal%')->count());
        $this->assertSame(0, VendorLedger::where('transaction_type', 'reversal')->count());
        $this->assertSame(0, CustomerLedger::where('transaction_type', 'reversal')->count());
    }

    public function test_validation_and_sync_account_ledger_idempotency(): void
    {
        // Invalid store request should fail validation cleanly without creating PV
        $this->post('/Payment/vochers/stote', [
            'receipt_date' => '',
            'total_amount' => 0,
        ])->assertSessionHasErrors(['receipt_date', 'amount', 'total_amount']);
        $this->assertSame(0, PaymentVoucher::count());

        // Dangling voided PV entry + direct sale return should be healed idempotently by syncAccountLedger
        $voidPv = PaymentVoucher::create([
            'pvid'         => 'PVID-900',
            'branch_id'    => $this->branchA->id,
            'status'       => 'voided',
            'total_amount' => 9999,
        ]);
        AccountLedgerEntry::create([
            'account_id'       => $this->cashAccA->id,
            'branch_id'        => $this->branchA->id,
            'voucher_type'     => 'payment',
            'voucher_no'       => 'PVID-900',
            'voucher_id'       => $voidPv->id,
            'entry_no'         => 'CP-1',
            'transaction_date' => '2026-11-20',
            'description'      => 'Dangling void entry',
            'debit'            => 0,
            'credit'           => 9999,
            'running_balance'  => 0,
        ]);

        DB::table('sales_returns')->insert([
            'id'         => 50,
            'sale_id'    => null,
            'branch_id'  => $this->branchA->id,
            'is_direct'  => 1,
            'cash'       => 4500,
            'total_net'  => 4500,
            'created_at' => '2026-11-20 10:00:00',
            'updated_at' => '2026-11-20 10:00:00',
        ]);

        AccountsHeadController::syncAccountLedger($this->cashAccA);
        $this->assertSame(0, AccountLedgerEntry::where('voucher_no', 'PVID-900')->count());
        $this->assertSame(1, AccountLedgerEntry::where('voucher_no', 'DSR-50')->count());
        $this->assertEqualsWithDelta(495500.0, AccountLedgerEntry::getClosingBalance($this->cashAccA->id), 0.01);

        // Second run must be completely idempotent
        AccountsHeadController::syncAccountLedger($this->cashAccA);
        $this->assertSame(1, AccountLedgerEntry::where('voucher_no', 'DSR-50')->count());
        $this->assertEqualsWithDelta(495500.0, AccountLedgerEntry::getClosingBalance($this->cashAccA->id), 0.01);
    }

    public function test_voucher_views_and_ajax_endpoints_render_cleanly(): void
    {
        $pv = PaymentVoucher::create([
            'pvid'             => 'PVID-701',
            'branch_id'        => $this->branchA->id,
            'receipt_date'     => '2026-11-21',
            'entry_date'       => '2026-11-21',
            'type'             => json_encode(['vendor']),
            'party_id'         => json_encode([$this->vendorA->id]),
            'party_amount'     => json_encode([5000]),
            'row_account_head' => json_encode([$this->cashHead->id]),
            'row_account_id'   => json_encode([$this->cashAccA->id]),
            'amount'           => json_encode([5000]),
            'total_amount'     => 5000,
            'status'           => 'active',
            'processed'        => true,
        ]);

        $rv = ReceiptsVoucher::create([
            'rvid'             => 'RVID-701',
            'branch_id'        => $this->branchA->id,
            'receipt_date'     => '2026-11-21',
            'entry_date'       => '2026-11-21',
            'type'             => json_encode(['customer']),
            'party_id'         => json_encode([$this->customerA->id]),
            'party_amount'     => json_encode([4000]),
            'row_account_head' => json_encode([$this->cashHead->id]),
            'row_account_id'   => json_encode([$this->cashAccA->id]),
            'amount'           => json_encode([4000]),
            'total_amount'     => 4000,
            'status'           => 'active',
            'processed'        => true,
        ]);

        $ev = ExpenseVoucher::create([
            'evid'             => 'EVID-701',
            'branch_id'        => $this->branchA->id,
            'entry_date'       => '2026-11-21',
            'type'             => json_encode([(string) $this->cashHead->id]),
            'party_id'         => json_encode([$this->cashAccA->id]),
            'party_amount'     => json_encode([1000]),
            'row_account_head' => json_encode([$this->expenseHead->id]),
            'row_account_id'   => json_encode([$this->expenseAccA->id]),
            'amount'           => json_encode([1000]),
            'total_amount'     => 1000,
            'status'           => 'active',
            'processed'        => true,
        ]);

        $jv = JournalVoucher::create([
            'jvid'              => 'JVID-00701',
            'voucher_date'      => '2026-11-21',
            'entry_date'        => '2026-11-21',
            'branch_id'         => $this->branchA->id,
            'debit_party_type'  => 'vendor',
            'debit_party_id'    => $this->vendorA->id,
            'credit_party_type' => 'customer',
            'credit_party_id'   => $this->customerA->id,
            'amount'            => 3000,
            'status'            => 'posted',
        ]);

        $this->get('/Payment-vochers')->assertOk();
        $this->get('/all-Payment-vochers')->assertOk();
        $this->get("/payment-vouchers/{$pv->id}/edit")->assertOk()->assertSee('branch_id: branchId');

        $this->get('/recepit-vochers')->assertOk();
        $this->get('/all-recepit-vochers')->assertOk();
        $this->get("/recepit-vochers/{$rv->id}/edit")->assertOk()->assertSee('branch_id: branchId');

        $this->get('/expense-vochers')->assertOk();
        $this->get('/all-expense-vochers')->assertOk();
        $this->get("/expense-vouchers/{$ev->id}/edit")->assertOk()->assertSee('branch_id: branchId');

        $this->get('/journal-vouchers')->assertOk();
        $this->get('/journal-vouchers/create')->assertOk();
        $this->get("/journal-vouchers/{$jv->id}/edit")->assertOk();

        $this->getJson("/get-accounts-by-head/{$this->cashHead->id}?branch_id={$this->branchA->id}")
            ->assertOk()
            ->assertJsonFragment(['id' => $this->cashAccA->id]);

        $this->getJson("/get-receipt-party-list?type=vendor&branch_id={$this->branchA->id}")
            ->assertOk()
            ->assertJsonFragment(['id' => $this->vendorA->id]);
    }
}
