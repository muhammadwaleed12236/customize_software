<?php

namespace Tests\Feature;

use App\Models\Branch;
use App\Models\Product;
use App\Models\Purchase;
use App\Models\PurchaseItem;
use App\Models\PurchaseReturn;
use App\Models\Stock;
use App\Models\User;
use App\Models\Vendor;
use App\Models\VendorLedger;
use App\Models\WarehouseStock;
use Illuminate\Support\Facades\DB;
use Spatie\Permission\Models\Role;
use Tests\TestCase;

class PurchaseReturnLocationTest extends TestCase
{
    protected User $admin;
    protected Branch $branchA;
    protected Branch $branchB;
    protected int $whA1;
    protected int $whA2;
    protected int $whB1;
    protected Vendor $vendor;
    protected Product $product;
    protected Purchase $purchaseShop;
    protected Purchase $purchaseWh;

    protected function setUp(): void
    {
        parent::setUp();

        if (DB::connection()->getDatabaseName() !== 'binsult1_aminsons_test') {
            $this->fail('Refusing to run destructive test suite outside isolated binsult1_aminsons_test database.');
        }

        DB::statement('SET FOREIGN_KEY_CHECKS=0');
        foreach ([
            'purchase_return_items',
            'purchase_returns',
            'purchase_items',
            'purchases',
            'vendor_ledgers',
            'stock_movements',
            'warehouse_stocks',
            'stocks',
            'branch_warehouse',
            'warehouses',
            'products',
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

        $role = Role::firstOrCreate(['name' => 'super admin', 'guard_name' => 'web']);

        $this->branchA = Branch::create(['name' => 'Smart Electronics']);
        $this->branchB = Branch::create(['name' => 'Other Branch']);

        $this->admin = User::create([
            'name' => 'Admin',
            'email' => 'admin-retloc@test.local',
            'password' => bcrypt('password'),
            'branch_id' => $this->branchA->id,
        ]);
        $this->admin->assignRole($role);

        $this->whA1 = DB::table('warehouses')->insertGetId([
            'warehouse_name' => 'Branch A Godown 1',
            'created_at' => now(),
            'updated_at' => now(),
        ]);
        $this->whA2 = DB::table('warehouses')->insertGetId([
            'warehouse_name' => 'Branch A Godown 2',
            'created_at' => now(),
            'updated_at' => now(),
        ]);
        $this->whB1 = DB::table('warehouses')->insertGetId([
            'warehouse_name' => 'Branch B Foreign Godown',
            'created_at' => now(),
            'updated_at' => now(),
        ]);

        DB::table('branch_warehouse')->insert([
            ['branch_id' => $this->branchA->id, 'warehouse_id' => $this->whA1],
            ['branch_id' => $this->branchA->id, 'warehouse_id' => $this->whA2],
            ['branch_id' => $this->branchB->id, 'warehouse_id' => $this->whB1],
        ]);

        $this->vendor = Vendor::create([
            'branch_id' => $this->branchA->id,
            'name' => 'H.E Supplier',
            'opening_balance' => 10000,
        ]);

        VendorLedger::create([
            'vendor_id' => $this->vendor->id,
            'opening_balance' => 10000,
            'previous_balance' => 10000,
            'closing_balance' => 10000,
        ]);

        $this->product = Product::create([
            'item_code' => 'ITEM-0378',
            'item_name' => 'PEL PRGD-2550',
            'piece_per_pack' => 1,
            'wholesale_price' => 5000,
            'price' => 6000,
        ]);

        // Stock: 10 in Shop (warehouse_id = null), 8 in whA1, 5 in whA2 => total 23
        Stock::create([
            'product_id' => $this->product->id,
            'branch_id' => $this->branchA->id,
            'qty' => 23,
        ]);
        WarehouseStock::create([
            'product_id' => $this->product->id,
            'branch_id' => $this->branchA->id,
            'warehouse_id' => null,
            'quantity' => 10,
        ]);
        WarehouseStock::create([
            'product_id' => $this->product->id,
            'branch_id' => $this->branchA->id,
            'warehouse_id' => $this->whA1,
            'quantity' => 8,
        ]);
        WarehouseStock::create([
            'product_id' => $this->product->id,
            'branch_id' => $this->branchA->id,
            'warehouse_id' => $this->whA2,
            'quantity' => 5,
        ]);

        $this->purchaseShop = Purchase::create([
            'invoice_no' => 'P-INV-0151',
            'branch_id' => $this->branchA->id,
            'warehouse_id' => null,
            'vendor_id' => $this->vendor->id,
            'purchase_date' => now()->toDateString(),
            'subtotal' => 25000,
            'net_amount' => 25000,
            'due_amount' => 25000,
            'status_purchase' => 'Approved',
        ]);
        PurchaseItem::create([
            'purchase_id' => $this->purchaseShop->id,
            'product_id' => $this->product->id,
            'unit' => 'Piece',
            'price' => 5000,
            'qty' => 5,
            'line_total' => 25000,
        ]);

        $this->purchaseWh = Purchase::create([
            'invoice_no' => 'P-INV-0152',
            'branch_id' => $this->branchA->id,
            'warehouse_id' => $this->whA1,
            'vendor_id' => $this->vendor->id,
            'purchase_date' => now()->toDateString(),
            'subtotal' => 25000,
            'net_amount' => 25000,
            'due_amount' => 25000,
            'status_purchase' => 'Approved',
        ]);
        PurchaseItem::create([
            'purchase_id' => $this->purchaseWh->id,
            'product_id' => $this->product->id,
            'unit' => 'Piece',
            'price' => 5000,
            'qty' => 5,
            'line_total' => 25000,
        ]);
    }

    public function test_return_form_shows_shop_and_warehouse_radios_with_only_invoice_branch_warehouses(): void
    {
        $this->actingAs($this->admin);

        $this->get('/purchase/return/' . $this->purchaseShop->id)
            ->assertOk()
            ->assertSee('Return From (Stock Location)')
            ->assertSee('Shop')
            ->assertSee('Warehouse')
            ->assertSee('Branch A Godown 1')
            ->assertSee('Branch A Godown 2')
            ->assertDontSee('Branch B Foreign Godown');
    }

    public function test_purchase_return_from_shop_deducts_shop_stock_only_and_saves_null_warehouse(): void
    {
        $this->actingAs($this->admin);

        $res = $this->post('/purchase/return/store', [
            'purchase_id' => $this->purchaseShop->id,
            'vendor_id' => $this->vendor->id,
            'return_location_type' => 'shop',
            'return_date' => now()->toDateString(),
            'return_reason' => 'Defective at shop',
            'product_id' => [$this->product->id],
            'unit' => ['Piece'],
            'price' => [5000],
            'item_disc' => [0],
            'qty' => [2],
            'discount' => 0,
        ]);

        $res->assertRedirect(route('purchase.return.index'));

        $ret = PurchaseReturn::latest('id')->first();
        $this->assertNotNull($ret);
        $this->assertNull($ret->warehouse_id);
        $this->assertEquals(10000.0, (float)$ret->net_amount);

        // Shop stock: 10 - 2 = 8; whA1 still 8; whA2 still 5; branch total 23 - 2 = 21
        $this->assertEquals(8.0, (float)WarehouseStock::where('product_id', $this->product->id)->where('branch_id', $this->branchA->id)->whereNull('warehouse_id')->value('quantity'));
        $this->assertEquals(8.0, (float)WarehouseStock::where('product_id', $this->product->id)->where('branch_id', $this->branchA->id)->where('warehouse_id', $this->whA1)->value('quantity'));
        $this->assertEquals(21.0, (float)Stock::where('product_id', $this->product->id)->where('branch_id', $this->branchA->id)->value('qty'));

        // Index displays Shop instead of N/A
        $this->get('/purchase/return')->assertOk()->assertSee('Shop');
    }

    public function test_purchase_return_from_selected_warehouse_deducts_chosen_warehouse_stock_only(): void
    {
        $this->actingAs($this->admin);

        $res = $this->post('/purchase/return/store', [
            'purchase_id' => $this->purchaseShop->id,
            'vendor_id' => $this->vendor->id,
            'return_location_type' => 'warehouse',
            'warehouse_id' => $this->whA2,
            'return_date' => now()->toDateString(),
            'return_reason' => 'Returning from Godown 2',
            'product_id' => [$this->product->id],
            'unit' => ['Piece'],
            'price' => [5000],
            'item_disc' => [0],
            'qty' => [3],
            'discount' => 0,
        ]);

        $res->assertRedirect(route('purchase.return.index'));

        $ret = PurchaseReturn::latest('id')->first();
        $this->assertNotNull($ret);
        $this->assertEquals($this->whA2, (int)$ret->warehouse_id);

        // whA2: 5 - 3 = 2; Shop still 10; whA1 still 8; branch total 23 - 3 = 20
        $this->assertEquals(2.0, (float)WarehouseStock::where('product_id', $this->product->id)->where('branch_id', $this->branchA->id)->where('warehouse_id', $this->whA2)->value('quantity'));
        $this->assertEquals(10.0, (float)WarehouseStock::where('product_id', $this->product->id)->where('branch_id', $this->branchA->id)->whereNull('warehouse_id')->value('quantity'));
        $this->assertEquals(8.0, (float)WarehouseStock::where('product_id', $this->product->id)->where('branch_id', $this->branchA->id)->where('warehouse_id', $this->whA1)->value('quantity'));
        $this->assertEquals(20.0, (float)Stock::where('product_id', $this->product->id)->where('branch_id', $this->branchA->id)->value('qty'));
    }

    public function test_purchase_return_rejects_warehouse_from_another_branch(): void
    {
        $this->actingAs($this->admin);

        $res = $this->post('/purchase/return/store', [
            'purchase_id' => $this->purchaseShop->id,
            'vendor_id' => $this->vendor->id,
            'return_location_type' => 'warehouse',
            'warehouse_id' => $this->whB1,
            'return_date' => now()->toDateString(),
            'product_id' => [$this->product->id],
            'unit' => ['Piece'],
            'price' => [5000],
            'item_disc' => [0],
            'qty' => [1],
        ]);

        $res->assertSessionHasErrors('warehouse_id');
        $this->assertEquals(0, PurchaseReturn::count());
    }

    public function test_purchase_return_allows_negative_stock_on_selected_warehouse(): void
    {
        $this->actingAs($this->admin);

        // Set whA2 stock to 2 and return 4 => whA2 goes to -2, branch stock 23 - 4 = 19
        WarehouseStock::where('product_id', $this->product->id)
            ->where('branch_id', $this->branchA->id)
            ->where('warehouse_id', $this->whA2)
            ->update(['quantity' => 2]);

        $res = $this->post('/purchase/return/store', [
            'purchase_id' => $this->purchaseShop->id,
            'vendor_id' => $this->vendor->id,
            'return_location_type' => 'warehouse',
            'warehouse_id' => $this->whA2,
            'return_date' => now()->toDateString(),
            'product_id' => [$this->product->id],
            'unit' => ['Piece'],
            'price' => [5000],
            'item_disc' => [0],
            'qty' => [4],
        ]);

        $res->assertRedirect(route('purchase.return.index'));
        $this->assertEquals(1, PurchaseReturn::count());
        $this->assertEquals(-2.0, (float)WarehouseStock::where('product_id', $this->product->id)->where('branch_id', $this->branchA->id)->where('warehouse_id', $this->whA2)->value('quantity'));
        $this->assertEquals(19.0, (float)Stock::where('product_id', $this->product->id)->where('branch_id', $this->branchA->id)->value('qty'));
    }
}
