<?php

namespace Tests\Feature;

use App\Exceptions\InsufficientStockException;
use App\Models\Account;
use App\Models\AccountHead;
use App\Models\Branch;
use App\Models\Brand;
use App\Models\Category;
use App\Models\Customer;
use App\Models\Product;
use App\Models\ProductBooking;
use App\Models\ProductBookingItem;
use App\Models\Purchase;
use App\Models\PurchaseItem;
use App\Models\Sale;
use App\Models\SaleItem;
use App\Models\SalePosting;
use App\Models\Stock;
use App\Models\Unit;
use App\Models\User;
use App\Models\Vendor;
use App\Models\Warehouse;
use App\Models\WarehouseStock;
use App\Services\SalePostingService;
use App\Services\WarehouseSelectionService;
use Illuminate\Support\Facades\DB;
use Spatie\Permission\Models\Role;
use Tests\TestCase;

class NonNegativeStockTest extends TestCase
{
    protected User $admin;
    protected Branch $branch;
    protected Warehouse $whA;
    protected Product $product;
    protected Product $cartonProduct;
    protected Customer $customer;
    protected Vendor $vendor;
    protected Account $cashAcc;

    protected function setUp(): void
    {
        parent::setUp();

        if (DB::connection()->getDatabaseName() !== 'binsult1_aminsons_test') {
            $this->fail('Refusing to run stock guard tests outside isolated binsult1_aminsons_test database.');
        }

        app()[\Spatie\Permission\PermissionRegistrar::class]->forgetCachedPermissions();

        DB::statement('SET FOREIGN_KEY_CHECKS=0');
        $tables = DB::select('SHOW FULL TABLES WHERE Table_type = "BASE TABLE"');
        $preserve = ['roles', 'permissions', 'role_has_permissions', 'migrations'];
        foreach ($tables as $tRow) {
            $tbl = array_values((array) $tRow)[0];
            if (!in_array($tbl, $preserve, true)) {
                DB::table($tbl)->truncate();
            }
        }
        DB::statement('SET FOREIGN_KEY_CHECKS=1');

        $this->branch = Branch::forceCreate([
            'name'    => 'Stock Guard Branch',
            'address' => 'Test Rd',
            'number'  => '03000000001',
            'status'  => 'active',
        ]);

        $this->whA = Warehouse::forceCreate([
            'warehouse_name' => 'WH-Guard-1',
            'location'       => 'Main Yard',
        ]);
        DB::table('branch_warehouse')->insert([
            'branch_id'    => $this->branch->id,
            'warehouse_id' => $this->whA->id,
        ]);

        $this->admin = User::forceCreate([
            'name'      => 'Guard Admin',
            'email'     => 'guard-admin@test.local',
            'branch_id' => $this->branch->id,
            'password'  => bcrypt('password'),
        ]);
        Role::firstOrCreate(['name' => 'super admin', 'guard_name' => 'web']);
        $this->admin->assignRole('super admin');
        $this->actingAs($this->admin);

        $cat = Category::forceCreate(['name' => 'Appliances']);
        $brand = Brand::forceCreate(['name' => 'TestBrand']);
        $pcsUnit = Unit::forceCreate(['name' => 'Piece']);
        $ctnUnit = Unit::forceCreate(['name' => 'Carton']);

        $this->product = Product::forceCreate([
            'creater_id'        => $this->admin->id,
            'branch_id'         => $this->branch->id,
            'category_id'       => $cat->id,
            'brand_id'          => $brand->id,
            'unit_id'           => $pcsUnit->id,
            'item_code'         => 'PRD-001',
            'item_name'         => 'Standard Fan',
            'model'             => 'SF-1',
            'wholesale_price'   => 4000,
            'price'             => 5000,
            'piece_per_pack'    => 1,
            'completion_status' => 'complete',
        ]);

        $this->cartonProduct = Product::forceCreate([
            'creater_id'        => $this->admin->id,
            'branch_id'         => $this->branch->id,
            'category_id'       => $cat->id,
            'brand_id'          => $brand->id,
            'unit_id'           => $ctnUnit->id,
            'item_code'         => 'PRD-CTN',
            'item_name'         => 'Carton Bulb Pack',
            'model'             => 'CB-6',
            'wholesale_price'   => 6000,
            'price'             => 7200,
            'pack_type'         => 'Customize',
            'piece_per_pack'    => 6,
            'completion_status' => 'complete',
        ]);

        $this->customer = Customer::forceCreate([
            'branch_id'       => $this->branch->id,
            'customer_id'     => 'CUST-01',
            'customer_name'   => 'Test Buyer',
            'opening_balance' => 0,
            'credit_limit'    => 5000000,
            'status'          => 'active',
        ]);

        $this->vendor = Vendor::forceCreate([
            'branch_id'       => $this->branch->id,
            'name'            => 'Test Supplier',
            'opening_balance' => 0,
        ]);

        $cashHead = AccountHead::forceCreate(['name' => 'Cash']);
        $this->cashAcc = Account::forceCreate([
            'branch_id'       => $this->branch->id,
            'head_id'         => $cashHead->id,
            'account_code'    => 'CASH-01',
            'title'           => 'Cash in Hand',
            'type'            => 'Debit',
            'opening_balance' => 100000,
            'status'          => 1,
        ]);
    }

