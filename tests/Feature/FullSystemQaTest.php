<?php

namespace Tests\Feature;

use App\Http\Controllers\AccountsHeadController;
use App\Models\Account;
use App\Models\AccountHead;
use App\Models\AccountLedgerEntry;
use App\Models\Branch;
use App\Models\Brand;
use App\Models\Category;
use App\Models\Complaint;
use App\Models\ComplaintReplacement;
use App\Models\Customer;
use App\Models\CustomerLedger;
use App\Models\DamagedStock;
use App\Models\DamagedStockTransfer;
use App\Models\ExpenseVoucher;
use App\Models\InwardGatepass;
use App\Models\JournalVoucher;
use App\Models\PaymentVoucher;
use App\Models\Product;
use App\Models\ProductBooking;
use App\Models\Purchase;
use App\Models\PurchaseOrder;
use App\Models\ReceiptsVoucher;
use App\Models\Sale;
use App\Models\SalesOfficer;
use App\Models\SalesReturn;
use App\Models\Stock;
use App\Models\StockRequest;
use App\Models\StockTransfer;
use App\Models\Subcategory;
use App\Models\Unit;
use App\Models\User;
use App\Models\Vendor;
use App\Models\VendorLedger;
use App\Models\Warehouse;
use App\Models\WarehouseStock;
use App\Models\Zone;
use Illuminate\Support\Facades\DB;
use Spatie\Permission\Models\Role;
use Tests\TestCase;

class FullSystemQaTest extends TestCase
{
    protected static bool $dbInitialized = false;
    protected static array $ids = [];

    protected User $admin;

    protected function setUp(): void
    {
        parent::setUp();

        if (DB::connection()->getDatabaseName() !== 'binsult1_aminsons_test') {
            $this->fail('Refusing to run QA suite outside isolated binsult1_aminsons_test database.');
        }

        app()[\Spatie\Permission\PermissionRegistrar::class]->forgetCachedPermissions();

        if (!self::$dbInitialized) {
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

            $this->admin = User::create([
                'name'     => 'QA Super Admin',
                'email'    => 'qa-admin@test.local',
                'password' => bcrypt('password'),
            ]);

            Role::firstOrCreate(['name' => 'super admin', 'guard_name' => 'web']);
            $this->admin->assignRole('super admin');

            self::$ids = [];
            self::$dbInitialized = true;
        } else {
            $this->admin = User::where('email', 'qa-admin@test.local')->firstOrFail();
        }

        $this->actingAs($this->admin);
    }

    public function test_01_master_setup_branches_warehouses_taxonomy_zones_and_sales_officers(): void
    {
        $this->post('/branch', [
            'name'    => 'Main Head Branch',
            'address' => 'Karachi Main Road',
            'number'  => '03001234567',
            'email'   => 'main@test.local',
            'status'  => 'active',
        ])->assertOk()->assertJsonFragment(['reload' => true]);

        $this->post('/branch', [
            'name'    => 'Lahore Sub Branch',
            'address' => 'Lahore Mall Road',
            'number'  => '03007654321',
            'email'   => 'lahore@test.local',
            'status'  => 'active',
        ])->assertOk()->assertJsonFragment(['reload' => true]);

        $branchA = Branch::where('name', 'Main Head Branch')->firstOrFail();
        $branchB = Branch::where('name', 'Lahore Sub Branch')->firstOrFail();

        $this->admin->branch_id = $branchA->id;
        $this->admin->save();

        $this->post('/warehouse/store', [
            'warehouse_name' => 'WH-Karachi-1',
            'location'       => 'S.I.T.E',
            'remarks'        => 'Primary WH',
            'branch_id'      => [$branchA->id],
        ])->assertRedirect();

        $this->post('/warehouse/store', [
            'warehouse_name' => 'WH-Lahore-1',
            'location'       => 'Kot Lakhpat',
            'remarks'        => 'Branch B WH',
            'branch_id'      => [$branchB->id],
        ])->assertRedirect();

        $whA = Warehouse::where('warehouse_name', 'WH-Karachi-1')->firstOrFail();
        $whB = Warehouse::where('warehouse_name', 'WH-Lahore-1')->firstOrFail();

        $this->post('/category/stote', ['name' => 'Inverter AC'])->assertOk();
        $category = Category::where('name', 'Inverter AC')->firstOrFail();

        $this->post('/subcategory/stote', [
            'name'        => '1.5 Ton Split',
            'category_id' => $category->id,
        ])->assertStatus(200);
        $subCategory = Subcategory::where('name', '1.5 Ton Split')->firstOrFail();

        $this->post('/Brand/stote', ['name' => 'BinSultan Pro'])->assertOk();
        $brand = Brand::where('name', 'BinSultan Pro')->firstOrFail();

        $this->post('/Unit/stote', ['name' => 'Piece'])->assertOk();
        $unit = Unit::where('name', 'Piece')->firstOrFail();

        $this->post('/zones/store', ['zone' => 'Zone South'])->assertOk()->assertJsonFragment(['status' => 'success']);
        $zone = Zone::where('zone', 'Zone South')->firstOrFail();

        $this->post('/sales-officers/store', [
            'branch_id' => $branchA->id,
            'name'      => 'Ali Salesman',
            'mobile'    => '03111111111',
            'email'     => 'ali.so@test.local',
            'address'   => 'Karachi',
        ])->assertRedirect();
        $salesman = SalesOfficer::where('name', 'Ali Salesman')->firstOrFail();

        $this->get('/branch')->assertOk();
        $this->get('/warehouse')->assertOk();
        $this->get('/category')->assertOk();
        $this->get('/subcategory')->assertOk();
        $this->get('/Brand')->assertOk();
        $this->get('/Unit')->assertOk();
        $this->get('/zone')->assertOk();
        $this->get('/sales-officers')->assertOk();

        self::$ids = array_merge(self::$ids, [
            'branchA'  => $branchA->id,
            'branchB'  => $branchB->id,
            'whA'      => $whA->id,
            'whB'      => $whB->id,
            'category' => $category->id,
            'subCat'   => $subCategory->id,
            'brand'    => $brand->id,
            'unit'     => $unit->id,
            'zone'     => $zone->id,
            'zoneName' => $zone->zone,
            'salesman' => $salesman->id,
        ]);
    }

