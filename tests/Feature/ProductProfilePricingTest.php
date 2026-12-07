<?php

namespace Tests\Feature;

use App\Models\Account;
use App\Models\AccountHead;
use App\Models\Branch;
use App\Models\Category;
use App\Models\Product;
use App\Models\Purchase;
use App\Models\Sale;
use App\Models\SaleItem;
use App\Models\Stock;
use App\Models\User;
use App\Models\Vendor;
use Illuminate\Support\Facades\DB;
use Spatie\Permission\Models\Role;
use Tests\TestCase;

class ProductProfilePricingTest extends TestCase
{
    protected User $admin;
    protected User $staff;
    protected Branch $branch;
    protected int $categoryId;
    protected Vendor $vendor;
    protected Account $cashAcc;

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
            'vendor_ledgers',
            'vendor_remaining',
            'purchases',
            'purchase_items',
            'sales',
            'sale_items',
            'stocks',
            'stock_movements',
            'product_variants',
            'products',
            'categories',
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

        Role::firstOrCreate(['name' => 'super admin', 'guard_name' => 'web']);
        Role::firstOrCreate(['name' => 'branch manager', 'guard_name' => 'web']);

        $this->admin = User::create([
            'name'      => 'Admin User',
            'email'     => 'admin@pricing.local',
            'password'  => bcrypt('password'),
            'branch_id' => $this->branch->id,
        ]);
        $this->admin->assignRole('super admin');

        $this->staff = User::create([
            'name'      => 'Branch Manager',
            'email'     => 'manager@pricing.local',
            'password'  => bcrypt('password'),
            'branch_id' => $this->branch->id,
        ]);
        $this->staff->assignRole('branch manager');

        $this->categoryId = DB::table('categories')->insertGetId(['name' => 'Fans', 'created_at' => now(), 'updated_at' => now()]);
        $this->vendor = Vendor::create(['name' => 'Test Vendor', 'branch_id' => $this->branch->id, 'opening_balance' => 0]);

        $head = AccountHead::create(['id' => 1, 'name' => 'Cash in Hand', 'branch_id' => $this->branch->id]);
        $this->cashAcc = Account::create([
            'head_id'         => $head->id,
            'branch_id'       => $this->branch->id,
            'title'           => 'Cash in Hand',
            'account_code'    => 'B11-CASH-001',
            'type'            => 'Debit',
            'opening_balance' => 100000,
            'status'          => 1,
        ]);