    private function seedProductStock(Product $prod, float $shopQty, float $whQty): void
    {
        if ($shopQty != 0.0 || $shopQty < 0) {
            WarehouseStock::forceCreate([
                'branch_id'    => $this->branch->id,
                'warehouse_id' => null,
                'product_id'   => $prod->id,
                'quantity'     => $shopQty,
            ]);
        }
        if ($whQty != 0.0) {
            WarehouseStock::forceCreate([
                'branch_id'    => $this->branch->id,
                'warehouse_id' => $this->whA->id,
                'product_id'   => $prod->id,
                'quantity'     => $whQty,
            ]);
        }
        Stock::forceCreate([
            'branch_id'  => $this->branch->id,
            'product_id' => $prod->id,
            'qty'        => $shopQty + $whQty,
        ]);
    }

    public function test_ajax_post_allows_available_stock_and_strictly_blocks_negative_or_zero_stock(): void
    {
        $this->seedProductStock($this->product, 5, 4);

        // Attempt to sell 6 from Shop when Shop only has 5 (even though WH-A has 4)
        $resFail = $this->postJson('/sale/ajax/post', [
            'branch_id'          => $this->branch->id,
            'partyType'          => 'cash',
            'customer_id'        => $this->customer->id,
            'product_id'         => [$this->product->id],
            'sales_qty'          => [6],
            'retail_price'       => [5000],
            'discount_percentage'=> [0],
            'discount_amount'    => [0],
            'sales_amount'       => [30000],
            'warehouse_id'       => ['branch_' . $this->branch->id],
            'sale_unit'          => ['pcs'],
            'subTotal1'          => 30000,
            'subTotal2'          => 30000,
        ]);
        $resFail->assertStatus(422)->assertJson(['ok' => false]);
        $this->assertSame(0, Sale::count());
        $this->assertSame(0, (int) $this->branch->fresh()->invoice_counter);
        $this->assertEqualsWithDelta(5.0, (float) WarehouseStock::where('product_id', $this->product->id)->whereNull('warehouse_id')->value('quantity'), 0.01);
        $this->assertEqualsWithDelta(9.0, (float) Stock::where('product_id', $this->product->id)->value('qty'), 0.01);

        // Selling exact available Shop stock (5) succeeds and reduces Shop to 0
        $resOk = $this->postJson('/sale/ajax/post', [
            'branch_id'          => $this->branch->id,
            'partyType'          => 'cash',
            'customer_id'        => $this->customer->id,
            'product_id'         => [$this->product->id],
            'sales_qty'          => [5],
            'retail_price'       => [5000],
            'discount_percentage'=> [0],
            'discount_amount'    => [0],
            'sales_amount'       => [25000],
            'warehouse_id'       => ['branch_' . $this->branch->id],
            'sale_unit'          => ['pcs'],
            'subTotal1'          => 25000,
            'subTotal2'          => 25000,
            'receipt_account_id' => [$this->cashAcc->id],
            'receipt_amount'     => [25000],
        ]);
        $resOk->assertOk()->assertJson(['ok' => true]);
        $this->assertSame(1, Sale::count());
        $this->assertEqualsWithDelta(0.0, (float) WarehouseStock::where('product_id', $this->product->id)->whereNull('warehouse_id')->value('quantity'), 0.01);
        $this->assertEqualsWithDelta(4.0, (float) Stock::where('product_id', $this->product->id)->value('qty'), 0.01);

        // Next sale of 1 from empty Shop MUST fail cleanly with Shop remaining at 0
        $this->postJson('/sale/ajax/post', [
            'branch_id'          => $this->branch->id,
            'partyType'          => 'cash',
            'customer_id'        => $this->customer->id,
            'product_id'         => [$this->product->id],
            'sales_qty'          => [1],
            'retail_price'       => [5000],
            'discount_percentage'=> [0],
            'discount_amount'    => [0],
            'sales_amount'       => [5000],
            'warehouse_id'       => ['branch_' . $this->branch->id],
            'sale_unit'          => ['pcs'],
            'subTotal1'          => 5000,
            'subTotal2'          => 5000,
        ])->assertStatus(422)->assertJson(['ok' => false]);
        $this->assertEqualsWithDelta(0.0, (float) WarehouseStock::where('product_id', $this->product->id)->whereNull('warehouse_id')->value('quantity'), 0.01);
    }