    public function test_02_chart_of_accounts_heads_accounts_and_opening_ledgers(): void
    {
        $branchA = self::$ids['branchA'];
        $branchB = self::$ids['branchB'];

        $this->post('/coa/head', ['name' => 'Cash'])->assertRedirect();
        $this->post('/coa/head', ['name' => 'Bank'])->assertRedirect();
        $this->post('/coa/head', ['name' => 'Expence'])->assertRedirect();

        $cashHead = AccountHead::where('name', 'Cash')->firstOrFail();
        $bankHead = AccountHead::where('name', 'Bank')->firstOrFail();
        $expHead  = AccountHead::where('name', 'Expence')->firstOrFail();

        $this->post('/coa/account', [
            'branch_id'       => $branchA,
            'head_id'         => $cashHead->id,
            'title'           => 'Cash in Hand Main',
            'type'            => 'Debit',
            'opening_balance' => 1000000,
            'status'          => 'on',
        ])->assertRedirect();

        $this->post('/coa/account', [
            'branch_id'       => $branchA,
            'head_id'         => $bankHead->id,
            'title'           => 'Meezan Bank Main',
            'type'            => 'Debit',
            'opening_balance' => 500000,
            'status'          => 'on',
        ])->assertRedirect();

        $this->post('/coa/account', [
            'branch_id'       => $branchA,
            'head_id'         => $expHead->id,
            'title'           => 'Office Utilities Exp',
            'type'            => 'Debit',
            'opening_balance' => 0,
            'status'          => 'on',
        ])->assertRedirect();

        $this->post('/coa/account', [
            'branch_id'       => $branchB,
            'head_id'         => $cashHead->id,
            'title'           => 'Cash in Hand Lahore',
            'type'            => 'Debit',
            'opening_balance' => 300000,
            'status'          => 'on',
        ])->assertRedirect();

        $cashAccA = Account::where('title', 'Cash in Hand Main')->firstOrFail();
        $bankAccA = Account::where('title', 'Meezan Bank Main')->firstOrFail();
        $expAccA  = Account::where('title', 'Office Utilities Exp')->firstOrFail();
        $cashAccB = Account::where('title', 'Cash in Hand Lahore')->firstOrFail();

        $this->get('/view_all')->assertOk();
        $this->get("/branch-accounts/{$branchA}")->assertOk();
        $this->get("/account-ledger/{$cashAccA->id}")->assertOk();
        $this->assertEqualsWithDelta(1000000.0, AccountLedgerEntry::getClosingBalance($cashAccA->id), 0.01);
        $this->assertEqualsWithDelta(500000.0, AccountLedgerEntry::getClosingBalance($bankAccA->id), 0.01);
        $this->assertEqualsWithDelta(300000.0, AccountLedgerEntry::getClosingBalance($cashAccB->id), 0.01);

        self::$ids = array_merge(self::$ids, [
            'cashHead' => $cashHead->id,
            'bankHead' => $bankHead->id,
            'expHead'  => $expHead->id,
            'cashAccA' => $cashAccA->id,
            'bankAccA' => $bankAccA->id,
            'expAccA'  => $expAccA->id,
            'cashAccB' => $cashAccB->id,
        ]);
    }

    public function test_03_product_creation_phase1_phase2_opening_stock_and_update(): void
    {
        $branchA = self::$ids['branchA'];
        $whA     = self::$ids['whA'];

        $this->post('/store-product', [
            'phase'           => 'phase1',
            'branch_id'       => $branchA,
            'product_name'    => 'QA Inverter AC 1.5T',
            'item_name_urdu'  => 'QA AC',
            'model'           => 'BS-AC-150',
            'category_id'     => self::$ids['category'],
            'sub_category_id' => self::$ids['subCat'],
            'brand_id'        => self::$ids['brand'],
            'unit'            => self::$ids['unit'],
            'packing_type'    => 'Standard',
        ])->assertRedirect();

        $product = Product::where('item_name', 'QA Inverter AC 1.5T')->firstOrFail();
        $this->assertSame('profile_only', $product->completion_status);

        // Configure Phase 2 Opening Stock: 20 qty total (15 in WH-A, 5 in Shop)
        $allocJson = json_encode([
            ['location_type' => 'warehouse', 'warehouse_id' => $whA, 'quantity' => 15],
            ['location_type' => 'shop', 'warehouse_id' => null, 'quantity' => 5],
        ]);

        $this->postJson('/opening-stocks/store', [
            'branch_id'  => $branchA,
            'stock_date' => date('Y-m-d'),
            'rows'       => [[
                'product_id'      => $product->id,
                'opening_qty'     => 20,
                'alert_qty'       => 3,
                'wholesale_price' => 120000,
                'retail_price'    => 145000,
                'allocation_data' => $allocJson,
            ]],
        ])->assertStatus(200);

        $product->refresh();
        $this->assertSame('complete', $product->completion_status);
        $this->assertEqualsWithDelta(120000.0, (float) $product->wholesale_price, 0.01);
        $this->assertEqualsWithDelta(145000.0, (float) $product->price, 0.01);
        $this->assertEqualsWithDelta(20.0, (float) Stock::where('product_id', $product->id)->where('branch_id', $branchA)->value('qty'), 0.01);
        $this->assertEqualsWithDelta(15.0, (float) WarehouseStock::where('product_id', $product->id)->where('branch_id', $branchA)->where('warehouse_id', $whA)->value('quantity'), 0.01);
        $this->assertEqualsWithDelta(5.0, (float) WarehouseStock::where('product_id', $product->id)->where('branch_id', $branchA)->whereNull('warehouse_id')->value('quantity'), 0.01);

        // Product Edit / Update route check (PUT /product/update/{id})
        self::$ids['product'] = $product->id;

        $this->put("/product/update/{$product->id}", [
            'branch_id'       => $branchA,
            'product_name'    => 'QA Inverter AC 1.5T Updated',
            'model'           => 'BS-AC-150',
            'category_id'     => self::$ids['category'],
            'sub_category_id' => self::$ids['subCat'],
            'brand_id'        => self::$ids['brand'],
            'unit'            => self::$ids['unit'],
            'packing_type'    => 'Standard',
            'wholesale_price' => 120000,
            'price'           => 145000,
            'alert_quantity'  => 3,
        ])->assertRedirect();
        $this->assertSame('QA Inverter AC 1.5T Updated', $product->fresh()->item_name);

        $this->get('/Product')->assertOk();
        $this->get('/opening-stocks')->assertOk();
        $this->get("/productview/{$product->id}")->assertOk();
        $this->get("/products/{$product->id}/edit")->assertOk();
        $this->get("/products/{$product->id}/location-stock")->assertOk();
    }

