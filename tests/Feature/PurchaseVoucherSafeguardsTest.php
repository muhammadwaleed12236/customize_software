<?php

namespace Tests\Feature;

use App\Models\Account;
use App\Models\AccountHead;
use App\Models\AccountLedgerEntry;
use App\Models\Branch;
use App\Models\PaymentVoucher;
use App\Models\Product;
use App\Models\Purchase;
use App\Models\PurchaseItem;
use App\Models\User;
use App\Models\Vendor;
use App\Models\VendorLedger;
use Illuminate\Support\Facades\DB;
use Spatie\Permission\Models\Permission;
use Spatie\Permission\Models\Role;
use Tests\TestCase;

class PurchaseVoucherSafeguardsTest extends TestCase
{
    protected User $admin;
    protected Branch $branch;
    protected AccountHead $cashHead;
    protected Account $cashAcc;
    protected Vendor $vendor;
    protected Product $product;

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
            'purchase_return_items',
            'purchase_returns',
            'vendor_ledgers',
            'vendor_remaining',
            'purchases',
            'purchase_items',
            'stocks',
            'stock_movements',
            'products',
            'accounts',
            'account_heads',
            'vendors',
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

        $this->branch = Branch::create(['id' => 11, 'name' => 'Branch 11']);

        $this->admin = User::create([
            'name'      => 'Test Admin',
            'email'     => 'admin@safeguards.local',
            'password'  => bcrypt('password'),
            'branch_id' => $this->branch->id,
        ]);

        Role::firstOrCreate(['name' => 'super admin', 'guard_name' => 'web']);
        $this->admin->assignRole('super admin');
        $this->actingAs($this->admin);

        $this->cashHead = AccountHead::create([
            'id'        => 1,
            'name'      => 'Cash in Hand',
            'branch_id' => $this->branch->id,
        ]);

        $this->cashAcc = Account::create([
            'head_id'         => $this->cashHead->id,
            'branch_id'       => $this->branch->id,
            'title'           => 'Cash in Hand',
            'account_code'    => 'B11-CASH-001',
            'type'            => 'Debit',
            'opening_balance' => 100000,
            'status'          => 1,
        ]);

        AccountLedgerEntry::create([
            'account_id'       => $this->cashAcc->id,
            'branch_id'        => $this->branch->id,
            'voucher_type'     => 'opening_balance',
            'entry_no'         => 'OB-1',
            'transaction_date' => '2026-10-01',
            'description'      => 'Opening Balance',
            'debit'            => 0,
            'credit'           => 0,
            'running_balance'  => 100000,
        ]);

        $this->vendor = Vendor::create([
            'name'            => 'Used Fan',
            'branch_id'       => $this->branch->id,
            'opening_balance' => 0,
        ]);