    public function test_ajax_post_blocks_duplicate_rows_exceeding_stock_and_validates_carton_pieces(): void
    {
        $this->seedProductStock($this->cartonProduct, 0, 10); // 10 pcs in WH-A; 1 carton = 6 pcs

        // Two rows each selling 1 carton (6 + 6 = 12 pcs > 10 pcs) MUST fail
        $this->postJson('/sale/ajax/post', [
            'branch_id'          => $this->branch->id,
            'partyType'          => 'cash',
            'customer_id'        => $this->customer->id,
            'product_id'         => [$this->cartonProduct->id, $this->cartonProduct->id],
            'sales_qty'          => [1, 1],
            'retail_price'       => [7200, 7200],
            'discount_percentage'=> [0, 0],
            'discount_amount'    => [0, 0],
            'sales_amount'       => [7200, 7200],
            'warehouse_id'       => [$this->whA->id, $this->whA->id],
            'sale_unit'          => ['ctn', 'ctn'],
            'subTotal1'          => 14400,
            'subTotal2'          => 14400,
        ])->assertStatus(422)->assertJson(['ok' => false]);

        $this->assertEqualsWithDelta(10.0, (float) WarehouseStock::where('product_id', $this->cartonProduct->id)->where('warehouse_id', $this->whA->id)->value('quantity'), 0.01);

        // Selling 1.5 ctn (1 ctn + 5 pcs = 11 pcs > 10 pcs) MUST fail
        $this->postJson('/sale/ajax/post', [
            'branch_id'          => $this->branch->id,
            'partyType'          => 'cash',
            'customer_id'        => $this->customer->id,
            'product_id'         => [$this->cartonProduct->id],
            'sales_qty'          => ['1.5'],
            'retail_price'       => [7200],
            'discount_percentage'=> [0],
            'discount_amount'    => [0],
            'sales_amount'       => [13200],
            'warehouse_id'       => [$this->whA->id],
            'sale_unit'          => ['ctn'],
            'subTotal1'          => 13200,
            'subTotal2'          => 13200,
        ])->assertStatus(422);

        // Selling exact 1.4 ctn (1*6 + 4 = 10 pcs) succeeds
        $this->postJson('/sale/ajax/post', [
            'branch_id'          => $this->branch->id,
            'partyType'          => 'cash',
            'customer_id'        => $this->customer->id,
            'product_id'         => [$this->cartonProduct->id],
            'sales_qty'          => ['1.4'],
            'retail_price'       => [7200],
            'discount_percentage'=> [0],
            'discount_amount'    => [0],
            'sales_amount'       => [12000],
            'warehouse_id'       => [$this->whA->id],
            'sale_unit'          => ['ctn'],
            'subTotal1'          => 12000,
            'subTotal2'          => 12000,
        ])->assertOk()->assertJson(['ok' => true]);

        $this->assertEqualsWithDelta(0.0, (float) WarehouseStock::where('product_id', $this->cartonProduct->id)->where('warehouse_id', $this->whA->id)->value('quantity'), 0.01);
    }

