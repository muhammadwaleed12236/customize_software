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
use App\Models\Stock;
use App\Models\Warehouse;
use App\Models\WarehouseStock;
use App\Models\AccountHead;
use App\Models\Account;
use App\Models\AccountLedgerEntry;
use App\Models\Purchase;
use App\Models\PurchaseItem;
use App\Models\PurchaseReturn;
use App\Models\PaymentVoucher;
use App\Models\VendorLedger;
use App\Models\InwardGatepass;
use Illuminate\Foundation\Testing\DatabaseTransactions;
use Illuminate\Support\Facades\DB;
use Spatie\Permission\Models\Permission;
use Spatie\Permission\Models\Role;

class PurchaseVoidTest extends TestCase
{
    use DatabaseTransactions;

    protected User $user;
    protected Branch $branch;
    protected Warehouse $warehouse;
    protected Vendor $vendor;
    protected Product $product;
    protected Account $account;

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

        foreach (['purchase.view', 'purchase.create', 'purchase.edit', 'purchase.delete'] as $perm) {
            Permission::findOrCreate($perm, 'web');
        }
        $role = Role::findOrCreate('super admin', 'web');
        $role->givePermissionTo(['purchase.view', 'purchase.create', 'purchase.edit', 'purchase.delete']);
        if (!$this->user->hasRole('super admin')) {
            $this->user->assignRole($role);
        }

        $this->warehouse = Warehouse::first() ?? Warehouse::forceCreate([
            'warehouse_name' => 'Main Store',
        ]);

        $this->vendor = Vendor::forceCreate([
            'name' => 'Void Test Vendor',
            'branch_id' => $this->branch->id,
            'opening_balance' => 1000,
        ]);

        $cat = Category::first() ?? Category::forceCreate(['name' => 'Fan']);
        $sub = Subcategory::first() ?? Subcategory::forceCreate(['category_id' => $cat->id, 'name' => 'Ceiling Fan']);
        $brand = Brand::first() ?? Brand::forceCreate(['name' => 'Pak Fans']);
        $unit = Unit::first() ?? Unit::forceCreate(['name' => 'PIECES']);

        $this->product = Product::forceCreate([
            'creater_id' => $this->user->id,
            'branch_id' => $this->branch->id,
            'category_id' => $cat->id,
            'sub_category_id' => $sub->id,
            'brand_id' => $brand->id,
            'unit_id' => $unit->id,
            'item_code' => 'VOID-P-' . rand(1000, 9999),
            'item_name' => 'Void Test Fan',
            'model' => 'V-100',
            'price' => 5000,
            'wholesale_price' => 4500,
        ]);

