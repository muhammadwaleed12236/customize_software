<?php

namespace Tests\Feature;

use Tests\TestCase;
use App\Models\User;
use App\Models\Branch;
use App\Models\Vendor;
use App\Models\Category;
use App\Models\Subcategory;
use App\Models\Brand;
use App\Models\Unit;
use App\Models\Product;
use App\Models\Purchase;
use App\Models\PurchaseItem;
use Illuminate\Foundation\Testing\DatabaseTransactions;
use Spatie\Permission\Models\Permission;
use Spatie\Permission\Models\Role;

class PurchaseThermalPrintTest extends TestCase
{
    use DatabaseTransactions;

    protected User $user;
    protected Branch $branch;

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

        foreach (['purchase.view', 'purchase.invoice'] as $perm) {
            Permission::findOrCreate($perm, 'web');
        }
        $role = Role::findOrCreate('super admin', 'web');
        $role->givePermissionTo(['purchase.view', 'purchase.invoice']);
        if (!$this->user->hasRole('super admin')) {
            $this->user->assignRole($role);
        }
    }

    public function test_purchase_list_shows_thermal_print_link_and_thermal_invoice_renders()
    {
        $vendor = Vendor::first() ?? Vendor::forceCreate([
            'name' => 'A.S.F',
            'branch_id' => $this->branch->id,
        ]);

        $cat = Category::first() ?? Category::forceCreate(['name' => 'Fan']);
        $sub = Subcategory::first() ?? Subcategory::forceCreate(['category_id' => $cat->id, 'name' => 'Ceiling Fan']);
        $brand = Brand::first() ?? Brand::forceCreate(['name' => 'Pak Fans']);
        $unit = Unit::first() ?? Unit::forceCreate(['name' => 'PIECES']);

        $product = Product::first() ?? Product::forceCreate([
            'creater_id' => $this->user->id,
            'branch_id' => $this->branch->id,
            'category_id' => $cat->id,
            'sub_category_id' => $sub->id,
            'brand_id' => $brand->id,
            'unit_id' => $unit->id,
            'item_code' => 'THM-001',
            'item_name' => 'Thermal Test Fan',
            'model' => 'Phantom',
            'price' => 8500,
            'wholesale_price' => 8000,
        ]);

        $purchase = Purchase::forceCreate([
            'branch_id' => $this->branch->id,
            'vendor_id' => $vendor->id,
            'invoice_no' => 'P-INV-TEST-999',
            'purchase_date' => now()->format('Y-m-d'),
            'purchase_type' => 'local',
            'subtotal' => 12500,
            'discount' => 0,
            'extra_cost' => 0,
            'net_amount' => 12500,
            'paid_amount' => 2500,
            'due_amount' => 10000,
            'status_purchase' => 'Received',
        ]);

        PurchaseItem::forceCreate([
            'purchase_id' => $purchase->id,
            'product_id' => $product->id,
            'unit' => 'pcs',
            'price' => 6250,
            'qty' => 2,
            'item_discount' => 0,
            'line_total' => 12500,
        ]);

        // 1. Purchase index contains Thermal Print link in Manage dropdown
        $indexResp = $this->actingAs($this->user)->get(route('Purchase.home'));
        $indexResp->assertStatus(200);
        $indexResp->assertSee(route('purchase.thermal', $purchase->id), false);
        $indexResp->assertSee('Thermal Print', false);

        // 2. Thermal print route renders 80mm receipt cleanly
        $thermalResp = $this->actingAs($this->user)->get(route('purchase.thermal', $purchase->id));
        $thermalResp->assertStatus(200);
        $thermalResp->assertSee('Purchase Invoice', false);
        $thermalResp->assertSee($purchase->invoice_no, false);
        $thermalResp->assertSee($product->item_name, false);
        $thermalResp->assertSee('12,500.00', false);
        $thermalResp->assertSee('10,000.00', false);
        $thermalResp->assertSee('80mm', false);
    }
}