    public function test_direct_sale_store_blocks_shortage_even_with_force_sale_flag(): void
    {
        $this->seedProductStock($this->product, 2, 0);

        $this->post('/sales/store', [
            'branch_id'          => $this->branch->id,
            'partyType'          => 'cash',
            'customer_id'        => $this->customer->id,
            'force_sale'         => 1,
            'product_id'         => [$this->product->id],
            'sales_qty'          => [5],
            'retail_price'       => [5000],
            'sales_amount'       => [25000],
            'warehouse_id'       => ['branch_' . $this->branch->id],
            'sale_unit'          => ['pcs'],
            'subTotal1'          => 25000,
            'subTotal2'          => 25000,
        ])->assertRedirect()->assertSessionHas('error');

        $this->assertSame(0, Sale::count());
        $this->assertSame(0, (int) $this->branch->fresh()->invoice_counter);
        $this->assertEqualsWithDelta(2.0, (float) WarehouseStock::where('product_id', $this->product->id)->whereNull('warehouse_id')->value('quantity'), 0.01);
        $this->assertEqualsWithDelta(2.0, (float) Stock::where('product_id', $this->product->id)->value('qty'), 0.01);
    }

    public function test_booking_mainstore_post_blocks_shortage_and_picks_warehouse_with_stock(): void
    {
        $this->seedProductStock($this->product, 0, 5); // 0 in Shop, 5 in WH-A

        // Booking requesting 3 -> succeeds from WH-A
        $bookingOk = ProductBooking::create([
            'branch_id'   => $this->branch->id,
            'invoice_no'  => 'BINV-0001',
            'party_type'  => 'cash',
            'customer_id' => $this->customer->id,
            'sub_total1'  => 15000,
            'sub_total2'  => 15000,
            'quantity'    => 3,
        ]);
        ProductBookingItem::create([
            'booking_id'   => $bookingOk->id,
            'branch_id'    => $this->branch->id,
            'product_id'   => $this->product->id,
            'sales_qty'    => 3,
            'retail_price' => 5000,
            'amount'       => 15000,
        ]);

        $this->postJson('/sale/ajax/post-mainstore', [
            'booking_id' => $bookingOk->id,
            'partyType'  => 'cash',
        ])->assertOk()->assertJson(['ok' => true]);

        $this->assertEqualsWithDelta(2.0, (float) WarehouseStock::where('product_id', $this->product->id)->where('warehouse_id', $this->whA->id)->value('quantity'), 0.01);
        $this->assertSame(0, (int) WarehouseStock::where('product_id', $this->product->id)->whereNull('warehouse_id')->count());

        // Second booking for 4 when only 2 remain in WH-A (even with force_sale = 1) -> MUST block
        $bookingFail = ProductBooking::create([
            'branch_id'   => $this->branch->id,
            'invoice_no'  => 'BINV-0002',
            'party_type'  => 'cash',
            'customer_id' => $this->customer->id,
            'sub_total1'  => 20000,
            'sub_total2'  => 20000,
            'quantity'    => 4,
        ]);
        ProductBookingItem::create([
            'booking_id'   => $bookingFail->id,
            'branch_id'    => $this->branch->id,
            'product_id'   => $this->product->id,
            'sales_qty'    => 4,
            'retail_price' => 5000,
            'amount'       => 20000,
        ]);

        $this->postJson('/sale/ajax/post-mainstore', [
            'booking_id' => $bookingFail->id,
            'partyType'  => 'cash',
            'force_sale' => 1,
        ])->assertStatus(422)->assertJson(['ok' => false]);

        $this->assertSame(0, (int) $bookingFail->fresh()->is_posted);
        $this->assertEqualsWithDelta(2.0, (float) WarehouseStock::where('product_id', $this->product->id)->where('warehouse_id', $this->whA->id)->value('quantity'), 0.01);
    }