        $this->product = Product::create([
            'item_code'      => 'ITEM-TEST-1',
            'item_name'      => 'USED Fan Copper',
            'price'          => 2500,
            'wholesale_price'=> 2500,
            'piece_per_pack' => 1,
        ]);
    }

    public function test_purchase_store_and_update_reject_pay_now_amount_without_account_and_preserve_existing_voucher(): void
    {
        // 1. Store with pay_now + amount > 0 but missing payment_account_id must fail validation and not create purchase
        $badStore = $this->post('/Purchase/stote', [
            'branch_id'          => $this->branch->id,
            'vendor_id'          => $this->vendor->id,
            'purchase_type'      => 'local',
            'purchase_date'      => '2026-11-19',
            'manual_invoice'     => 'B # 0012',
            'product_id'         => [$this->product->id],
            'qty'                => [1],
            'price'              => [2500],
            'unit'               => ['PIECES'],
            'payment_type'       => 'pay_now',
            'payment_account_id' => [''],
            'payment_amount'     => [2500],
        ]);
        $badStore->assertSessionHasErrors('payment_account_id');
        $this->assertSame(0, Purchase::count());

        // 2. Valid store creates Purchase + PaymentVoucher + ALE
        $okStore = $this->post('/Purchase/stote', [
            'branch_id'          => $this->branch->id,
            'vendor_id'          => $this->vendor->id,
            'purchase_type'      => 'local',
            'purchase_date'      => '2026-11-19',
            'manual_invoice'     => 'B # 0012',
            'product_id'         => [$this->product->id],
            'qty'                => [1],
            'price'              => [2500],
            'unit'               => ['PIECES'],
            'payment_type'       => 'pay_now',
            'payment_account_id' => [$this->cashAcc->id],
            'payment_amount'     => [2500],
        ]);
        $okStore->assertRedirect()->assertSessionHas('success');

        $purchase = Purchase::firstOrFail();
        $pv = PaymentVoucher::firstOrFail();
        $this->assertEqualsWithDelta(2500.0, (float)$purchase->paid_amount, 0.01);
        $this->assertSame(1, AccountLedgerEntry::where('voucher_no', $pv->pvid)->count());

        // 3. Update with pay_now + amount > 0 but missing account must fail and MUST NOT delete existing PaymentVoucher or ALE
        $badUpdate = $this->put("/purchase/{$purchase->id}", [
            'branch_id'          => $this->branch->id,
            'vendor_id'          => $this->vendor->id,
            'purchase_date'      => '2026-11-19',
            'manual_invoice'     => 'B # 0012',
            'product_id'         => [$this->product->id],
            'qty'                => [1],
            'price'              => [2500],
            'unit'               => ['PIECES'],
            'line_warehouse_id'  => [0],
            'payment_type'       => 'pay_now',
            'payment_account_id' => [''],
            'payment_amount'     => [2500],
        ]);
        $badUpdate->assertSessionHasErrors('payment_account_id');
        $this->assertNotNull(PaymentVoucher::find($pv->id));
        $this->assertSame(1, AccountLedgerEntry::where('voucher_no', $pv->pvid)->count());
    }

    public function test_purchase_users_can_set_and_update_cost_price(): void
    {
        $role = Role::firstOrCreate(['name' => 'purchase cost editor test', 'guard_name' => 'web']);
        $role->syncPermissions([
            Permission::firstOrCreate(['name' => 'purchase.create', 'guard_name' => 'web']),
            Permission::firstOrCreate(['name' => 'purchase.edit', 'guard_name' => 'web']),
        ]);

        $operator = User::create([
            'name'      => 'Purchase Operator',
            'email'     => 'purchase-operator@safeguards.local',
            'password'  => bcrypt('password'),
            'branch_id' => $this->branch->id,
        ]);
        $operator->assignRole($role);
        $this->actingAs($operator);

        $this->post('/Purchase/stote', [
            'branch_id'      => $this->branch->id,
            'vendor_id'      => $this->vendor->id,
            'purchase_type'  => 'local',
            'purchase_date'  => '2026-11-19',
            'manual_invoice' => 'COST-EDIT-001',
            'product_id'     => [$this->product->id],
            'qty'            => [1],
            'price'          => [1800],
            'unit'           => ['PIECES'],
            'payment_type'   => 'pay_later',
        ])->assertRedirect()->assertSessionHas('success');

        $purchase = Purchase::firstOrFail();
        $item = PurchaseItem::where('purchase_id', $purchase->id)->firstOrFail();
        $this->assertEqualsWithDelta(1800.0, (float)$item->price, 0.01);

        $this->put("/purchase/{$purchase->id}", [
            'branch_id'         => $this->branch->id,
            'vendor_id'         => $this->vendor->id,
            'purchase_date'     => '2026-11-19',
            'manual_invoice'    => 'COST-EDIT-001',
            'product_id'        => [$this->product->id],
            'qty'               => [1],
            'price'             => [1600],
            'unit'              => ['PIECES'],
            'line_warehouse_id' => [0],
            'payment_type'      => 'pay_later',
        ])->assertRedirect()->assertSessionHas('success');

        $item = PurchaseItem::where('purchase_id', $purchase->id)->firstOrFail();
        $this->assertEqualsWithDelta(1600.0, (float)$item->price, 0.01);
    }

    public function test_void_and_unvoid_purchase_payment_voucher_syncs_purchase_paid_and_due_amounts(): void
    {
        $this->post('/Purchase/stote', [
            'branch_id'          => $this->branch->id,
            'vendor_id'          => $this->vendor->id,
            'purchase_type'      => 'local',
            'purchase_date'      => '2026-11-19',
            'manual_invoice'     => 'B # 0099',
            'product_id'         => [$this->product->id],
            'qty'                => [1],
            'price'              => [2500],
            'unit'               => ['PIECES'],
            'payment_type'       => 'pay_now',
            'payment_account_id' => [$this->cashAcc->id],
            'payment_amount'     => [2500],
        ])->assertRedirect()->assertSessionHas('success');

        $purchase = Purchase::firstOrFail();
        $pv = PaymentVoucher::firstOrFail();
        $this->assertEqualsWithDelta(2500.0, (float)$purchase->paid_amount, 0.01);
        $this->assertEqualsWithDelta(0.0, (float)$purchase->due_amount, 0.01);
        $this->assertEqualsWithDelta(97500.0, AccountLedgerEntry::getClosingBalance($this->cashAcc->id), 0.01);

        // Voiding PaymentVoucher must also reset Purchase paid_amount=0 and due_amount=2500
        $this->delete("/payment-vouchers/{$pv->id}")->assertRedirect()->assertSessionHas('success');
        $purchase->refresh();
        $pv->refresh();
        $this->assertSame('voided', $pv->status);
        $this->assertEqualsWithDelta(0.0, (float)$purchase->paid_amount, 0.01);
        $this->assertEqualsWithDelta(2500.0, (float)$purchase->due_amount, 0.01);
        $this->assertEqualsWithDelta(100000.0, AccountLedgerEntry::getClosingBalance($this->cashAcc->id), 0.01);
        $this->assertSame(0, VendorLedger::where('reference_id', (string)$purchase->id)->where('transaction_type', 'payment')->count());

        // Unvoiding PaymentVoucher must restore Purchase paid_amount=2500 and due_amount=0
        $this->post("/payment-vouchers/{$pv->id}/unvoid")->assertRedirect()->assertSessionHas('success');
        $purchase->refresh();
        $pv->refresh();
        $this->assertSame('active', $pv->status);
        $this->assertEqualsWithDelta(2500.0, (float)$purchase->paid_amount, 0.01);
        $this->assertEqualsWithDelta(0.0, (float)$purchase->due_amount, 0.01);
        $this->assertEqualsWithDelta(97500.0, AccountLedgerEntry::getClosingBalance($this->cashAcc->id), 0.01);
    }

    public function test_duplicate_manual_invoice_bill_warns_unless_confirmed(): void
    {
        $payload = [
            'branch_id'          => $this->branch->id,
            'vendor_id'          => $this->vendor->id,
            'purchase_type'      => 'local',
            'purchase_date'      => '2026-10-20',
            'manual_invoice'     => 'B # 0012',
            'product_id'         => [$this->product->id],
            'qty'                => [1],
            'price'              => [2500],
            'unit'               => ['PIECES'],
            'payment_type'       => 'pay_later',
        ];

        $res1 = $this->post('/Purchase/stote', $payload);
        $res1->assertRedirect()->assertSessionHas('success');
        $this->assertStringContainsString('Backdated: 2026-10-20', session('success'));
        $this->assertSame(1, Purchase::count());

        // Second identical manual_invoice + net_amount without confirm_duplicate is blocked with warning
        $res2 = $this->post('/Purchase/stote', $payload);
        $res2->assertSessionHasErrors('manual_invoice');
        $res2->assertSessionHas('duplicate_warning');
        $this->assertSame(1, Purchase::count());

        // With confirm_duplicate = 1 it is allowed
        $payload['confirm_duplicate'] = '1';
        $res3 = $this->post('/Purchase/stote', $payload);
        $res3->assertRedirect()->assertSessionHas('success');
        $this->assertSame(2, Purchase::count());
    }

    public function test_account_ledger_supports_created_desc_sort_and_created_at_date_filter(): void
    {
        $this->post('/Purchase/stote', [
            'branch_id'          => $this->branch->id,
            'vendor_id'          => $this->vendor->id,
            'purchase_type'      => 'local',
            'purchase_date'      => '2026-10-20',
            'manual_invoice'     => 'B # 0012',
            'product_id'         => [$this->product->id],
            'qty'                => [1],
            'price'              => [2500],
            'unit'               => ['PIECES'],
            'payment_type'       => 'pay_now',
            'payment_account_id' => [$this->cashAcc->id],
            'payment_amount'     => [2500],
        ])->assertRedirect()->assertSessionHas('success');

        $today = now()->toDateString();
        $res = $this->get("/account-ledger/{$this->cashAcc->id}?date_type=created_at&date_from={$today}&date_to={$today}&sort=created_desc");
        $res->assertOk();
        $res->assertSee('2,500.00');
        $res->assertSee('Entered:');
    }

    public function test_reconciliation_migration_fixes_voided_and_missing_purchase_vouchers_idempotently(): void
    {
        // Case A: Purchase with paid_amount=2500 but voided PaymentVoucher
        $pVoided = Purchase::create([
            'branch_id'     => $this->branch->id,
            'vendor_id'     => $this->vendor->id,
            'invoice_no'    => 'P-INV-8001',
            'purchase_date' => '2026-10-24',
            'subtotal'      => 2500,
            'net_amount'    => 2500,
            'paid_amount'   => 2500,
            'due_amount'    => 0,
        ]);
        PaymentVoucher::create([
            'pvid'         => 'PVID-8001',
            'branch_id'    => $this->branch->id,
            'receipt_date' => '2026-10-24',
            'entry_date'   => '2026-11-08',
            'type'         => 'vendor',
            'party_id'     => (string)$this->vendor->id,
            'remarks'      => 'Payment for Purchase Invoice: P-INV-8001',
            'reference_no' => json_encode(['P-INV-8001']),
            'total_amount' => 2500,
            'status'       => 'voided',
            'processed'    => 0,
        ]);

        // Case B: Purchase with paid_amount=2500 but missing PaymentVoucher & ALE
        $pMissing = Purchase::create([
            'branch_id'     => $this->branch->id,
            'vendor_id'     => $this->vendor->id,
            'invoice_no'    => 'P-INV-8002',
            'purchase_date' => '2026-10-20',
            'subtotal'      => 2500,
            'net_amount'    => 2500,
            'paid_amount'   => 2500,
            'due_amount'    => 0,
        ]);

        $migration = require base_path('database/migrations/2026_12_02_200000_sync_voided_and_missing_purchase_payment_vouchers.php');
        $migration->up();
        // Run twice to verify idempotency
        $migration->up();

        $pVoided->refresh();
        $this->assertEqualsWithDelta(0.0, (float)$pVoided->paid_amount, 0.01);
        $this->assertEqualsWithDelta(2500.0, (float)$pVoided->due_amount, 0.01);

        $restoredPv = PaymentVoucher::where('remarks', 'Payment for Purchase Invoice: P-INV-8002')->first();
        $this->assertNotNull($restoredPv);
        $this->assertSame('active', $restoredPv->status);
        $this->assertSame(1, AccountLedgerEntry::where('voucher_no', $restoredPv->pvid)->count());
        $this->assertEqualsWithDelta(97500.0, AccountLedgerEntry::getClosingBalance($this->cashAcc->id), 0.01);
    }

    public function test_purchase_return_page_has_row_remove_action_and_supports_single_item_return(): void
    {
        $whId = DB::table('warehouses')->insertGetId([
            'warehouse_name' => 'Main WH',
            'created_at'     => now(),
            'updated_at'     => now(),
        ]);
        if (DB::getSchemaBuilder()->hasTable('branch_warehouse')) {
            DB::table('branch_warehouse')->insert([
                'branch_id'    => $this->branch->id,
                'warehouse_id' => $whId,
            ]);
        }

        $product2 = Product::create([
            'item_code'       => 'ITEM-TEST-2',
            'item_name'       => 'USED Fan Silver',
            'price'           => 3000,
            'wholesale_price' => 3000,
            'piece_per_pack'  => 1,
        ]);

        // Create purchase with 2 items
        $this->post('/Purchase/stote', [
            'branch_id'         => $this->branch->id,
            'warehouse_id'      => $whId,
            'vendor_id'         => $this->vendor->id,
            'purchase_type'     => 'local',
            'purchase_date'     => '2026-12-07',
            'manual_invoice'    => 'B # 555',
            'product_id'        => [$this->product->id, $product2->id],
            'qty'               => [2, 1],
            'price'             => [2500, 3000],
            'unit'              => ['PIECES', 'PIECES'],
            'line_warehouse_id' => [$whId, $whId],
            'payment_type'      => 'pay_later',
        ])->assertRedirect()->assertSessionHas('success');

        $purchase = Purchase::firstOrFail();

        // Render return form and check Action column + remove button
        $res = $this->get("/purchase/return/{$purchase->id}");
        $res->assertOk();
        $res->assertSee('Action');
        $res->assertSee('btn-remove-return-row');
        $res->assertSee('USED Fan Copper');
        $res->assertSee('USED Fan Silver');

        // Submit return for only Product 1 (simulating removing Product 2 row via close button)
        $retRes = $this->post('/purchase/return/store', [
            'vendor_id'    => $this->vendor->id,
            'purchase_id'  => $purchase->id,
            'warehouse_id' => $whId,
            'return_date'  => '2026-12-07',
            'product_id'   => [$this->product->id],
            'qty'          => [1],
            'price'        => [2500],
            'unit'         => ['PIECES'],
            'item_disc'    => [0],
            'discount'     => 0,
        ]);
        $retRes->assertRedirect();

        $this->assertSame(1, DB::table('purchase_return_items')->count());
        $this->assertSame(1, (int)DB::table('purchase_return_items')->where('product_id', $this->product->id)->value('qty'));
        $this->assertSame(0, DB::table('purchase_return_items')->where('product_id', $product2->id)->count());
    }
}
