<?php

namespace Tests\Feature;

use App\Models\Account;
use App\Models\AccountHead;
use App\Models\AccountLedgerEntry;
use App\Models\Branch;
use App\Models\Product;
use App\Models\PurchaseReturn;
use App\Models\Stock;
use App\Models\User;
use App\Models\Vendor;
use App\Models\VendorLedger;
use App\Models\WarehouseStock;
use Illuminate\Support\Facades\DB;
use Spatie\Permission\Models\Role;
use Tests\TestCase;

class DirectPurchaseReturnTest extends TestCase
{
    protected User $admin;
    protected User $staff;
    protected Branch $branch;
    protected int $warehouseId;
    protected Vendor $vendor;
    protected Account $cashAcc;
    protected Product $product;
    protected Product $cartonProduct;

    protected function setUp(): void
    {
        parent::setUp();

        if (DB::connection()->getDatabaseName() !== 'binsult1_aminsons_test') {
            $this->fail('Refusing to run destructive test suite outside isolated binsult1_aminsons_test database.');
        }

        DB::statement('SET FOREIGN_KEY_CHECKS=0');
        foreach ([
            'account_ledger_entries',
            'purchase_return_items',
            'purchase_returns',
            'vendor_ledgers',
            'stock_movements',
            'warehouse_stocks',
            'stocks',
            'branch_warehouse',
            'warehouses',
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
        $this->warehouseId = DB::table('warehouses')->insertGetId([
            'warehouse_name' => 'Godown A',
            'created_at'     => now(),
            'updated_at'     => now(),
        ]);
        if (DB::getSchemaBuilder()->hasTable('branch_warehouse')) {
            DB::table('branch_warehouse')->insert([
                'branch_id'    => $this->branch->id,
                'warehouse_id' => $this->warehouseId,
            ]);
        }

        Role::firstOrCreate(['name' => 'super admin', 'guard_name' => 'web']);
        Role::firstOrCreate(['name' => 'branch manager', 'guard_name' => 'web']);

        $this->admin = User::create([
            'name'      => 'Admin User',
            'email'     => 'admin@dpret.local',
            'password'  => bcrypt('password'),
            'branch_id' => $this->branch->id,
        ]);
        $this->admin->assignRole('super admin');

        $this->staff = User::create([
            'name'      => 'Branch Manager',
            'email'     => 'staff@dpret.local',
            'password'  => bcrypt('password'),
            'branch_id' => $this->branch->id,
        ]);
        $this->staff->assignRole('branch manager');

        $head = AccountHead::create(['id' => 1, 'name' => 'Cash in Hand', 'branch_id' => $this->branch->id]);
        $this->cashAcc = Account::create([
            'head_id'         => $head->id,
            'branch_id'       => $this->branch->id,
            'title'           => 'Cash in Hand',
            'account_code'    => 'B11-CASH-001',
            'type'            => 'Debit',
            'opening_balance' => 50000,
            'status'          => 1,
        ]);
        AccountLedgerEntry::create([
            'account_id'       => $this->cashAcc->id,
            'branch_id'        => $this->branch->id,
            'voucher_type'     => 'opening_balance',
            'entry_no'         => 'OB-1',
            'transaction_date' => '2026-12-01',
            'description'      => 'Opening Balance',
            'debit'            => 0,
            'credit'           => 0,
            'running_balance'  => 50000,
        ]);

        $this->vendor = Vendor::create([
            'name'            => 'Used Fan Vendor',
            'branch_id'       => $this->branch->id,
            'opening_balance' => 10000,
        ]);

        $this->product = Product::create([
            'item_code'       => 'ITEM-PR-1',
            'item_name'       => 'Standard Copper Fan',
            'wholesale_price' => 2500,
            'price'           => 3200,
            'piece_per_pack'  => 1,
        ]);

        $this->cartonProduct = Product::create([
            'item_code'       => 'ITEM-PR-2',
            'item_name'       => 'Carton Exhaust Fan',
            'wholesale_price' => 10000,
            'price'           => 12000,
            'pack_type'       => 'Customize',
            'piece_per_pack'  => 10,
        ]);

        // Seed Shop Stock (warehouse_id = null) + Warehouse Stock (warehouse_id = $this->warehouseId)
        Stock::create(['product_id' => $this->product->id, 'branch_id' => $this->branch->id, 'qty' => 10]);
        WarehouseStock::create(['product_id' => $this->product->id, 'branch_id' => $this->branch->id, 'warehouse_id' => null, 'quantity' => 4]);
        WarehouseStock::create(['product_id' => $this->product->id, 'branch_id' => $this->branch->id, 'warehouse_id' => $this->warehouseId, 'quantity' => 6]);

        Stock::create(['product_id' => $this->cartonProduct->id, 'branch_id' => $this->branch->id, 'qty' => 30]);
        WarehouseStock::create(['product_id' => $this->cartonProduct->id, 'branch_id' => $this->branch->id, 'warehouse_id' => null, 'quantity' => 30]);

        $this->actingAs($this->admin);
    }

    public function test_direct_purchase_return_page_and_index_render_cleanly(): void
    {
        $this->get('/purchase/return')->assertOk()->assertSee('Direct Purchase Return');
        $this->get('/direct-purchase-return/create')
            ->assertOk()
            ->assertSee('Direct Purchase Return')
            ->assertSee('Credit Note')
            ->assertDontSee('(Khata)')
            ->assertSee('Cash Refund')
            ->assertSee('data-balance="50000"', false)
            ->assertSee('Balance:');
    }

    public function test_direct_purchase_return_credit_note_deducts_shop_and_warehouse_stock_and_reduces_vendor_payable(): void
    {
        $res = $this->postJson('/direct-purchase-return/store', [
            'branch_id'     => $this->branch->id,
            'vendor_id'     => $this->vendor->id,
            'warehouse_id'  => 'branch_' . $this->branch->id,
            'return_date'   => '2026-12-07',
            'reference'     => 'PRET-TEST-01',
            'return_note'   => 'Defective fans',
            'product_id'    => [$this->product->id, $this->product->id],
            'row_warehouse' => ['branch_' . $this->branch->id, 'warehouse_' . $this->warehouseId],
            'qty'           => [1, 2],
            'price'         => [2500, 2500],
            'unit'          => ['pcs', 'pcs'],
            'item_disc'     => [0, 500],
            'refund_type'   => 'credit',
        ]);

        $res->assertOk()->assertJson(['success' => true]);

        $ret = PurchaseReturn::firstOrFail();
        $this->assertNull($ret->purchase_id);
        $this->assertEqualsWithDelta(7500.0, (float)$ret->bill_amount, 0.01);
        $this->assertEqualsWithDelta(500.0, (float)$ret->item_discount, 0.01);
        $this->assertEqualsWithDelta(7000.0, (float)$ret->net_amount, 0.01);

        // Stock: 10 - 3 = 7 total; Shop 4 - 1 = 3; Warehouse 6 - 2 = 4
        $this->assertEqualsWithDelta(7.0, (float)Stock::where('product_id', $this->product->id)->value('qty'), 0.01);
        $this->assertEqualsWithDelta(3.0, (float)WarehouseStock::where('product_id', $this->product->id)->whereNull('warehouse_id')->value('quantity'), 0.01);
        $this->assertEqualsWithDelta(4.0, (float)WarehouseStock::where('product_id', $this->product->id)->where('warehouse_id', $this->warehouseId)->value('quantity'), 0.01);

        // Vendor payable: 10000 - 7000 = 3000
        $closing = (float)VendorLedger::where('vendor_id', $this->vendor->id)->latest('id')->value('closing_balance');
        $this->assertEqualsWithDelta(3000.0, $closing, 0.01);
    }

    public function test_direct_purchase_return_cash_refund_debits_cash_account_and_offsets_vendor_ledger(): void
    {
        $res = $this->postJson('/direct-purchase-return/store', [
            'branch_id'         => $this->branch->id,
            'vendor_id'         => $this->vendor->id,
            'warehouse_id'      => 'warehouse_' . $this->warehouseId,
            'return_date'       => '2026-12-07',
            'reference'         => 'PRET-TEST-02',
            'product_id'        => [$this->product->id],
            'row_warehouse'     => ['warehouse_' . $this->warehouseId],
            'qty'               => [2],
            'price'             => [2500],
            'unit'              => ['pcs'],
            'item_disc'         => [0],
            'refund_type'       => 'cash',
            'refund_account_id' => [$this->cashAcc->id],
            'refund_amount'     => [5000],
        ]);

        $res->assertOk()->assertJson(['success' => true]);

        // Cash in Hand increased from 50,000 to 55,000
        $this->assertEqualsWithDelta(55000.0, AccountLedgerEntry::getClosingBalance($this->cashAcc->id), 0.01);

        // Vendor payable remains 10,000 (credit note -5000 + cash refund +5000)
        $closing = (float)VendorLedger::where('vendor_id', $this->vendor->id)->latest('id')->value('closing_balance');
        $this->assertEqualsWithDelta(10000.0, $closing, 0.01);
    }

    public function test_direct_purchase_return_blocks_negative_stock_atomically(): void
    {
        $res = $this->postJson('/direct-purchase-return/store', [
            'branch_id'     => $this->branch->id,
            'vendor_id'     => $this->vendor->id,
            'warehouse_id'  => 'branch_' . $this->branch->id,
            'return_date'   => '2026-12-07',
            'product_id'    => [$this->product->id],
            'row_warehouse' => ['branch_' . $this->branch->id],
            'qty'           => [99], // Shop only has 4
            'price'         => [2500],
            'unit'          => ['pcs'],
            'refund_type'   => 'credit',
        ]);

        $res->assertStatus(422);
        $this->assertSame(0, PurchaseReturn::count());
        $this->assertEqualsWithDelta(10.0, (float)Stock::where('product_id', $this->product->id)->value('qty'), 0.01);
        $this->assertEqualsWithDelta(4.0, (float)WarehouseStock::where('product_id', $this->product->id)->whereNull('warehouse_id')->value('quantity'), 0.01);
    }

    public function test_direct_purchase_return_enforces_profile_price_for_non_admin_and_handles_carton_qty(): void
    {
        $this->actingAs($this->staff);

        // Staff tries to tamper price=100 on cartonProduct (wholesale_price=10000, piece_per_pack=10)
        $res = $this->postJson('/direct-purchase-return/store', [
            'branch_id'     => $this->branch->id,
            'vendor_id'     => $this->vendor->id,
            'warehouse_id'  => 'branch_' . $this->branch->id,
            'return_date'   => '2026-12-07',
            'product_id'    => [$this->cartonProduct->id],
            'row_warehouse' => ['branch_' . $this->branch->id],
            'qty'           => [2], // 2 cartons = 20 pcs
            'price'         => [100], // tampered
            'unit'          => ['Carton'],
            'item_disc'     => [0],
            'refund_type'   => 'credit',
        ]);

        $res->assertOk();
        $ret = PurchaseReturn::firstOrFail();
        // Enforced 2 * 10000 = 20000
        $this->assertEqualsWithDelta(20000.0, (float)$ret->net_amount, 0.01);
        // Stock: 30 - 20 = 10 pcs
        $this->assertEqualsWithDelta(10.0, (float)Stock::where('product_id', $this->cartonProduct->id)->value('qty'), 0.01);
    }
}