    public function test_partial_delivery_and_booking_deliver_store_block_over_delivery(): void
    {
        $this->seedProductStock($this->product, 0, 3);

        $booking = ProductBooking::create([
            'branch_id'   => $this->branch->id,
            'invoice_no'  => 'BINV-0010',
            'party_type'  => 'cash',
            'customer_id' => $this->customer->id,
            'sub_total1'  => 25000,
            'sub_total2'  => 25000,
            'quantity'    => 5,
        ]);
        $bItem = ProductBookingItem::create([
            'booking_id'   => $booking->id,
            'branch_id'    => $this->branch->id,
            'warehouse_id' => $this->whA->id,
            'product_id'   => $this->product->id,
            'sales_qty'    => 5,
            'retail_price' => 5000,
            'amount'       => 25000,
        ]);

        // ajaxPostPartialDelivery with dispatch_qty = 4 when stock is 3 -> MUST block
        $this->postJson('/sale/ajax/post-partial', [
            'booking_id'   => $booking->id,
            'warehouse_id' => 'warehouse_' . $this->whA->id,
            'dispatch_qty' => [$this->product->id => 4],
        ])->assertStatus(422)->assertJson(['ok' => false]);
        $this->assertEqualsWithDelta(3.0, (float) WarehouseStock::where('product_id', $this->product->id)->where('warehouse_id', $this->whA->id)->value('quantity'), 0.01);

        // ProductBookingController::deliverStore with deliver_qty = 4 when stock is 3 -> MUST block
        $this->post("/bookings/{$booking->id}/deliver", [
            'deliver_qty'  => [$bItem->id => 4],
            'warehouse_id' => [$bItem->id => $this->whA->id],
        ])->assertRedirect()->assertSessionHas('error');
        $this->assertEqualsWithDelta(3.0, (float) WarehouseStock::where('product_id', $this->product->id)->where('warehouse_id', $this->whA->id)->value('quantity'), 0.01);

        // Valid deliverStore for 3 succeeds and leaves WH-A at 0
        $this->post("/bookings/{$booking->id}/deliver", [
            'deliver_qty'  => [$bItem->id => 3],
            'warehouse_id' => [$bItem->id => $this->whA->id],
        ])->assertRedirect()->assertSessionHas('success');
        $this->assertEqualsWithDelta(0.0, (float) WarehouseStock::where('product_id', $this->product->id)->where('warehouse_id', $this->whA->id)->value('quantity'), 0.01);
    }

