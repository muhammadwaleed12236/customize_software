<?php

namespace Tests\Feature;

use Tests\TestCase;
use App\Models\User;
use App\Models\Branch;
use App\Models\Category;
use App\Models\Subcategory;
use App\Models\Brand;
use App\Models\Unit;
use App\Models\Product;
use App\Models\ProductRateHistory;
use App\Models\Warehouse;
use App\Services\ProductRateHistoryService;
use Illuminate\Foundation\Testing\DatabaseTransactions;
use Spatie\Permission\Models\Permission;
use Spatie\Permission\Models\Role;

class ProductRateLedgerTest extends TestCase
{
    use DatabaseTransactions;

    protected User $user;
    protected Branch $branch;
    protected Category $category;
    protected Subcategory $subcategory;
    protected Brand $brand;
    protected Unit $unit;
    protected Product $product;

    protected function setUp(): void
    {
        parent::setUp();

        $this->branch = Branch::first() ?? Branch::forceCreate([
            'name' => 'smart Eletronics',
            'code' => 'SE01',
            'status' => 'active',
        ]);

        $this->user = User::first() ?? User::forceCreate([
            'name' => 'Admin',
            'email' => 'admin@admin.com',
            'password' => bcrypt('password'),
            'branch_id' => $this->branch->id,
        ]);

        foreach (['report.product.ledger.view', 'product.edit', 'purchase.create'] as $perm) {
            Permission::findOrCreate($perm, 'web');
        }
        $role = Role::findOrCreate('super admin', 'web');
        $role->givePermissionTo(['report.product.ledger.view', 'product.edit', 'purchase.create']);
        if (!$this->user->hasRole('super admin')) {
            $this->user->assignRole($role);
        }

        $this->category = Category::first() ?? Category::forceCreate(['name' => 'Fan']);
        $this->subcategory = Subcategory::first() ?? Subcategory::forceCreate([
            'category_id' => $this->category->id,
            'name' => 'Ceiling Fan',
        ]);
        $this->brand = Brand::first() ?? Brand::forceCreate(['name' => 'Pak Fans']);
        $this->unit = Unit::first() ?? Unit::forceCreate(['name' => 'PIECES']);

        $this->product = Product::forceCreate([
            'creater_id' => $this->user->id,
            'branch_id' => $this->branch->id,
            'category_id' => $this->category->id,
            'sub_category_id' => $this->subcategory->id,
            'brand_id' => $this->brand->id,
            'unit_id' => $this->unit->id,
            'item_code' => 'RL-TEST-' . rand(1000, 9999),
            'item_name' => 'Rate Ledger Test Fan',
            'model' => 'RL-100',
            'wholesale_price' => 5000,
            'price' => 6000,
        ]);

        // Seed initial rate entry so backfillIfEmpty doesn't skip our test product
        ProductRateHistoryService::recordChange(
            $this->product->id,
            5000,
            4000,
            'product_create',
            $this->product->item_code,
            $this->branch->id,
            $this->user->id,
            now()->subDays(2),
            false
        );
    }

    public function test_navbar_and_rate_ledger_page_render_with_columns_and_filters()
    {
        $dash = $this->actingAs($this->user)->get('/');
        $dash->assertStatus(200);
        $dash->assertSee(route('report.rate_ledger'), false);
        $dash->assertSee('Rate Ledger', false);

        $page = $this->actingAs($this->user)->get(route('report.rate_ledger'));
        $page->assertStatus(200);
        $page->assertSee('Product Rate Ledger', false);
        $page->assertSee('Product Name', false);
        $page->assertSee('Wholesale Rate', false);
        $page->assertSee('Purchase Rate', false);
        $page->assertSee('Date', false);
        $page->assertSee('filterFromDate', false);
        $page->assertSee('filterProduct', false);
        $page->assertSee('filterRateType', false);
    }

    public function test_product_update_and_purchase_create_log_rate_changes_and_filters_work()
    {
        // 1. Update wholesale rate on product edit: 5000 -> 5500
        $editResp = $this->actingAs($this->user)->put(route('product.update', $this->product->id), [
            'branch_id' => $this->branch->id,
            'category_id' => $this->category->id,
            'sub_category_id' => $this->subcategory->id,
            'brand_id' => $this->brand->id,
            'unit' => $this->unit->id,
            'item_code' => $this->product->item_code,
            'product_name' => $this->product->item_name,
            'model' => 'RL-100',
            'wholesale_price' => 5500,
            'price' => 6500,
            'packing_type' => 'Standard',
        ]);
        $editResp->assertRedirect(route('product'));

        $this->assertDatabaseHas('product_rate_histories', [
            'product_id' => $this->product->id,
            'wholesale_rate' => 5500.00,
            'old_wholesale_rate' => 5000.00,
            'source_type' => 'product_edit',
        ]);

        // 2. Create Local Purchase with new purchase rate: 4000 -> 4600
        $warehouse = Warehouse::first() ?? Warehouse::forceCreate(['warehouse_name' => 'Main Store']);
        $purResp = $this->actingAs($this->user)->post(route('purchase.storeLocal'), [
            '_vendor_mode' => 'local',
            'local_vendor_name' => 'Test Market',
            'branch_id' => $this->branch->id,
            'purchase_to' => 'warehouse',
            'warehouse_id' => $warehouse->id,
            'purchase_date' => now()->format('Y-m-d'),
            'product_id' => [$this->product->id],
            'unit' => ['pcs'],
            'qty' => [5],
            'price' => [4600],
            'item_discount' => [0],
            'discount' => 0,
            'extra_cost' => 0,
            'payment_type' => 'pay_later',
        ]);
        $purResp->assertRedirect(route('Purchase.home'));

        $this->assertDatabaseHas('product_rate_histories', [
            'product_id' => $this->product->id,
            'purchase_rate' => 4600.00,
            'old_purchase_rate' => 4000.00,
            'source_type' => 'purchase_invoice',
        ]);

        // 3. Filter by product_id + date range + rate_type=purchase & min_rate=4500
        $fetchResp = $this->actingAs($this->user)->getJson(route('report.rate_ledger.fetch', [
            'product_id' => $this->product->id,
            'from_date'  => now()->subDay()->format('Y-m-d'),
            'to_date'    => now()->addDay()->format('Y-m-d'),
            'rate_type'  => 'purchase',
            'min_rate'   => 4500,
            'max_rate'   => 4700,
        ]));

        $fetchResp->assertStatus(200);
        $rows = $fetchResp->json('rows');
        $this->assertCount(1, $rows);
        $this->assertEquals(4600.0, (float)$rows[0]['purchase_rate']);
        $this->assertEquals(5500.0, (float)$rows[0]['wholesale_rate']);
        $this->assertEquals($this->product->item_name, $rows[0]['product_name']);
    }
}