    public function test_04_parties_vendors_customers_and_direct_payments(): void
    {
        $branchA = self::$ids['branchA'];

        $this->post('/vendor/store', [
            'branch_id'       => $branchA,
            'name'            => 'QA Main Vendor',
            'phone'           => '03211111111',
            'address'         => 'Industrial Area',
            'opening_balance' => 50000,
        ])->assertRedirect();
        $vendor = Vendor::where('name', 'QA Main Vendor')->firstOrFail();

        $this->post('/customers/store', [
            'branch_id'       => $branchA,
            'customer_name'   => 'QA Credit Customer',
            'mobile'          => '03331111111',
            'zone'            => self::$ids['zoneName'],
            'opening_balance' => 25000,
            'customer_type'   => 'Main Customer',
            'credit_limit'    => 2000000,
        ])->assertRedirect();
        $customer = Customer::where('customer_name', 'QA Credit Customer')->firstOrFail();

        $this->post('/vendor/payments', [
            'vendor_id'       => $vendor->id,
            'payment_date'    => date('Y-m-d'),
            'amount'          => 10000,
            'adjustment_type' => 'minus',
            'payment_method'  => 'Cash',
            'note'            => 'Vendor advance settlement',
        ])->assertRedirect();
        $this->assertEqualsWithDelta(40000.0, (float) VendorLedger::where('vendor_id', $vendor->id)->latest('id')->value('closing_balance'), 0.01);

        $this->post('/customer/payments', [
            'customer_id'     => $customer->id,
            'payment_date'    => date('Y-m-d'),
            'amount'          => 5000,
            'adjustment_type' => 'minus',
            'payment_method'  => 'Cash',
            'note'            => 'Customer initial payment',
        ])->assertRedirect();
        $this->assertEqualsWithDelta(20000.0, (float) CustomerLedger::where('customer_id', $customer->id)->latest('id')->value('closing_balance'), 0.01);

        $this->get('/vendorlist')->assertOk();
        $this->get('/vendors/ledger')->assertOk();
        $this->get('/customers')->assertOk();
        $this->get('/customers/ledger')->assertOk();

        self::$ids['vendor']   = $vendor->id;
        self::$ids['customer'] = $customer->id;
    }