    public function test_sale_update_blocks_increasing_qty_past_net_stock_and_allows_valid_edit(): void
    {
        $this->seedProductStock($this->product, 0, 5);

        $this->postJson('/sale/ajax/post', [
            'branch_id'          => $this->branch->id,
            'partyType'          => 'cash',
            'customer_id'        => $this->customer->id,
            'product_id'         => [$this->product->id],
            'sales_qty'          => [3],
            'retail_price'       => [5000],
            'discount_percentage'=> [0],
            'discount_amount'    => [0],
            'sales_amount'       => [15000],
            'warehouse_id'       => [$this->whA->id],
            'sale_unit'          => ['pcs'],
            'subTotal1'          => 15000,
            'subTotal2'          => 15000,
        ])->assertOk();

        $sale = Sale::firstOrFail();
        $this->assertEqualsWithDelta(2.0, (float) WarehouseStock::where('product_id', $this->product->id)->where('warehouse_id', $this->whA->id)->value('quantity'), 0.01);

        // Edit qty from 3 -> 6 (net stock after restore is 5 < 6) -> MUST block and rollback cleanly
        $this->putJson("/sales/{$sale->id}", [
            'branch_id'          => $this->branch->id,
            'partyType'          => 'cash',
            'customer_id'        => $this->customer->id,
            'product_id'         => [$this->product->id],
            'sales_qty'          => [6],
            'retail_price'       => [5000],
            'discount_percentage'=> [0],
            'discount_amount'    => [0],
            'sales_amount'       => [30000],
            'warehouse_id'       => ['warehouse_' . $this->whA->id],
            'sale_unit'          => ['pcs'],
            'subTotal1'          => 30000,
            'subTotal2'          => 30000,
        ])->assertStatus(422)->assertJson(['ok' => false]);

        $this->assertEqualsWithDelta(2.0, (float) WarehouseStock::where('product_id', $this->product->id)->where('warehouse_id', $this->whA->id)->value('quantity'), 0.01);
        $this->assertEqualsWithDelta(3.0, (float) SaleItem::where('sale_id', $sale->id)->value('sales_qty'), 0.01);

        // Edit qty from 3 -> 5 (exact net stock = 5) -> SUCCEEDS and sets WH-A to 0
        $this->putJson("/sales/{$sale->id}", [
            'branch_id'          => $this->branch->id,
            'partyType'          => 'cash',
            'customer_id'        => $this->customer->id,
            'product_id'         => [$this->product->id],
            'sales_qty'          => [5],
            'retail_price'       => [5000],
            'discount_percentage'=> [0],
            'discount_amount'    => [0],
            'sales_amount'       => [25000],
            'warehouse_id'       => ['warehouse_' . $this->whA->id],
            'sale_unit'          => ['pcs'],
            'subTotal1'          => 25000,
            'subTotal2'          => 25000,
        ])->assertOk()->assertJson(['ok' => true]);

        $this->assertEqualsWithDelta(0.0, (float) WarehouseStock::where('product_id', $this->product->id)->where('warehouse_id', $this->whA->id)->value('quantity'), 0.01);
    }