        $head = AccountHead::first() ?? AccountHead::forceCreate(['name' => 'Cash & Bank']);
        $this->account = Account::forceCreate([
            'head_id' => $head->id,
            'branch_id' => $this->branch->id,
            'title' => 'Void Test Cash Account',
            'account_code' => 'VTC-' . rand(100, 999),
            'type' => 'Debit',
            'opening_balance' => 50000,
            'status' => 1,
        ]);
    }

    public function test_purchase_list_renders_void_option_with_warning_modal()
    {
        $purchase = Purchase::forceCreate([
            'branch_id' => $this->branch->id,
            'vendor_id' => $this->vendor->id,
            'invoice_no' => 'P-INV-UI-' . rand(100, 999),
            'purchase_date' => now()->format('Y-m-d'),
            'purchase_type' => 'local',
            'subtotal' => 5000,
            'net_amount' => 5000,
            'paid_amount' => 0,
            'due_amount' => 5000,
            'status_purchase' => 'Received',
        ]);

        $response = $this->actingAs($this->user)->get(route('Purchase.home'));
        $response->assertStatus(200);
        $response->assertSee('Voided Invoices', false);
        $response->assertSee(route('purchase.voided'), false);
        $response->assertSee('Void Invoice', false);
        $response->assertSee('btn-void-purchase', false);
        $response->assertSee(route('purchase.void', $purchase->id), false);
        $response->assertSee('Void Purchase Invoice?', false);
        $response->assertSee('OK, Void Invoice', false);
    }

    public function test_void_purchase_reverses_stock_vendor_ledger_payment_voucher_and_account_balance()
    {
        // Initial stock = 5 pcs
        Stock::forceCreate([
            'branch_id' => $this->branch->id,
            'product_id' => $this->product->id,
            'qty' => 5,
        ]);
        WarehouseStock::forceCreate([
            'branch_id' => $this->branch->id,
            'warehouse_id' => $this->warehouse->id,
            'product_id' => $this->product->id,
            'quantity' => 5,
            'price' => 5000,
        ]);

        // Initial vendor ledger balance = 1000
        VendorLedger::forceCreate([
            'vendor_id' => $this->vendor->id,
            'branch_id' => $this->branch->id,
            'transaction_type' => 'opening',
            'transaction_date' => now()->subDay()->format('Y-m-d'),
            'description' => 'Opening Balance',
            'opening_balance' => 1000,
            'previous_balance' => 1000,
            'closing_balance' => 1000,
        ]);

        // Create a Local Purchase (+10 pcs = 15 pcs, Net = 20,000, Paid = 5,000, Due = 15,000)
        $resp = $this->actingAs($this->user)->post(route('purchase.storeLocal'), [
            '_vendor_mode' => 'registered',
            'branch_id' => $this->branch->id,
            'vendor_id' => $this->vendor->id,
            'purchase_to' => 'warehouse',
            'warehouse_id' => $this->warehouse->id,
            'purchase_date' => now()->format('Y-m-d'),
            'product_id' => [$this->product->id],
            'unit' => ['pcs'],
            'qty' => [10],
            'price' => [2000],
            'item_discount' => [0],
            'discount' => 0,
            'extra_cost' => 0,
            'payment_type' => 'pay_now',
            'payment_account_id' => [$this->account->id],
            'payment_amount' => [5000],
        ]);
        $resp->assertSessionHasNoErrors();
        $resp->assertRedirect(route('Purchase.home'));

        $purchase = Purchase::where('vendor_id', $this->vendor->id)->latest('id')->firstOrFail();

        // Confirm side effects were applied
        $this->assertEquals(15, (float) Stock::where('product_id', $this->product->id)->where('branch_id', $this->branch->id)->value('qty'));
        $this->assertEquals(15, (float) WarehouseStock::where('product_id', $this->product->id)->where('warehouse_id', $this->warehouse->id)->value('quantity'));
        $this->assertTrue(PaymentVoucher::where('reference_no', 'like', '%' . $purchase->invoice_no . '%')->exists());
        $this->assertEquals(45000, (float) AccountLedgerEntry::where('account_id', $this->account->id)->orderByDesc('id')->value('running_balance'));

        // Now VOID the purchase invoice via POST /purchase/{id}/void
        $voidResp = $this->actingAs($this->user)->postJson(route('purchase.void', $purchase->id));
        $voidResp->assertStatus(200)->assertJson(['success' => true]);

        // Assert purchase is soft-deleted while items are preserved for Voided Reference view
        $this->assertSoftDeleted('purchases', ['id' => $purchase->id]);
        $this->assertNull(Purchase::find($purchase->id));
        $this->assertDatabaseHas('purchase_items', ['purchase_id' => $purchase->id]);

        // Assert Voided Invoices list & reference detail view render the voided invoice
        $voidedList = $this->actingAs($this->user)->get(route('purchase.voided'));
        $voidedList->assertStatus(200);
        $voidedList->assertSee($purchase->invoice_no, false);
        $voidedList->assertSee(route('purchase.voided.show', $purchase->id), false);

        $voidedShow = $this->actingAs($this->user)->get(route('purchase.voided.show', $purchase->id));
        $voidedShow->assertStatus(200);
        $voidedShow->assertSee('VOIDED PURCHASE INVOICE (REFERENCE ONLY)', false);
        $voidedShow->assertSee($this->product->item_name, false);
        $voidedShow->assertSee('20,000.00', false);

        // Even for legacy voided invoices whose purchase_items were deleted earlier, stock_movements fallback shows the items
        PurchaseItem::where('purchase_id', $purchase->id)->delete();
        $voidedFallback = $this->actingAs($this->user)->get(route('purchase.voided.show', $purchase->id));
        $voidedFallback->assertStatus(200);
        $voidedFallback->assertSee($this->product->item_name, false);
        $voidedFallback->assertSee('From Stock Log', false);

        // Assert stock is back to original 5 pcs
        $this->assertEquals(5, (float) Stock::where('product_id', $this->product->id)->where('branch_id', $this->branch->id)->value('qty'));
        $this->assertEquals(5, (float) WarehouseStock::where('product_id', $this->product->id)->where('warehouse_id', $this->warehouse->id)->value('quantity'));

        // Assert PaymentVoucher & its AccountLedgerEntry are deleted, restoring account balance to 50000
        $this->assertFalse(PaymentVoucher::where('reference_no', 'like', '%' . $purchase->invoice_no . '%')->exists());
        $this->assertEquals(0, AccountLedgerEntry::where('account_id', $this->account->id)->where('voucher_type', 'payment')->count());
        $this->assertEquals(50000, (float) AccountLedgerEntry::where('account_id', $this->account->id)->orderByDesc('id')->value('running_balance'));

        // Assert VendorLedger entries for this purchase are soft-deleted & closing balance is back to 1000
        $this->assertEquals(0, VendorLedger::where('reference_id', $purchase->id)->count());
        $this->assertEquals(1000, (float) VendorLedger::where('vendor_id', $this->vendor->id)->orderByDesc('id')->value('closing_balance'));
    }

    public function test_void_purchase_unlinks_gatepass_and_blocks_if_return_exists()
    {
        $purchase = Purchase::forceCreate([
            'branch_id' => $this->branch->id,
            'vendor_id' => $this->vendor->id,
            'invoice_no' => 'P-INV-GP-' . rand(100, 999),
            'purchase_date' => now()->format('Y-m-d'),
            'purchase_type' => 'company',
            'subtotal' => 4000,
            'net_amount' => 4000,
            'paid_amount' => 0,
            'due_amount' => 4000,
            'status_purchase' => 'Received',
        ]);

        $gp = InwardGatepass::forceCreate([
            'branch_id' => $this->branch->id,
            'vendor_id' => $this->vendor->id,
            'warehouse_id' => $this->warehouse->id,
            'purchase_id' => $purchase->id,
            'gatepass_no' => 'GP-TEST-' . rand(100, 999),
            'gatepass_date' => now()->format('Y-m-d'),
            'status' => 'linked',
        ]);

        // If a PurchaseReturn exists, void must be blocked with 422
        PurchaseReturn::forceCreate([
            'purchase_id' => $purchase->id,
            'vendor_id' => $this->vendor->id,
            'warehouse_id' => $this->warehouse->id,
            'return_invoice' => 'PR-TEST-1',
            'return_date' => now()->format('Y-m-d'),
            'net_amount' => 1000,
        ]);

        $blocked = $this->actingAs($this->user)->postJson(route('purchase.void', $purchase->id));
        $blocked->assertStatus(422)->assertJson(['success' => false]);

        // Remove the return, then voiding succeeds and unlinks the gatepass back to pending
        PurchaseReturn::where('purchase_id', $purchase->id)->delete();

        $ok = $this->actingAs($this->user)->postJson(route('purchase.void', $purchase->id));
        $ok->assertStatus(200)->assertJson(['success' => true]);

        $gp->refresh();
        $this->assertNull($gp->purchase_id);
        $this->assertEquals('pending', $gp->status);
    }

    public function test_void_purchase_only_reverses_elements_that_were_actually_created()
    {
        // Pre-existing stock = 5 pcs (must NOT be touched if purchase never added stock)
        Stock::forceCreate([
            'branch_id' => $this->branch->id,
            'product_id' => $this->product->id,
            'qty' => 5,
        ]);
        WarehouseStock::forceCreate([
            'branch_id' => $this->branch->id,
            'warehouse_id' => $this->warehouse->id,
            'product_id' => $this->product->id,
            'quantity' => 5,
            'price' => 5000,
        ]);

        // Unpaid company purchase with NO stock movement, NO payment voucher, NO gatepass, NO PO
        $purchase = Purchase::forceCreate([
            'branch_id' => $this->branch->id,
            'vendor_id' => $this->vendor->id,
            'warehouse_id' => $this->warehouse->id,
            'invoice_no' => 'P-INV-PEND-' . rand(100, 999),
            'purchase_date' => now()->format('Y-m-d'),
            'purchase_type' => 'company',
            'subtotal' => 8000,
            'net_amount' => 8000,
            'paid_amount' => 0,
            'due_amount' => 8000,
            'status_purchase' => 'Pending',
        ]);

        PurchaseItem::forceCreate([
            'purchase_id' => $purchase->id,
            'product_id' => $this->product->id,
            'warehouse_id' => $this->warehouse->id,
            'unit' => 'pcs',
            'price' => 4000,
            'qty' => 2,
            'line_total' => 8000,
        ]);

        // Unrelated vendor opening entry (even if reference_id happened to match) must NOT be deleted
        $openingLedger = VendorLedger::forceCreate([
            'vendor_id' => $this->vendor->id,
            'branch_id' => $this->branch->id,
            'transaction_type' => 'opening',
            'reference_id' => $purchase->id,
            'transaction_date' => now()->subDay()->format('Y-m-d'),
            'description' => 'Unrelated Opening Entry',
            'opening_balance' => 1000,
            'previous_balance' => 1000,
            'closing_balance' => 1000,
        ]);

        $resp = $this->actingAs($this->user)->postJson(route('purchase.void', $purchase->id));
        $resp->assertStatus(200)->assertJson(['success' => true]);

        // Stock must remain untouched at 5 pcs (never subtracted)
        $this->assertEquals(5, (float) Stock::where('product_id', $this->product->id)->where('branch_id', $this->branch->id)->value('qty'));
        $this->assertEquals(5, (float) WarehouseStock::where('product_id', $this->product->id)->where('warehouse_id', $this->warehouse->id)->value('quantity'));
        $this->assertDatabaseMissing('stock_movements', ['ref_type' => 'PURCHASE_VOID', 'ref_id' => $purchase->id]);

        // Unrelated vendor opening ledger entry must remain intact
        $this->assertNotNull(VendorLedger::find($openingLedger->id));
    }
}