    public function test_05_purchase_cycle_po_bill_gatepass_installment_pay_and_return(): void
    {
        $branchA  = self::$ids['branchA'];
        $whA      = self::$ids['whA'];
        $vendor   = Vendor::findOrFail(self::$ids['vendor']);
        $product  = Product::findOrFail(self::$ids['product']);
        $cashAccA = self::$ids['cashAccA'];
        $bankAccA = self::$ids['bankAccA'];

        // PO: 10 units @ 120,000
        $this->post('/purchase-orders/store', [
            'branch_id'     => $branchA,
            'warehouse_id'  => $whA,
            'vendor_id'     => $vendor->id,
            'order_date'    => date('Y-m-d'),
            'expected_date' => date('Y-m-d'),
            'note'          => 'QA PO #1',
            'items'         => [[
                'product_id' => $product->id,
                'total_qty'  => 10,
                'price'      => 120000,
            ]],
        ])->assertRedirect();
        $po = PurchaseOrder::firstOrFail();
        $this->get('/purchase-orders')->assertOk();
        $this->get("/purchase-orders/{$po->id}")->assertOk();

        // Purchase Bill: 10 units @ 120,000 = 1,200,000, pay_now = 400,000 from Cash A
        $this->post('/Purchase/stote', [
            'branch_id'          => $branchA,
            'warehouse_id'       => $whA,
            'vendor_id'          => $vendor->id,
            'purchase_date'      => date('Y-m-d'),
            'product_id'         => [$product->id],
            'qty'                => [10],
            'price'              => [120000],
            'unit'               => ['Piece'],
            'item_discount'      => [0],
            'line_warehouse_id'  => [$whA],
            'payment_type'       => 'pay_now',
            'payment_account_id' => [$cashAccA],
            'payment_amount'     => [400000],
        ])->assertRedirect();

        $purchase = Purchase::firstOrFail();
        $this->assertEqualsWithDelta(1200000.0, (float) $purchase->net_amount, 0.01);
        $this->assertEqualsWithDelta(400000.0, (float) $purchase->paid_amount, 0.01);
        $this->assertEqualsWithDelta(800000.0, (float) $purchase->due_amount, 0.01);
        $this->assertEqualsWithDelta(600000.0, AccountLedgerEntry::getClosingBalance($cashAccA), 0.01);
        $this->assertEqualsWithDelta(840000.0, (float) VendorLedger::where('vendor_id', $vendor->id)->latest('id')->value('closing_balance'), 0.01);

        // Inward Gatepass against Purchase: 10 units into WH-A -> stock 20 -> 30, WH-A 15 -> 25
        $this->post('/InwardGatepass/store', [
            'branch_id'     => $branchA,
            'warehouse_id'  => $whA,
            'vendor_id'     => $vendor->id,
            'purchase_id'   => $purchase->id,
            'gatepass_date' => date('Y-m-d'),
            'items'         => [[
                'product_id'   => $product->id,
                'received_qty' => 10,
                'unit_price'   => 120000,
                'line_total'   => 1200000,
            ]],
        ])->assertRedirect();

        $gatepass = InwardGatepass::firstOrFail();
        $this->assertEqualsWithDelta(30.0, (float) Stock::where('product_id', $product->id)->where('branch_id', $branchA)->value('qty'), 0.01);
        $this->assertEqualsWithDelta(25.0, (float) WarehouseStock::where('product_id', $product->id)->where('warehouse_id', $whA)->value('quantity'), 0.01);

        // Pay additional 200,000 on Purchase from Bank A -> Bank A 300k, Purchase due 600k, Vendor 640k
        $this->post("/purchase/{$purchase->id}/pay", [
            'account_id' => $bankAccA,
            'amount'     => 200000,
            'date'       => date('Y-m-d'),
            'note'       => 'Bank installment',
        ])->assertRedirect();

        $purchase->refresh();
        $this->assertEqualsWithDelta(600000.0, (float) $purchase->due_amount, 0.01);
        $this->assertEqualsWithDelta(300000.0, AccountLedgerEntry::getClosingBalance($bankAccA), 0.01);
        $this->assertEqualsWithDelta(640000.0, (float) VendorLedger::where('vendor_id', $vendor->id)->latest('id')->value('closing_balance'), 0.01);

        // Purchase Return: 2 units from WH-A -> Stock 30 -> 28, WH-A 25 -> 23, Vendor 640k - 240k = 400k
        $this->post('/purchase/return/store', [
            'vendor_id'     => $vendor->id,
            'purchase_id'   => $purchase->id,
            'warehouse_id'  => $whA,
            'return_date'   => date('Y-m-d'),
            'return_reason' => 'Cosmetic dent',
            'product_id'    => [$product->id],
            'qty'           => [2],
            'price'         => [120000],
            'unit'          => ['Piece'],
        ])->assertRedirect();

        $this->assertEqualsWithDelta(28.0, (float) Stock::where('product_id', $product->id)->where('branch_id', $branchA)->value('qty'), 0.01);
        $this->assertEqualsWithDelta(23.0, (float) WarehouseStock::where('product_id', $product->id)->where('warehouse_id', $whA)->value('quantity'), 0.01);
        $this->assertEqualsWithDelta(400000.0, (float) VendorLedger::where('vendor_id', $vendor->id)->latest('id')->value('closing_balance'), 0.01);

        $this->get('/Purchase')->assertOk();
        $this->get('/purchase/return')->assertOk();
        $this->get("/purchase/{$purchase->id}/invoice")->assertOk();
        $this->get('/InwardGatepass')->assertOk();
        $this->get("/InwardGatepass/{$gatepass->id}")->assertOk();

        self::$ids['purchase'] = $purchase->id;
    }

    public function test_06a_credit_sale_and_receipt_post_checks_customer_ledger_bug(): void
    {
        $branchA  = self::$ids['branchA'];
        $whA      = self::$ids['whA'];
        $customer = Customer::findOrFail(self::$ids['customer']);
        $salesman = self::$ids['salesman'];
        $product  = Product::findOrFail(self::$ids['product']);
        $bankAccA = self::$ids['bankAccA'];

        // Credit Sale: 5 units @ 145,000 = 725,000 from WH-A + partial receipt 225,000 into Bank A
        $this->post('/sales/store', [
            'branch_id'          => $branchA,
            'partyType'          => 'credit',
            'customer_id'        => $customer->id,
            'salesman_id'        => $salesman,
            'product_id'         => [$product->id],
            'sales_qty'          => [5],
            'retail_price'       => [145000],
            'discount_percentage'=> [0],
            'discount_amount'    => [0],
            'sales_amount'       => [725000],
            'warehouse_id'       => [$whA],
            'sale_unit'          => ['Piece'],
            'subTotal1'          => 725000,
            'subTotal2'          => 725000,
            'discountPercent'    => 0,
            'discountAmount'     => 0,
            'additional_discount'=> 0,
            'extra_charges'      => 0,
            'previousBalance'    => 20000,
            'totalBalance'       => 520000,
            'receipt_account_id' => [$bankAccA],
            'receipt_amount'     => [225000],
        ])->assertRedirect();

        $sale = Sale::firstOrFail();
        self::$ids['sale'] = $sale->id;

        // Stock: 28 - 5 = 23 (WH-A: 23 - 5 = 18); Bank A: 300k + 225k = 525k
        $this->assertEqualsWithDelta(23.0, (float) Stock::where('product_id', $product->id)->where('branch_id', $branchA)->value('qty'), 0.01);
        $this->assertEqualsWithDelta(18.0, (float) WarehouseStock::where('product_id', $product->id)->where('warehouse_id', $whA)->value('quantity'), 0.01);
        $this->assertEqualsWithDelta(525000.0, AccountLedgerEntry::getClosingBalance($bankAccA), 0.01);

        $this->get('/sale')->assertOk();
        $this->get("/sale/invoice/{$sale->id}")->assertOk();

        // Expected customer closing = 20,000 + 725,000 - 225,000 = 520,000
        // NOTE: This specifically tests whether SaleController::store double-counted the sale in CustomerLedger!
        $actualClosing = (float) CustomerLedger::where('customer_id', $customer->id)->latest('id')->value('closing_balance');
        $this->assertEqualsWithDelta(520000.0, $actualClosing, 0.01, 'BUG DETECTED: SaleController::store double-counted sale amount in CustomerLedger via getCustomerOpeningBalance()!');
    }