        $this->actingAs($this->admin);
    }

    public function test_admin_can_set_and_update_prices_in_product_profile_and_non_admin_cannot(): void
    {
        // Admin creates product with wholesale=2500, retail=3200
        $this->post('/store-product', [
            'branch_id'       => $this->branch->id,
            'category_id'     => $this->categoryId,
            'product_name'    => 'Copper Fan',
            'model'           => 'CF-100',
            'wholesale_price' => 2500,
            'price'           => 3200,
        ])->assertRedirect();

        $product = Product::where('item_name', 'Copper Fan')->firstOrFail();
        $this->assertEqualsWithDelta(2500.0, (float)$product->wholesale_price, 0.01);
        $this->assertEqualsWithDelta(3200.0, (float)$product->price, 0.01);

        // Non-admin attempts to update prices -> must be ignored
        $this->actingAs($this->staff);
        $this->put("/product/update/{$product->id}", [
            'branch_id'       => $this->branch->id,
            'category_id'     => $this->categoryId,
            'product_name'    => 'Copper Fan Updated',
            'model'           => 'CF-100',
            'wholesale_price' => 9999,
            'price'           => 9999,
        ])->assertRedirect();

        $product->refresh();
        $this->assertSame('Copper Fan Updated', $product->item_name);
        $this->assertEqualsWithDelta(2500.0, (float)$product->wholesale_price, 0.01);
        $this->assertEqualsWithDelta(3200.0, (float)$product->price, 0.01);

        // Non-admin creates a new product -> prices forced to 0
        $this->post('/store-product', [
            'branch_id'       => $this->branch->id,
            'category_id'     => $this->categoryId,
            'product_name'    => 'Staff Product',
            'model'           => 'SP-1',
            'wholesale_price' => 5000,
            'price'           => 6000,
        ])->assertRedirect();

        $staffProd = Product::where('item_name', 'Staff Product')->firstOrFail();
        $this->assertEqualsWithDelta(0.0, (float)$staffProd->wholesale_price, 0.01);
        $this->assertEqualsWithDelta(0.0, (float)$staffProd->price, 0.01);
    }

    public function test_opening_stock_does_not_overwrite_product_profile_prices(): void
    {
        $product = Product::create([
            'branch_id'       => $this->branch->id,
            'category_id'     => $this->categoryId,
            'item_code'       => 'ITEM-0001',
            'item_name'       => 'Profile Priced Fan',
            'model'           => 'PPF-1',
            'wholesale_price' => 2500,
            'price'           => 3200,
            'piece_per_pack'  => 1,
        ]);

        // Even if wholesale_price/retail_price are sent in opening stock request, they must not overwrite Product Profile prices
        $this->postJson('/opening-stocks/store', [
            'branch_id'  => $this->branch->id,
            'stock_date' => '2026-12-03',
            'rows'       => [
                [
                    'product_id'      => $product->id,
                    'opening_qty'     => 5,
                    'alert_qty'       => 2,
                    'wholesale_price' => 1111,
                    'retail_price'    => 2222,
                    'allocation_data' => json_encode([['location_type' => 'shop', 'warehouse_id' => null, 'quantity' => 5]]),
                ],
            ],
        ])->assertOk();

        $product->refresh();
        $this->assertEqualsWithDelta(2500.0, (float)$product->wholesale_price, 0.01);
        $this->assertEqualsWithDelta(3200.0, (float)$product->price, 0.01);
        $this->assertEqualsWithDelta(5.0, (float)$product->initial_stock, 0.01);

        // Update opening stock also preserves Product Profile prices
        $this->post("/opening-stocks/{$product->id}/update", [
            'branch_id'       => $this->branch->id,
            'opening_qty'     => 8,
            'alert_qty'       => 3,
            'wholesale_price' => 7777,
            'retail_price'    => 8888,
            'allocation_data' => json_encode([['location_type' => 'shop', 'warehouse_id' => null, 'quantity' => 8]]),
        ])->assertRedirect();

        $product->refresh();
        $this->assertEqualsWithDelta(2500.0, (float)$product->wholesale_price, 0.01);
        $this->assertEqualsWithDelta(3200.0, (float)$product->price, 0.01);
    }

    public function test_purchase_and_sale_auto_fetch_and_lock_prices_for_non_admin(): void
    {
        $product = Product::create([
            'branch_id'       => $this->branch->id,
            'category_id'     => $this->categoryId,
            'item_code'       => 'ITEM-0002',
            'item_name'       => 'Locked Price Fan',
            'model'           => 'LPF-1',
            'wholesale_price' => 2500,
            'price'           => 3200,
            'piece_per_pack'  => 1,
        ]);

        Stock::create([
            'product_id' => $product->id,
            'branch_id'  => $this->branch->id,
            'qty'        => 10,
        ]);

        // Non-admin submits tampered purchase price 999 -> must be forced to 2500
        $this->actingAs($this->staff);
        $this->post('/Purchase/stote', [
            'branch_id'     => $this->branch->id,
            'vendor_id'     => $this->vendor->id,
            'purchase_type' => 'local',
            'purchase_date' => '2026-12-03',
            'product_id'    => [$product->id],
            'qty'           => [2],
            'price'         => [999],
            'unit'          => ['PIECES'],
            'payment_type'  => 'pay_later',
        ])->assertRedirect()->assertSessionHas('success');

        $purchase = Purchase::firstOrFail();
        $this->assertEqualsWithDelta(5000.0, (float)$purchase->net_amount, 0.01);

        // Non-admin submits tampered sale retail_price 500 -> must be forced to 3200
        $saleRes = $this->postJson('/sale/ajax/post', [
            'branch_id'      => $this->branch->id,
            'customer_id'    => null,
            'product_id'     => [$product->id],
            'sales_qty'      => [1],
            'retail_price'   => [500],
            'sale_unit'      => ['pcs'],
            'sales_amount'   => [500],
            'total_subtotal' => 500,
            'total_net'      => 500,
        ]);
        $saleRes->assertOk();

        $sale = Sale::firstOrFail();
        $saleItem = SaleItem::where('sale_id', $sale->id)->firstOrFail();
        $this->assertEqualsWithDelta(3200.0, (float)$saleItem->retail_price, 0.01);
    }

    public function test_product_profile_saves_standard_and_customize_packaging_types_and_renders_fields(): void
    {
        $this->actingAs($this->admin);

        $unitId = DB::table('units')->insertGetId(['name' => 'Carton', 'created_at' => now(), 'updated_at' => now()]);

        $createView = $this->get('/create_prodcut');
        $createView->assertOk();
        $createView->assertSee('Packaging Type');
        $createView->assertSee('Pack Qty');
        $createView->assertSee('Unit/Pack');
        $createView->assertSee('Loose Pcs');
        $createView->assertSee('Add Unit');

        // Create Customize product
        $this->post('/store-product', [
            'branch_id'       => $this->branch->id,
            'category_id'     => $this->categoryId,
            'product_name'    => 'Carton Fan',
            'model'           => 'CF-200',
            'packing_type'    => 'Customize',
            'unit'            => $unitId,
            'packing_qty'     => 2,
            'piece_per_pack'  => 12,
            'loose_piece'     => 3,
            'wholesale_price' => 2500,
            'price'           => 3200,
        ])->assertRedirect();

        $prod = Product::where('item_name', 'Carton Fan')->firstOrFail();
        $this->assertSame('Customize', $prod->pack_type);
        $this->assertEqualsWithDelta(2.0, (float)$prod->pack_qty, 0.01);
        $this->assertEqualsWithDelta(12.0, (float)$prod->piece_per_pack, 0.01);
        $this->assertEqualsWithDelta(3.0, (float)$prod->loose_piece, 0.01);

        $editView = $this->get("/products/{$prod->id}/edit");
        $editView->assertOk();
        $editView->assertSee('Packaging Type');
        $editView->assertSee('Pack Qty');
        $editView->assertSee('Unit/Pack');
        $editView->assertSee('Loose Pcs');

        // Verify Opening Stock Index renders cleanly even when variant products with warehouse_stocks exist
        $varId = DB::table('product_variants')->insertGetId([
            'product_id'   => $prod->id,
            'variant_name' => 'Black',
            'color'        => 'Black',
            'barcode'      => '10001-1',
            'status'       => 1,
            'created_at'   => now(),
            'updated_at'   => now(),
        ]);
        DB::table('products')->where('id', $prod->id)->update(['has_variants' => 1]);
        DB::table('warehouse_stocks')->insert([
            'product_id'   => $prod->id,
            'variant_id'   => $varId,
            'branch_id'    => $this->branch->id,
            'warehouse_id' => null,
            'quantity'     => 5,
            'created_at'   => now(),
            'updated_at'   => now(),
        ]);

        $this->get('/opening-stocks')->assertOk();
    }
}