    public function test_warehouse_selection_posting_service_and_selection_service_block_negative_stock(): void
    {
        $this->seedProductStock($this->product, 0, 1);

        $sale = Sale::create([
            'branch_id'   => $this->branch->id,
            'invoice_no'  => 'INV-0099',
            'party_type'  => 'cash',
            'customer_id' => $this->customer->id,
            'sub_total1'  => 15000,
            'sub_total2'  => 15000,
            'total_net'   => 15000,
        ]);
        SaleItem::create([
            'invoice_no'   => 'INV-0099',
            'branch_id'    => $this->branch->id,
            'sale_id'      => $sale->id,
            'warehouse_id' => $this->whA->id,
            'product_id'   => $this->product->id,
            'sales_qty'    => 3,
            'retail_price' => 5000,
            'amount'       => 15000,
        ]);

        // 1. processWarehouseSelection with delivery_qty = 3 and force_sale = 1 when stock = 1 -> blocked 422
        $this->postJson("/sale/warehouse-select/{$sale->id}", [
            'delivery_method'      => 'warehouse',
            'delivery_location_id' => $this->whA->id,
            'force_sale'           => 1,
            'delivery_qty'         => [$this->product->id => 3],
        ])->assertStatus(422)->assertJson(['ok' => false]);

        // 2. SalePostingService::processForSale when qty (3) > available (1) -> returns ok: false and does not deduct
        SalePosting::create([
            'sale_id'     => $sale->id,
            'product_id'  => $this->product->id,
            'source_type' => 'warehouse',
            'source_id'   => $this->whA->id,
            'qty'         => 3,
            'status'      => 'pending',
        ]);
        $postRes = SalePostingService::processForSale($sale->id);
        $this->assertFalse($postRes['ok']);
        $this->assertEqualsWithDelta(1.0, (float) WarehouseStock::where('product_id', $this->product->id)->where('warehouse_id', $this->whA->id)->value('quantity'), 0.01);

        // 3. WarehouseSelectionService increase past available (1 < 3) -> throws InsufficientStockException
        $this->expectException(InsufficientStockException::class);
        (new WarehouseSelectionService())->processWarehouseSelections($sale->id, $this->customer->id, [
            $this->product->id => [
                'action'     => 'increase',
                'qty_needed' => 3,
                'selections' => [[
                    'warehouse_id'   => $this->whA->id,
                    'warehouse_name' => $this->whA->warehouse_name,
                    'quantity'       => 3,
                ]],
            ],
        ]);
    }

    public function test_purchase_return_and_existing_negative_legacy_rows_cannot_go_negative(): void
    {
        $this->seedProductStock($this->product, 0, 1);

        $purchase = Purchase::create([
            'branch_id'    => $this->branch->id,
            'warehouse_id' => $this->whA->id,
            'vendor_id'    => $this->vendor->id,
            'invoice_no'   => 'P-INV-001',
            'net_amount'   => 20000,
        ]);
        PurchaseItem::create([
            'purchase_id' => $purchase->id,
            'product_id'  => $this->product->id,
            'qty'         => 5,
            'price'       => 4000,
            'line_total'  => 20000,
        ]);

        // Only 1 remains in WH-A (4 were already sold), trying to return 2 to vendor MUST fail
        $this->post('/purchase/return/store', [
            'vendor_id'     => $this->vendor->id,
            'purchase_id'   => $purchase->id,
            'warehouse_id'  => $this->whA->id,
            'return_date'   => date('Y-m-d'),
            'return_reason' => 'Return test',
            'product_id'    => [$this->product->id],
            'qty'           => [2],
            'price'         => [4000],
            'unit'          => ['Piece'],
        ])->assertRedirect()->assertSessionHas('error');
        $this->assertEqualsWithDelta(1.0, (float) WarehouseStock::where('product_id', $this->product->id)->where('warehouse_id', $this->whA->id)->value('quantity'), 0.01);

        // Existing negative legacy row (-1) MUST stay blocked and never become -2
        WarehouseStock::where('product_id', $this->product->id)->where('warehouse_id', $this->whA->id)->update(['quantity' => -1]);
        Stock::where('product_id', $this->product->id)->where('branch_id', $this->branch->id)->update(['qty' => -1]);

        $this->postJson('/sale/ajax/post', [
            'branch_id'          => $this->branch->id,
            'partyType'          => 'cash',
            'customer_id'        => $this->customer->id,
            'product_id'         => [$this->product->id],
            'sales_qty'          => [1],
            'retail_price'       => [5000],
            'discount_percentage'=> [0],
            'discount_amount'    => [0],
            'sales_amount'       => [5000],
            'warehouse_id'       => [$this->whA->id],
            'sale_unit'          => ['pcs'],
            'subTotal1'          => 5000,
            'subTotal2'          => 5000,
        ])->assertStatus(422)->assertJson(['ok' => false]);
        $this->assertEqualsWithDelta(-1.0, (float) WarehouseStock::where('product_id', $this->product->id)->where('warehouse_id', $this->whA->id)->value('quantity'), 0.01);
    }
}