    public function test_06b_direct_sale_return_and_cash_refund(): void
    {
        $branchA  = self::$ids['branchA'];
        $whA      = self::$ids['whA'];
        $customer = Customer::findOrFail(self::$ids['customer']);
        $brand    = Brand::findOrFail(self::$ids['brand']);
        $product  = Product::findOrFail(self::$ids['product']);
        $cashAccA = self::$ids['cashAccA'];

        // Direct Sale Return (Cash refund 1 unit @ 145,000 into WH-A from Cash A)
        $this->post('/direct-sale-return/store', [
            'branch_id'           => $branchA,
            'warehouse_id'        => $whA,
            'customer_id'         => $customer->id,
            'refund_type'         => 'cash',
            'cash_refund_amount'  => 145000,
            'refund_account_id'   => [$cashAccA],
            'refund_amount'       => [145000],
            'product_id'          => [$product->id],
            'product_name'        => [$product->item_name],
            'product_code'        => [$product->item_code],
            'uom'                 => [$brand->name],
            'unit'                => ['Piece'],
            'price'               => [145000],
            'item_disc'           => [0],
            'qty'                 => [1],
            'total'               => [145000],
            'total_net'           => 145000,
            'reference'           => 'DSR-QA-001',
        ])->assertRedirect();

        // Stock: 23 + 1 = 24; WH-A: 18 + 1 = 19; Cash A: 600k - 145k = 455k
        $this->assertEqualsWithDelta(24.0, (float) Stock::where('product_id', $product->id)->where('branch_id', $branchA)->value('qty'), 0.01);
        $this->assertEqualsWithDelta(19.0, (float) WarehouseStock::where('product_id', $product->id)->where('warehouse_id', $whA)->value('quantity'), 0.01);
        $this->assertEqualsWithDelta(455000.0, AccountLedgerEntry::getClosingBalance($cashAccA), 0.01);

        $this->get('/sale-returns')->assertOk();
    }

    public function test_06c_product_booking_lifecycle_without_stock_deduction(): void
    {
        $customer = Customer::findOrFail(self::$ids['customer']);
        $brand    = Brand::findOrFail(self::$ids['brand']);
        $product  = Product::findOrFail(self::$ids['product']);
        $branchA  = self::$ids['branchA'];

        $stockBefore = (float) Stock::where('product_id', $product->id)->where('branch_id', $branchA)->value('qty');

        $this->post('/bookings/store', [
            'customer'           => $customer->id,
            'salesman_id'        => self::$ids['salesman'],
            'reference'          => 'BK-QA-001',
            'product_id'         => [$product->id],
            'item_code'          => [$product->item_code],
            'uom'                => [$brand->name],
            'unit'               => ['Piece'],
            'price'              => [145000],
            'item_disc'          => [0],
            'qty'                => [2],
            'total'              => [290000],
            'total_subtotal'     => 290000,
            'total_extra_cost'   => 0,
            'total_net'          => 290000,
        ])->assertRedirect()->assertSessionHas('success');

        $booking = ProductBooking::firstOrFail();
        $this->assertEqualsWithDelta($stockBefore, (float) Stock::where('product_id', $product->id)->where('branch_id', $branchA)->value('qty'), 0.01);

        $this->get('/bookings')->assertOk();
        $this->get("/bookings/{$booking->id}")->assertOk();
    }

    public function test_06d_modern_booking_ajax_save_and_secondary_views(): void
    {
        $customer = Customer::findOrFail(self::$ids['customer']);
        $product  = Product::findOrFail(self::$ids['product']);
        $branchA  = self::$ids['branchA'];
        $whA      = self::$ids['whA'];
        $purchase = self::$ids['purchase'];
        $sale     = self::$ids['sale'];

        $stockBefore = (float) Stock::where('product_id', $product->id)->where('branch_id', $branchA)->value('qty');

        // Modern Booking Save endpoint (/sale/ajax/save) creates BINV-xxxx without deducting stock
        $this->postJson('/sale/ajax/save', [
            'branch_id'          => $branchA,
            'partyType'          => 'credit',
            'customer_id'        => $customer->id,
            'salesman_id'        => self::$ids['salesman'],
            'product_id'         => [$product->id],
            'sales_qty'          => [2],
            'retail_price'       => [145000],
            'discount_percentage'=> [0],
            'discount_amount'    => [0],
            'sales_amount'       => [290000],
            'warehouse_id'       => [$whA],
            'subTotal1'          => 290000,
            'subTotal2'          => 290000,
        ])->assertOk();

        $booking = ProductBooking::where('invoice_no', 'like', 'BINV-%')->firstOrFail();
        $this->assertEqualsWithDelta($stockBefore, (float) Stock::where('product_id', $product->id)->where('branch_id', $branchA)->value('qty'), 0.01);

        $this->get('/bookings')->assertOk();
        $this->get("/booking/invoice/{$booking->id}")->assertOk();
        $this->get('/add/LocalPurchase')->assertOk();
        $this->get("/purchase/{$purchase}/edit")->assertOk();
        $this->get("/sales/{$sale}/return")->assertOk();
        $this->get('/assembly/summary')->assertOk();
        $this->get('/assembly-report')->assertOk();
        $this->get('/parts-adjust')->assertOk();
    }

    public function test_07_stock_transfers_and_inter_branch_requests_and_vouchers(): void
    {
        $branchA  = self::$ids['branchA'];
        $branchB  = self::$ids['branchB'];
        $whA      = self::$ids['whA'];
        $whB      = self::$ids['whB'];
        $product  = Product::findOrFail(self::$ids['product']);
        $cashAccA = self::$ids['cashAccA'];
        $cashAccB = self::$ids['cashAccB'];

        $whABefore   = (float) WarehouseStock::where('product_id', $product->id)->where('warehouse_id', $whA)->value('quantity');
        $shopABefore = (float) WarehouseStock::where('product_id', $product->id)->whereNull('warehouse_id')->where('branch_id', $branchA)->value('quantity');
        $whBBefore   = (float) (WarehouseStock::where('product_id', $product->id)->where('warehouse_id', $whB)->value('quantity') ?? 0);
        $cashABefore = AccountLedgerEntry::getClosingBalance($cashAccA);
        $cashBBefore = AccountLedgerEntry::getClosingBalance($cashAccB);

        // Intra-branch transfer: Move 4 units from WH-A -> Shop A
        $this->post('/stock_transfers', [
            'branch_id'     => $branchA,
            'to_shop'       => 1,
            'product_id'    => [$product->id],
            'quantity'      => [4],
            'from_location' => ['warehouse_' . $whA],
            'remarks'       => 'Move to Showroom',
        ])->assertRedirect();

        $this->assertEqualsWithDelta($whABefore - 4.0, (float) WarehouseStock::where('product_id', $product->id)->where('warehouse_id', $whA)->value('quantity'), 0.01);
        $this->assertEqualsWithDelta($shopABefore + 4.0, (float) WarehouseStock::where('product_id', $product->id)->whereNull('warehouse_id')->where('branch_id', $branchA)->value('quantity'), 0.01);

        // Inter-Branch Stock Request: Branch B requests 3 units from Branch A, Branch A approves WH-A -> WH-B
        $this->post('/inter-branch/stock-requests', [
            'from_branch_id' => $branchB,
            'to_branch_id'   => $branchA,
            'product_id'     => [$product->id],
            'quantity'       => [3],
            'remarks'        => 'Need stock in Lahore',
        ])->assertRedirect();

        $sr = StockRequest::firstOrFail();
        $srItem = $sr->items()->firstOrFail();

        $this->post("/inter-branch/stock-requests/{$sr->id}/approve", [
            'item_id'                  => [$srItem->id],
            'approved_qty'             => [3],
            'warehouse_id'             => [$whA],
            'destination_warehouse_id' => [$whB],
        ])->assertRedirect();

        $this->assertSame('approved', $sr->fresh()->status);
        $this->assertEqualsWithDelta($whABefore - 7.0, (float) WarehouseStock::where('product_id', $product->id)->where('warehouse_id', $whA)->value('quantity'), 0.01);
        $this->assertEqualsWithDelta($whBBefore + 3.0, (float) WarehouseStock::where('product_id', $product->id)->where('warehouse_id', $whB)->value('quantity'), 0.01);

        // Inter-Branch Payment Voucher: Branch B pays 50,000 to Branch A Cash
        $this->post('/inter-branch/vouchers/payment', [
            'from_branch_id'  => $branchB,
            'to_branch_id'    => $branchA,
            'from_account_id' => $cashAccB,
            'to_account_id'   => $cashAccA,
            'amount'          => 50000,
            'remarks'         => 'Inter-branch settlement',
        ])->assertRedirect();

        $this->assertEqualsWithDelta($cashBBefore - 50000.0, AccountLedgerEntry::getClosingBalance($cashAccB), 0.01);
        $this->assertEqualsWithDelta($cashABefore + 50000.0, AccountLedgerEntry::getClosingBalance($cashAccA), 0.01);

        $this->get('/stock_transfers')->assertOk();
        $this->get('/inter-branch/stock-requests')->assertOk();
        $this->get('/inter-branch/vouchers')->assertOk();
        $this->get('/branch-ledger')->assertOk();
    }

    public function test_08a_payment_voucher_and_vendor_ledger_after_purchase_return(): void
    {
        $branchA      = self::$ids['branchA'];
        $cashHead     = self::$ids['cashHead'];
        $cashAccA     = self::$ids['cashAccA'];
        $vendor       = self::$ids['vendor'];
        $cashBefore   = AccountLedgerEntry::getClosingBalance($cashAccA);
        $vendorBefore = (float) VendorLedger::where('vendor_id', $vendor)->latest('id')->value('closing_balance');

        // Payment Voucher: Pay Vendor 50,000 from Cash A
        $this->post('/Payment/vochers/stote', [
            'receipt_date'     => date('Y-m-d'),
            'branch_id'        => $branchA,
            'narration_id'     => [''],
            'narration_text'   => ['QA Vendor Payment'],
            'reference_no'     => ['PV-REF-1'],
            'row_account_head' => [$cashHead],
            'row_account_id'   => [$cashAccA],
            'amount'           => [50000],
            'party_type'       => ['vendor'],
            'party_id'         => [$vendor],
            'party_amount'     => [50000],
            'total_amount'     => 50000,
        ])->assertSessionHas('success');
        $this->assertEqualsWithDelta($cashBefore - 50000.0, AccountLedgerEntry::getClosingBalance($cashAccA), 0.01);
        $this->assertEqualsWithDelta($vendorBefore - 50000.0, (float) VendorLedger::where('vendor_id', $vendor)->latest('id')->value('closing_balance'), 0.01);
    }

    public function test_08b_receipt_expense_and_journal_vouchers(): void
    {
        $branchA  = self::$ids['branchA'];
        $cashHead = self::$ids['cashHead'];
        $bankHead = self::$ids['bankHead'];
        $expHead  = self::$ids['expHead'];
        $cashAccA = self::$ids['cashAccA'];
        $bankAccA = self::$ids['bankAccA'];
        $expAccA  = self::$ids['expAccA'];
        $vendor   = self::$ids['vendor'];
        $customer = self::$ids['customer'];

        $cashBefore = AccountLedgerEntry::getClosingBalance($cashAccA);
        $bankBefore = AccountLedgerEntry::getClosingBalance($bankAccA);
        $expBefore  = AccountLedgerEntry::getClosingBalance($expAccA);

        // Receipt Voucher: Receive 70,000 from Customer into Bank A
        $this->post('/recepit/vochers/stote', [
            'receipt_date'     => date('Y-m-d'),
            'branch_id'        => $branchA,
            'narration_id'     => [''],
            'narration_text'   => ['QA Customer Receipt'],
            'reference_no'     => ['RV-REF-1'],
            'row_account_head' => [$bankHead],
            'row_account_id'   => [$bankAccA],
            'amount'           => [70000],
            'party_type'       => ['customer'],
            'party_id'         => [$customer],
            'party_amount'     => [70000],
            'total_amount'     => 70000,
        ])->assertSessionHas('success');
        $this->assertEqualsWithDelta($bankBefore + 70000.0, AccountLedgerEntry::getClosingBalance($bankAccA), 0.01);

        // Expense Voucher: Pay 5,000 utility bill from Cash A
        $this->post('/expense/vochers/stote', [
            'entry_date'       => date('Y-m-d'),
            'branch_id'        => $branchA,
            'narration_id'     => [''],
            'narration_text'   => ['Electricity Bill'],
            'row_account_head' => [$expHead],
            'row_account_id'   => [$expAccA],
            'amount'           => [5000],
            'party_type'       => [(string) $cashHead],
            'party_id'         => [$cashAccA],
            'party_amount'     => [5000],
            'total_amount'     => 5000,
        ])->assertSessionHas('success');
        $this->assertEqualsWithDelta($cashBefore - 5000.0, AccountLedgerEntry::getClosingBalance($cashAccA), 0.01);
        $this->assertEqualsWithDelta($expBefore + 5000.0, AccountLedgerEntry::getClosingBalance($expAccA), 0.01);

        // Journal Voucher: 10,000 Vendor Debit / Customer Credit
        $this->post('/journal-vouchers/store', [
            'voucher_date'      => date('Y-m-d'),
            'branch_id'         => $branchA,
            'debit_party_type'  => 'vendor',
            'debit_party_id'    => $vendor,
            'credit_party_type' => 'customer',
            'credit_party_id'   => $customer,
            'amount'            => 10000,
            'remarks'           => 'Contra adjustment',
        ])->assertRedirect();

        $this->get('/Payment-vochers')->assertOk();
        $this->get('/all-Payment-vochers')->assertOk();
        $this->get('/recepit-vochers')->assertOk();
        $this->get('/all-recepit-vochers')->assertOk();
        $this->get('/expense-vochers')->assertOk();
        $this->get('/all-expense-vochers')->assertOk();
        $this->get('/journal-vouchers')->assertOk();
    }

    public function test_09_complaints_home_service_repair_replacement_and_damaged_stock(): void
    {
        $branchA  = self::$ids['branchA'];
        $whA      = self::$ids['whA'];
        $customer = Customer::findOrFail(self::$ids['customer']);
        $product  = Product::findOrFail(self::$ids['product']);

        // Complaint #1: Home Service + Repair resolution
        $this->post('/complaints/store', [
            'scenario_type'     => 'home_service',
            'branch_id'         => $branchA,
            'customer_id'       => $customer->id,
            'customer_name'     => $customer->customer_name,
            'customer_mobile'   => $customer->mobile,
            'product_id'        => $product->id,
            'product_name'      => $product->item_name,
            'product_model'     => $product->model,
            'issue_description' => 'Compressor tripping after 10 mins',
            'complaint_date'    => date('Y-m-d'),
            'technician_name'   => 'Ustad Imran',
            'visit_date'        => date('Y-m-d'),
            'visiting_charges'  => 1500,
        ])->assertRedirect();

        $complaint = Complaint::firstOrFail();
        $this->assertSame('in_progress', $complaint->status);

        $this->post("/complaints/{$complaint->id}/resolve-repair", [
            'repair_action'    => 'repaired',
            'resolution_notes' => 'Replaced capacitor & tested OK',
            'repair_price'     => 2500,
        ])->assertRedirect();
        $this->assertSame('resolved', $complaint->fresh()->status);

        // Complaint #2: Walk-in replacement + collect damaged item
        $this->post('/complaints/store', [
            'scenario_type'     => 'walk_in',
            'branch_id'         => $branchA,
            'customer_id'       => $customer->id,
            'customer_name'     => $customer->customer_name,
            'product_id'        => $product->id,
            'product_name'      => $product->item_name,
            'issue_description' => 'Burnt PCB beyond repair',
            'complaint_date'    => date('Y-m-d'),
        ])->assertRedirect();

        $complaint2 = Complaint::where('id', '!=', $complaint->id)->firstOrFail();

        $shopBefore = (float) WarehouseStock::where('product_id', $product->id)->whereNull('warehouse_id')->where('branch_id', $branchA)->value('quantity');

        $this->post('/complaints/replacements', [
            'complaint_id'                 => $complaint2->id,
            'issued_product_id'            => $product->id,
            'quantity'                     => 1,
            'source_location'              => 'shop_0',
            'collect_damaged'              => 1,
            'collected_damaged_product_id' => $product->id,
            'damaged_qty'                  => 1,
        ])->assertRedirect();

        // Shop stock reduced by 1
        $this->assertEqualsWithDelta($shopBefore - 1.0, (float) WarehouseStock::where('product_id', $product->id)->whereNull('warehouse_id')->where('branch_id', $branchA)->value('quantity'), 0.01);

        // Damaged Stock retained in shop -> transfer to WH-A
        $damaged = DamagedStock::where('product_id', $product->id)->where('branch_id', $branchA)->whereNull('warehouse_id')->firstOrFail();
        $this->assertEqualsWithDelta(1.0, (float) $damaged->quantity, 0.01);

        $this->post('/complaints/damaged-stock/transfer', [
            'damaged_stock_id' => $damaged->id,
            'to_warehouse_id'  => $whA,
            'transfer_qty'     => 1,
            'remarks'          => 'Moved to WH-A quarantine bay',
        ])->assertRedirect();

        $this->assertEqualsWithDelta(0.0, (float) $damaged->fresh()->quantity, 0.01);
        $this->assertEqualsWithDelta(1.0, (float) DamagedStock::where('product_id', $product->id)->where('warehouse_id', $whA)->value('quantity'), 0.01);

        $this->get('/complaints')->assertOk();
        $this->get("/complaints/{$complaint->id}")->assertOk();
        $this->get("/complaints/{$complaint->id}/print-slip")->assertOk();
        $this->get('/complaints/damaged-stock')->assertOk();
    }

    public function test_10_reports_trial_balance_income_statement_balance_sheet_find_and_audit(): void
    {
        $branchA  = self::$ids['branchA'];
        $product  = self::$ids['product'];
        $customer = self::$ids['customer'];
        $vendor   = self::$ids['vendor'];
        $today    = date('Y-m-d');

        // Dashboard, Find & Report Blade views
        $this->get('/')->assertOk();
        $this->get('/find')->assertOk();
        $this->get('/find/search?q=QA')->assertOk();
        $this->get('/report/item-stock')->assertOk();
        $this->get('/report/product-ledger')->assertOk();
        $this->get('/reports/onhand')->assertOk();
        $this->get('/report/purchase')->assertOk();
        $this->get('/report/sale')->assertOk();
        $this->get('/report/customer-ledger')->assertOk();
        $this->get('/report/vendor-ledger-new')->assertOk();
        $this->get('/report/trial-balance')->assertOk();
        $this->get('/report/income-statement')->assertOk();
        $this->get('/report/balance-sheet')->assertOk();
        $this->get('/report/receivable')->assertOk();
        $this->get('/report/payable')->assertOk();

        // AJAX / JSON Report Fetches
        $this->postJson('/report/item-stock-fetch', ['branch_id' => $branchA, 'product_id' => $product])->assertOk();
        $this->postJson('/report/product-ledger/fetch', [
            'product_id' => $product,
            'branch_id'  => $branchA,
            'start_date' => $today,
            'end_date'   => $today,
        ])->assertOk();
        $this->postJson('/report/purchase/fetch', ['branch_id' => $branchA, 'start_date' => $today, 'end_date' => $today])->assertOk();
        $this->getJson("/report/sale/fetch?branch_id={$branchA}&start_date={$today}&end_date={$today}", ['X-Requested-With' => 'XMLHttpRequest'])->assertOk();
        $this->getJson("/report/customer-ledger/fetch?customer_id={$customer}&start_date={$today}&end_date={$today}")->assertOk();
        $this->getJson("/report/vendor-ledger/fetch-new?vendor_id={$vendor}&branch_id={$branchA}&start_date={$today}&end_date={$today}")->assertOk();
        $this->getJson("/report/receivable/fetch?branch_id={$branchA}")->assertOk();
        $this->getJson("/report/payable/fetch?branch_id={$branchA}")->assertOk();

        $tbRes = $this->getJson("/report/trial-balance/fetch?branch_id={$branchA}&date_from={$today}&date_to={$today}")->assertOk()->json();
        $this->assertArrayHasKey('rows', $tbRes);
        $this->assertTrue((bool) ($tbRes['is_balanced'] ?? false), 'Trial Balance must be balanced');
        $this->assertEqualsWithDelta((float) ($tbRes['grand_debit'] ?? 0), (float) ($tbRes['grand_credit'] ?? -1), 0.01);

        $isRes = $this->getJson("/report/income-statement/fetch?branch_id={$branchA}&date_from={$today}&date_to={$today}")->assertOk()->json();
        $this->assertNotEmpty($isRes);
        $this->assertEqualsWithDelta(725000.0, (float) ($isRes['gross_sales'] ?? 0), 0.01);
        $this->assertEqualsWithDelta(240000.0, (float) ($isRes['purchase_returns'] ?? 0), 0.01);

        $bsRes = $this->getJson("/report/balance-sheet/fetch?branch_id={$branchA}&as_of_date={$today}")->assertOk()->json();
        $this->assertNotEmpty($bsRes);
        $this->assertTrue((bool) ($bsRes['is_balanced'] ?? false), 'Balance Sheet must be balanced');
        $this->assertEqualsWithDelta((float) ($bsRes['total_assets'] ?? 0), (float) ($bsRes['total_liabilities_equity'] ?? -1), 0.01);

        // Final Accounting & Ledger Consistency Checks across the whole system
        $this->assertSame(0, AccountLedgerEntry::where('description', 'like', '%Reversal%')->count());
        $this->artisan('ledger:clean-duplicates')->assertExitCode(0);
    }
}
