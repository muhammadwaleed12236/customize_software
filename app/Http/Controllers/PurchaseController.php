<?php

namespace App\Http\Controllers;

use App\Models\Account;
use App\Models\Branch;
use App\Models\Customer;
use App\Models\InwardGatepass;
use App\Models\PaymentVoucher;
use App\Models\Product;
use App\Models\Purchase;
use App\Models\VendorLedger;
use App\Models\PurchaseItem;
use App\Models\Stock;
use App\Models\Vendor;
use App\Models\Warehouse;
use App\Models\WarehouseStock;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Log;
use App\Http\Controllers\Concerns\BranchScope;

class PurchaseController extends Controller
{
    use BranchScope;
    public function getPartyList(Request $request)
    {
        $type = strtolower($request->query('type', 'Main Customer'));
        // echo $type;
        // dd();
        if ($type === 'customer') {

            $customers = Customer::with(['ledgers' => function ($q) {
                $q->latest();   // last inserted ledger
            }])
                ->where('customer_type', 'Main Customer')
                ->get()
                ->map(function ($customer) {

                    $ledger = $customer->ledgers->first(); // latest ledger

                    // Agar ledger exist karta hai
                    if ($ledger) {
                        $closing = $ledger->closing_balance;
                    } else {
                        // Agar ledger hi nahi bana
                        $closing = $customer->opening_balance ?? 0;
                    }

                    return [
                        'id'              => $customer->id,
                        'text'            => $customer->customer_name,
                        'closing_balance' => $closing,
                    ];
                });

            return response()->json($customers);
        } elseif ($type === 'walkin') {
            $walkins = Customer::where('customer_type', 'Walking Customer')
                ->select('id', 'customer_name as text')
                ->get();
            return response()->json($walkins);
        }

        return response()->json([]);
    }
    /** 
     * ✅ UPDATE stocks (BRANCH-LEVEL SUMMARY)
     * stocks table is AGGREGATE - only tracks (product_id, branch_id) without warehouse detail
     * This is the branch-level total quantity across all warehouses
     */
    private function updateBranchStock(int $productId, float $qtyDelta, int $branchId): void
    {
        $affected = DB::table('stocks')
            ->where('product_id', $productId)
            ->where('branch_id', $branchId)
            ->update([
                'qty'        => DB::raw('qty + ' . ($qtyDelta + 0)),
                'updated_at' => now(),
            ]);

        if ($affected === 0) {
            DB::table('stocks')->insert([
                'product_id'   => $productId,
                'branch_id'    => $branchId,
                'qty'          => $qtyDelta,
                'reserved_qty' => 0,
                'created_at'   => now(),
                'updated_at'   => now(),
            ]);
        }
    }



    /**
     * ✅ ADD PURCHASE STOCK - Update inventory when purchase is created
     * Increases both warehouse_stocks (warehouse-level) and stocks (branch-level)
     * Used when: Creating a purchase (inbound stock movement)
     * 
     * Flow:
     * 1. Update warehouse_stocks: (product_id, branch_id, warehouse_id) += qty
     * 2. Update stocks (branch-level): (product_id, branch_id) += qty
     */
    private function addPurchaseStock(int $productId, float $qty, int $branchId, int $warehouseId, ?int $variantId = null): void
    {
        try {
            // ✅ STEP 1: UPDATE warehouse_stocks (WAREHOUSE-LEVEL DETAIL)
            // Each warehouse tracks its own inventory
            $warehouseStock = WarehouseStock::lockForUpdate()
                ->where('product_id', $productId)
                ->where('branch_id', $branchId)
                ->where('warehouse_id', $warehouseId)
                ->when($variantId, function($q) use ($variantId) {
                    $q->where('variant_id', $variantId);
                }, function($q) {
                    $q->whereNull('variant_id');
                })
                ->first();

            if ($warehouseStock) {
                // Entry exists - add to existing quantity
                $warehouseStock->quantity += $qty;
                $warehouseStock->save();
                
                Log::info('✅ Added to warehouse_stocks', [
                    'product_id' => $productId,
                    'variant_id' => $variantId,
                    'branch_id' => $branchId,
                    'warehouse_id' => $warehouseId,
                    'qty_added' => $qty,
                    'new_qty' => $warehouseStock->quantity,
                ]);
            } else {
                // Entry doesn't exist - create new one
                WarehouseStock::create([
                    'product_id' => $productId,
                    'variant_id' => $variantId,
                    'branch_id' => $branchId,
                    'warehouse_id' => $warehouseId,
                    'quantity' => $qty,
                    'remarks' => 'Created via Purchase'
                ]);
                
                Log::info('✅ Created warehouse_stocks entry', [
                    'product_id' => $productId,
                    'branch_id' => $branchId,
                    'warehouse_id' => $warehouseId,
                    'qty' => $qty,
                ]);
            }

            // ✅ STEP 2: UPDATE stocks (BRANCH-LEVEL SUMMARY)
            // stocks table is aggregate: only (product_id, branch_id), no warehouse_id
            // Sums all warehouse quantities for the branch
            $this->updateBranchStock($productId, $qty, $branchId);

        } catch (\Exception $e) {
            Log::error('❌ Failed to add purchase stock', [
                'product_id' => $productId,
                'qty' => $qty,
                'branch_id' => $branchId,
                'warehouse_id' => $warehouseId,
                'error' => $e->getMessage(),
            ]);
            throw $e;
        }
    }

    public function index()
    {
        // ✅ ERP STANDARD: Branch-based filtering
        // Super admin sees all purchases, regular users see only their branch
        $user = Auth::user();
        $isSuperAdmin = $user->hasRole('super admin');
        
        // Get allowed branches for this user
        $allowedBranches = $this->allowedBranches('purchase');
        
        // Build purchase query
        $query = Purchase::with(['branch', 'warehouse', 'vendor', 'items.warehouse']);  // ✅ Added: eager load warehouse for each item
        
        // Apply branch filter unless super admin
        if (!$isSuperAdmin) {
            if (!empty($allowedBranches)) {
                $query->whereIn('branch_id', $allowedBranches);
            } else {
                $query->where('branch_id', 0);
            }
        }
        
        // ✅ Ordered DESC (Newest on top as requested)
        $Purchase = $query->orderBy('id', 'desc')->get();
        
        // Determine if branch column should be shown
        // Show branch column if: user is super admin OR user has access to multiple branches
        $showBranchColumn = $isSuperAdmin || (count($allowedBranches) > 1);
        $userBranchId = $user->branch_id;
        
        // Summary KPI figures
        $totalPurchases = $Purchase->count();
        $totalNet       = (float)$Purchase->sum('net_amount');
        $totalPaid      = (float)$Purchase->sum('paid_amount');
        $totalDue       = (float)$Purchase->sum('due_amount');

        // Accounts with live balances for quick payment modal
        $bankAccounts = $this->getAccountsWithLiveBalances($userBranchId, $isSuperAdmin);
        
        return view("admin_panel.purchase.index", compact(
            'Purchase', 
            'showBranchColumn', 
            'isSuperAdmin', 
            'userBranchId',
            'totalPurchases',
            'totalNet',
            'totalPaid',
            'totalDue',
            'bankAccounts'
        ));
    }

    /**
     * ✅ SHOW PENDING PURCHASE DETAILS
     * Shows complete purchase with ordered items and receiving status
     * User can click "Receive" to go to InwardGatepass form
     * 
     * @param int $id Purchase ID
     * @return \Illuminate\View\View
     */
    public function showPending($id)
    {
        $purchase = Purchase::with([
            'branch',
            'warehouse',
            'vendor',
            'items.product',
            'inwardGatepasses.items'
        ])->findOrFail($id);

        // ✅ Get vendor remaining for all products in this purchase
        $vendorRemainingMap = \App\Models\VendorRemaining::where('purchase_id', $id)
            ->get()
            ->keyBy('product_id');

        // ✅ Calculate total remaining qty across all products
        $remainingTotal = $vendorRemainingMap->sum('remaining_qty');

        return view('admin_panel.purchase.pending-details', compact('purchase', 'vendorRemainingMap', 'remainingTotal'));
    }

    public function addBill($gatepassId)
    {
        // Fetch the gatepass along with its related items and products
        $gatepass = InwardGatepass::with(['items.product.brand', 'vendor', 'warehouse', 'branch'])->findOrFail($gatepassId);

        // ✅ ERP Enhancement: Fetch last purchase price for each item
        foreach($gatepass->items as $item) {
            $lastPurchaseItem = \App\Models\PurchaseItem::where('product_id', $item->product_id)
                ->orderBy('id', 'desc')
                ->first();
            
            // Priority: 1. Last Purchase Price, 2. Wholesale Price, 3. Base Price, 4. Zero
            $item->last_purchase_price = $lastPurchaseItem 
                ? (float)$lastPurchaseItem->price 
                : (float)($item->product->wholesale_price ?? $item->product->price ?? 0);
        }

        $branchId = $gatepass->branch_id;

        // ✅ Get all Debit accounts (Bank, Cash) for payment selection
        $bankAccounts = $this->getAccountsWithLiveBalances($branchId, false);

        // Pass the gatepass data to the view
        return view('admin_panel.inward.add_bill', compact('gatepass', 'bankAccounts'));
    }

    public function add_purchase()
    {
        // Direct redirect to Local Purchase screen (/add/LocalPurchase)
        return redirect()->route('purchase.addLocal');

        /*
        $currentBranch = Auth::user()->branch_id ?? 1;
        $Purchase = Purchase::where('branch_id', $currentBranch)->get();
        $Vendor = Vendor::where('branch_id', $currentBranch)->get();
        
        $isSuperAdmin = Auth::user() && Auth::user()->hasRole('super admin');
        
        if ($isSuperAdmin) {
            $Warehouse = Warehouse::get();
        } else {
            $Warehouse = Warehouse::whereHas('branches', function($q) use ($currentBranch) {
                $q->where('branch_id', $currentBranch);
            })->get();
        }
        
        $Branch = Branch::all();
        
        $branch = Branch::find($currentBranch);
        $nextPurchaseNumber = ((int)($branch->purchase_counter ?? 0)) + 1;
        $nextInvoice = 'P-INV-' . str_pad($nextPurchaseNumber, 4, '0', STR_PAD_LEFT);
        
        $bankAccountsQuery = \App\Models\Account::with('head')
            ->where('status', 'active')
            ->whereHas('head', function ($q) {
                $q->whereIn('title', ['Bank', 'Cash', 'Asset']);
            });

        if (!$isSuperAdmin) {
            $bankAccountsQuery->where('branch_id', $currentBranch);
        }

        $bankAccounts = $bankAccountsQuery->get();
        
        if ($bankAccounts->isEmpty()) {
            $fallbackQuery = \App\Models\Account::with('head')->where('status', 'active');
            if (!$isSuperAdmin) {
                $fallbackQuery->where('branch_id', $currentBranch);
            }
            $bankAccounts = $fallbackQuery->get();
        }
        
        $inwardGatepasses = \App\Models\InwardGatepass::with('vendor')
            ->whereNull('purchase_id')
            ->orderBy('id', 'desc')
            ->get();
        
        return view('admin_panel.purchase.add_purchase', compact('Vendor', "Warehouse", 'Purchase', 'bankAccounts', 'nextInvoice', 'currentBranch', 'Branch', 'isSuperAdmin', 'inwardGatepasses'));
        */
    }
    public function store(Request $request, $gatepassId = null)
    {
        // (A) Gatepass fetch if provided
        $gatepass = null;
        if ($gatepassId) {
            $gatepass = InwardGatepass::with('purchase')->findOrFail($gatepassId);
            if ($gatepass->purchase) {
                return back()->with('error', 'This gatepass already has an associated bill.');
            }
        }

        // Normalize composite product IDs (e.g. "415_var_3") before validation
        if ($request->has('product_id') && is_array($request->product_id)) {
            $cleanPids = [];
            $cleanVids = $request->input('variant_id', []);
            foreach ($request->product_id as $idx => $val) {
                if (is_string($val) && str_contains($val, '_var_')) {
                    $parts = explode('_var_', $val);
                    $cleanPids[$idx] = (int)$parts[0];
                    if (empty($cleanVids[$idx]) && !empty($parts[1])) {
                        $cleanVids[$idx] = (int)$parts[1];
                    }
                } else {
                    $cleanPids[$idx] = $val ? (int)$val : null;
                }
            }
            $request->merge([
                'product_id' => $cleanPids,
                'variant_id' => $cleanVids,
            ]);
        }

        // (B) Validation (warehouse_id now OPTIONAL - each line specifies its own warehouse)
        $validated = $request->validate([
            'invoice_no'          => 'nullable|string',
            'manual_invoice'      => 'nullable|string',
            'vendor_invoice_no'   => 'nullable|string',
            'vendor_id'           => 'nullable|exists:vendors,id',
            'customer_id'         => 'nullable|exists:customers,id',
            'party_type'          => 'nullable|string',
            'purchase_date'       => 'nullable|date',
            'branch_id'           => 'nullable|exists:branches,id',
            'warehouse_id'        => 'nullable',  // Temporarily relaxed for debugging
            'note'                => 'nullable|string',
            'discount'            => 'nullable|numeric|min:0',
            'extra_cost'          => 'nullable|numeric|min:0',

            'product_id'          => 'array',
            'product_id.*'        => 'nullable|exists:products,id',
            'qty'                 => 'array',
            'qty.*'               => 'nullable|required_with:product_id.*|numeric|min:1',
            'price'               => 'array',
            'price.*'             => 'nullable|required_with:product_id.*|numeric|min:0',
            'unit'                => 'array',
            'unit.*'              => 'nullable|required_with:product_id.*|string',
            'item_discount'       => 'nullable|array',
            'item_discount.*'     => 'nullable|numeric|min:0',
            
            // ✅ ERP STANDARD: Per-line warehouse assignment (OPTIONAL - fallback to header)
            'line_warehouse_id'   => 'nullable|array',
            'line_warehouse_id.*' => 'nullable',  // ✅ Optional - uses header warehouse if not specified
            
            // ✅ Payment fields (Arrays for multiple accounts)
            'payment_type'        => 'nullable|in:pay_now,pay_later',
            'payment_account_id'  => 'nullable|array',
            'payment_account_id.*'=> 'nullable',
            'payment_amount'      => 'nullable|array',
            'payment_amount.*'    => 'nullable|numeric|min:0',
        ]);

        // Validate payment rows before starting transaction so invalid pay_now rows never partially save
        $this->extractAndValidatePayments($request, $validated);

        $savedPurchaseDate = null;
        $savedInvoiceNo = null;

        DB::transaction(function () use ($validated, $request, $gatepass, &$savedPurchaseDate, &$savedInvoiceNo) {
            // ✅ INTERNATIONAL ERP STANDARD: Branch-Specific Invoice Numbering
            // Uses branch.purchase_counter (locked for update to prevent race conditions)
            // Format: P-INV-0001, P-INV-0002, P-INV-0003, etc.
            // Each branch maintains independent sequence
            // ✅ ERP STANDARD: Use authenticated user's branch as default (or super admin's selected branch)
            $branchId = (int)($validated['branch_id'] ?? Auth::user()->branch_id ?? 1);
            
            $invoiceNo = null;
            try {
                if ($branchId) {
                    // Lock the branch row to prevent concurrent counter updates
                    $branch = Branch::lockForUpdate()->find($branchId);
                    if ($branch) {
                        // Increment and save the purchase counter
                        $branch->purchase_counter = ((int)($branch->purchase_counter ?? 0)) + 1;
                        $branch->save();
                        $invoiceNo = 'P-INV-' . str_pad($branch->purchase_counter, 4, '0', STR_PAD_LEFT);
                        \Log::info('Generated purchase invoice for branch', [
                            'branch_id' => $branchId,
                            'invoice_no' => $invoiceNo,
                            'counter' => $branch->purchase_counter
                        ]);
                    }
                }
            } catch (\Exception $e) {
                \Log::error('Failed to generate branch purchase counter', [
                    'branch_id' => $branchId,
                    'error' => $e->getMessage()
                ]);
            }
            
            // Fallback if something went wrong (rare)
            if (!$invoiceNo) {
                $maxPurchaseId = Purchase::where('branch_id', $branchId)->max('id') ?? 0;
                $invoiceNo = 'P-INV-' . str_pad($maxPurchaseId + 1, 4, '0', STR_PAD_LEFT);
                \Log::warning('Using fallback purchase invoice', ['invoice_no' => $invoiceNo]);
            }
            
            // ✅ CHANGED: warehouse_id now optional (each line specifies its own warehouse)
            $warehouseId = (int)($validated['warehouse_id'] ?? 0);  // May be 0 if not selected

            $vendorId = $validated['vendor_id'] ?? null;
            $customerId = $validated['customer_id'] ?? null;
            $partyType = $validated['party_type'] ?? ($vendorId ? 'vendor' : ($customerId ? 'customer' : 'vendor'));

            // create header
            $purchase = Purchase::create([
                'branch_id'     => $branchId,
                'warehouse_id'  => $warehouseId > 0 ? $warehouseId : null,  // ✅ Nullable for Branch Shop
                'vendor_id'     => $vendorId,
                'customer_id'   => $customerId,
                'party_type'    => $partyType,
                'vendor_name'   => $request->vendor_name ?? null, // ✅ NEW: Store local market shop name
                'purchase_date' => $validated['purchase_date'] ?? now(),
                'invoice_no'    => $invoiceNo, // ✅ Always use the calculated ERP invoice number
                'manual_invoice'=> $request->manual_invoice ?? $request->transport_name ?? null,
                'vendor_invoice_no' => $request->vendor_invoice_no ?? null,
                'note'          => $validated['note'] ?? null,
                'purchase_type' => $request->purchase_type ?? 'standard', // ✅ SAVE TYPE
                'subtotal'      => 0,
                'discount'      => 0,
                'extra_cost'    => 0,
                'net_amount'    => 0,
                'paid_amount'   => 0,
                'due_amount'    => 0,
            ]);

            $subtotal = 0;
            $pids = $validated['product_id'] ?? [];
            $qtys = $validated['qty'] ?? [];
            $prices = $validated['price'] ?? [];
            $units = $validated['unit'] ?? [];
            $colors = $request->color ?? []; // ✅ Accept colors from request
            $variantIds = $request->variant_id ?? [];
            $itemDiscs = $validated['item_discount'] ?? [];
            $lineWarehouseIds = $validated['line_warehouse_id'] ?? [];  // ✅ NEW: Per-line warehouse

            // Extract packing fields from request
            $packingTypes   = $request->packing_type ?? [];
            $packingQtys    = $request->packing_qty ?? [];
            $itemsPerPieces = $request->item_per_piece ?? [];
            $loosePieces    = $request->loose_piece ?? [];

            foreach ($pids as $i => $pid) {
                $pid = (int)($pid ?? 0);
                $variantId = !empty($variantIds[$i]) ? (int)$variantIds[$i] : null;
                $qty = (float)($qtys[$i] ?? 0);
                $price = (float)($prices[$i] ?? 0);
                if (!$pid || $qty <= 0 || $price < 0) continue;

                $disc = (float)($itemDiscs[$i] ?? 0);
                $unit = $units[$i] ?? null;
                $color = $colors[$i] ?? null; // ✅ Get color for this line
                if (!$color && $variantId) {
                    $color = \App\Models\ProductVariant::where('id', $variantId)->value('color');
                }

                $ipp = (float)($itemsPerPieces[$i] ?? 0);
                if ($ipp <= 0) {
                    $prod = Product::find($pid);
                    $ipp = (float)($prod?->piece_per_pack ?? 1);
                }
                $lineTotal = \App\Models\Product::calculateCartonLineTotal($qtys[$i] ?? $qty, $price, $ipp) - $disc;
                
                // ✅ ERP STANDARD: Per-line warehouse assignment
                // Use line warehouse if specified, otherwise use purchase header warehouse
                $lineWarehouse = (int)($lineWarehouseIds[$i] ?? 0);
                $itemWarehouse = ($lineWarehouse > 0) ? $lineWarehouse : $warehouseId;
                $dbWarehouseId = ($itemWarehouse > 0) ? $itemWarehouse : null;

                // Extract serial numbers for this line
                $rawSerials = is_array($request->item_serials) ? ($request->item_serials[$i] ?? null) : null;
                $chosenSerials = [];
                if (!empty($rawSerials)) {
                    if (is_array($rawSerials)) {
                        $chosenSerials = $rawSerials;
                    } elseif (is_string($rawSerials)) {
                        $decoded = json_decode($rawSerials, true);
                        if (is_array($decoded)) {
                            $chosenSerials = $decoded;
                        } else {
                            $chosenSerials = array_filter(array_map('trim', explode(',', $rawSerials)));
                        }
                    }
                }

                $purchaseItem = PurchaseItem::create([
                    'purchase_id'   => $purchase->id,
                    'product_id'    => $pid,
                    'variant_id'    => $variantId,
                    'color'         => $color, // ✅ Save color
                    'warehouse_id'  => $dbWarehouseId,  // ✅ Fixed: null instead of 0
                    'unit'          => $unit,
                    'price'         => $price,
                    'item_discount' => $disc,
                    'qty'           => $qty,
                    'line_total'    => $lineTotal,
                    // ✅ Store Packing Details
                    'packing_type'  => $packingTypes[$i] ?? null,
                    'packing_qty'   => $packingQtys[$i] ?? null,
                    'item_per_piece'=> $itemsPerPieces[$i] ?? null,
                    'loose_piece'   => $loosePieces[$i] ?? null,
                    'serial_numbers'=> !empty($chosenSerials) ? implode(', ', $chosenSerials) : null,
                ]);

                // Create ProductSerial records for serial tracking
                if (!empty($chosenSerials)) {
                    foreach ($chosenSerials as $sn) {
                        $sn = trim((string)$sn);
                        if ($sn === '') continue;

                        \App\Models\ProductSerial::create([
                            'product_id'     => $pid,
                            'variant_id'     => $variantId,
                            'branch_id'      => $branchId,
                            'warehouse_id'   => $dbWarehouseId,
                            'serial_number'  => $sn,
                            'status'         => 'available',
                            'source_type'    => 'PURCHASE',
                            'source_id'      => $purchase->id,
                            'purchase_price' => $price,
                            'sale_price'     => null,
                            'notes'          => 'Purchased via Bill #' . ($purchase->invoice_no ?? $purchase->id),
                        ]);
                    }
                }

                // ✅ ERP STANDARD: Initialize tracking for receiving (Vendor Remaining)
                // If this bill is created FROM a gatepass OR is a Local Purchase, it means items are ALREADY received.
                // Otherwise, they are pending physical receipt.
                $isLocal = ($request->purchase_type === 'local');
                $isReceived = ($gatepass !== null || $isLocal);
                
                // Skip VendorRemaining for Local Market (No Vendor ID)
                if ($vendorId) {
                    // ✅ FIXED: Handle duplicate product entries (e.g. different colors) by aggregating quantities
                    // This prevents "UniqueConstraintViolationException" on (purchase_id, product_id)
                    $existingVR = \App\Models\VendorRemaining::where('purchase_id', $purchase->id)
                        ->where('product_id', $pid)
                        ->first();

                    if ($existingVR) {
                        $newOrdered = $existingVR->ordered_qty + $qty;
                        $newReceived = $existingVR->received_qty + ($isReceived ? $qty : 0);
                        $newRemaining = $newOrdered - $newReceived;
                        
                        $existingVR->update([
                            'ordered_qty'   => $newOrdered,
                            'received_qty'  => $newReceived,
                            'remaining_qty' => $newRemaining,
                            'status'        => $newRemaining <= 0 ? 'completed' : ($newReceived > 0 ? 'partial' : 'pending'),
                        ]);
                    } else {
                        \App\Models\VendorRemaining::create([
                            'purchase_id'   => $purchase->id,
                            'vendor_id'     => $vendorId,
                            'product_id'    => $pid,
                            'warehouse_id'  => $dbWarehouseId,
                            'ordered_qty'   => $qty,
                            'received_qty'  => $isReceived ? $qty : 0,
                            'remaining_qty' => $isReceived ? 0 : $qty,
                            'status'        => $isReceived ? 'completed' : 'pending',
                        ]);
                    }
                }

                $subtotal += $lineTotal;

                // ⚠️ IMPORTANT: Stock update DISABLED for Company Purchases
                // Stock is updated later via InwardGatepass.store()
                // BUT for Local Purchases, we update it IMMEDIATELY.
                if ($isLocal) {
                    $ipp = (float)($itemsPerPieces[$i] ?? 0);
                    if ($ipp <= 0) {
                        $prod = Product::find($pid);
                        $ipp = (float)($prod?->piece_per_pack ?? 1);
                    }
                    $multiplier = $ipp > 1 ? $ipp : 1;
                    $stockDelta = \App\Models\Product::parseCartonQtyToPieces($qtys[$i] ?? $qty, $ipp);

                    $this->upsertStocks($pid, +$stockDelta, $branchId, $itemWarehouse, $variantId);

                    DB::table('stock_movements')->insert([
                        'product_id' => $pid,
                        'variant_id' => $variantId,
                        'branch_id'  => $branchId,
                        'type'       => 'in',
                        'qty'        => $stockDelta,
                        'ref_type'   => 'PURCHASE',
                        'ref_id'     => $purchase->id,
                        'note'       => 'Local purchase inward',
                        'created_at' => now(),
                        'updated_at' => now(),
                    ]);
                }

                // Track purchase rate change in Product Rate Ledger
                \App\Services\ProductRateHistoryService::recordChange(
                    (int)$pid,
                    null,
                    (float)$price,
                    'purchase_invoice',
                    $purchase->invoice_no,
                    (int)$branchId,
                    auth()->id(),
                    $purchase->purchase_date ?? now(),
                    true
                );
            }

            // totals
            $discount  = (float)($request->discount ?? 0);
            $extraCost = (float)($request->extra_cost ?? 0);
            $netAmount = ($subtotal - $discount) + $extraCost;

            $manualInv = trim((string)($validated['manual_invoice'] ?? $request->input('manual_invoice', '')));
            if ($manualInv !== '' && $vendorId && $request->input('confirm_duplicate') !== '1') {
                $dup = $this->findDuplicatePurchase((int)$branchId, (int)$vendorId, $manualInv, (float)$netAmount);
                if ($dup) {
                    $msg = "Duplicate Bill Warning: Vendor ke liye Bill #{$manualInv} (Amount: " . number_format($netAmount, 2) . ") pehle se {$dup->invoice_no} (Date: {$dup->purchase_date}) mein maujood hai. Agar waqai dobara save karna hai to 'Confirm Duplicate Bill' check karke submit karein.";
                    session()->flash('duplicate_warning', $msg);
                    throw \Illuminate\Validation\ValidationException::withMessages(['manual_invoice' => $msg]);
                }
            }

            // ✅ Payment handling (Multiple Accounts)
            [$paymentType, $paymentAccountIds, $paymentAmounts, $paidAmount] = $this->extractAndValidatePayments($request, $validated);

            // ⚠️ IMPORTANT: Do NOT default payment to full amount
            // User must explicitly specify payment amount (supports partial payments)
// Paying now with 0 or empty is allowed (credit purchase)

            // Update purchase with payment info
            $dueAmount = $netAmount - $paidAmount;

            // ✅ Validation: Can't pay more than purchase amount
            if ($paidAmount > $netAmount) {
                throw \Illuminate\Validation\ValidationException::withMessages([
                    'payment_amount' => "Total payment amount ({$paidAmount}) cannot exceed purchase amount ({$netAmount}).",
                ]);
            }

            $savedPurchaseDate = $purchase->purchase_date ? \Carbon\Carbon::parse($purchase->purchase_date)->format('Y-m-d') : now()->format('Y-m-d');
            $savedInvoiceNo = $purchase->invoice_no;

            $purchase->update([
                'subtotal'    => $subtotal,
                'discount'    => $discount,
                'extra_cost'  => $extraCost,
                'net_amount'  => $netAmount,
                'paid_amount' => $paidAmount,
                'due_amount'  => $dueAmount,
            ]);

            // ✅ PAYMENT LOGIC - ERP Standard (Double-Entry Bookkeeping)
            
            // ===== STEP 1: Record PURCHASE in Vendor Ledger (SKIP if Local Market/No Vendor) =====
            if ($vendorId) {
                // Get vendor's current outstanding balance BEFORE this purchase (branch-specific)
                $lastLedger = VendorLedger::where('vendor_id', $vendorId)
                    ->where('branch_id', $branchId)
                    ->orderBy('id', 'desc')
                    ->first();

                // Fallback to vendor table opening_balance if no ledger history exists
                $vendorCurrentBalance = $lastLedger 
                    ? (float)$lastLedger->closing_balance 
                    : (float)($purchase->vendor->opening_balance ?? 0);

                // In accounting, Purchase increases Accounts Payable (Credit)
                VendorLedger::create([
                    'vendor_id'        => $vendorId,
                    'branch_id'        => $branchId,
                    'admin_or_user_id' => auth()->id(),
                    'transaction_type' => 'purchase',
                    'reference_id'     => $purchase->id,
                    'transaction_date' => $purchase->purchase_date ?? now(),
                    'description'      => "Purchase Invoice #{$purchase->invoice_no}" . ($isLocal ? " (Local: {$request->vendor_name})" : ""),
                    'opening_balance'  => $vendorCurrentBalance,
                    'previous_balance' => $vendorCurrentBalance,
                    'credit_amount'    => $netAmount,
                    'closing_balance'  => $vendorCurrentBalance + $netAmount,
                ]);

                // Update balance for subsequent payment entries
                $latestVendorBalance = $vendorCurrentBalance + $netAmount;
            }

            // Step 2: If paying now, create payment transactions
            if ($paymentType === 'pay_now' && !empty($paymentAccountIds) && $paidAmount > 0) {
                // ===== PAY NOW: Create Payment Voucher & Update Accounts =====
                $pvid = \App\Models\PaymentVoucher::generateInvoiceNo(); // PVID-001, PVID-002, etc.
                $rowAccountHeads = [];
                foreach ($paymentAccountIds as $accId) {
                    $sourceAccount = \App\Models\Account::find($accId);
                    $rowAccountHeads[] = $sourceAccount?->head_id ?? 1;
                }

                // Determine voucher branch: prefer paying account's branch, fallback to purchase branch, fallback to auth branch
                $voucherBranchId = (int)$branchId;
                if (!empty($paymentAccountIds)) {
                    $firstAcc = \App\Models\Account::find($paymentAccountIds[0]);
                    if ($firstAcc && $firstAcc->branch_id) {
                        $voucherBranchId = (int)$firstAcc->branch_id;
                    }
                }
                if (empty($voucherBranchId) && Auth::check() && Auth::user()->branch_id) {
                    $voucherBranchId = (int)Auth::user()->branch_id;
                }

                $discountsArray = array_fill(0, count($paymentAccountIds), 0);
                $purchaseDate = $purchase->purchase_date ? \Carbon\Carbon::parse($purchase->purchase_date)->toDateString() : now()->toDateString();
                $purchaseDateYmd = $purchase->purchase_date ? \Carbon\Carbon::parse($purchase->purchase_date)->format('Y-m-d') : now()->format('Y-m-d');

                // Create Payment Voucher FIRST so we always have $pv->id for AccountLedgerEntry.voucher_id
                $pv = \App\Models\PaymentVoucher::create([
                    'pvid'                => $pvid,
                    'branch_id'           => $voucherBranchId ?? 1,
                    'receipt_date'        => $purchaseDateYmd,
                    'entry_date'          => now()->format('Y-m-d'),
                    'type'                => $vendorId ? 'vendor' : 'local_market',
                    'party_id'            => $validated['vendor_id'] ?? null,
                    'tel'                 => $request->tel ?? null,
                    'remarks'             => 'Payment for Purchase Invoice: ' . $purchase->invoice_no,
                    'narration_id'        => json_encode(['1']),
                    'reference_no'        => json_encode([$purchase->invoice_no]),
                    'row_account_head'    => json_encode($rowAccountHeads),
                    'row_account_id'      => json_encode($paymentAccountIds),
                    'discount_value'      => json_encode($discountsArray),
                    'amount'              => json_encode($paymentAmounts),
                    'total_amount'        => $paidAmount,
                    'status'              => 'active',
                    'processed'           => true,
                ]);

                // Loop through multiple source accounts (Bank/Cash)
                foreach ($paymentAccountIds as $index => $accId) {
                    $amt = $paymentAmounts[$index];
                    $sourceAccount = \App\Models\Account::find($accId);
                    if ($sourceAccount) {
                        \App\Services\VoucherService::postLedgerEntry(
                            (int)$accId,
                            'payment',
                            $pvid,
                            $pv->id,
                            $purchaseDate,
                            'Payment for Purchase Invoice: ' . $purchase->invoice_no,
                            0,
                            (float)$amt,
                            auth()->id(),
                            true,
                            true
                        );

                        // Detailed Vendor Ledger entry for THIS payment account (SKIP if No Vendor)
                        if ($vendorId) {
                            VendorLedger::create([
                                'vendor_id'        => $vendorId,
                                'branch_id'        => $branchId,
                                'admin_or_user_id' => auth()->id(),
                                'transaction_type' => 'payment',
                                'reference_id'     => $purchase->id,
                                'transaction_date' => $purchaseDate,
                                'description'      => "Payment for Purchase #{$purchase->invoice_no} (via {$sourceAccount->title}) [{$pvid}]",
                                'opening_balance'  => $latestVendorBalance,
                                'previous_balance' => $latestVendorBalance,
                                'debit_amount'     => $amt,
                                'closing_balance'  => $latestVendorBalance - $amt,
                            ]);

                            $latestVendorBalance -= $amt;
                        }
                    }
                }
            }

            if ($vendorId) {
                $this->recalculateLedgerBalances((int)$vendorId);
            }

            // link gatepass -> purchase (and keep status)
            if ($gatepass) {
                $gatepass->purchase_id = $purchase->id;
                $gatepass->status = 'linked';
                $gatepass->save();
            }
        });

        return redirect()->route('Purchase.home')->with('success', 'Purchase saved successfully.' . $this->formatBackdateNotice($savedPurchaseDate, 'ledger'));
    }


    // public function store(Request $request)
    // {
    //     // ✅ Validation
    //     $validated = $request->validate([
    //         'invoice_no'     => 'nullable|string',
    //         'vendor_id'      => 'nullable|exists:vendors,id',
    //         'purchase_date'  => 'nullable|date',
    //         'warehouse_id'   => 'nullable|exists:warehouses,id',
    //         'note'           => 'nullable|string',
    //         'discount'       => 'nullable|numeric|min:0',
    //         'extra_cost'     => 'nullable|numeric|min:0',

    //         // Purchase Items
    //         'product_id'       => 'nullable|array',
    //         'product_id.*'     => 'nullable|exists:products,id',
    //         'qty'              => 'nullable|array',
    //         'qty.*'            => 'nullable|numeric|min:1',
    //         'price'            => 'nullable|array',
    //         'price.*'          => 'nullable|numeric|min:0',
    //         'unit'             => 'nullable|array',
    //         'unit.*'           => 'nullable|string',
    //         'item_discount'    => 'nullable|array',
    //         'item_discount.*'  => 'nullable|numeric|min:0',
    //     ]);

    //     DB::transaction(function () use ($validated, $request) {

    //         // 🧾 Generate Next Invoice No
    //         $lastInvoice = Purchase::latest()->value('invoice_no');
    //         $nextInvoice = $lastInvoice
    //             ? 'INV-' . str_pad(((int) filter_var($lastInvoice, FILTER_SANITIZE_NUMBER_INT)) + 1, 5, '0', STR_PAD_LEFT)
    //             : 'INV-00001';

    //         // ✍️ Create Purchase with temporary values
    //         $purchase = Purchase::create([
    //             'branch_id'     => auth()->user()->id,
    //             'warehouse_id'  => $validated['warehouse_id'],
    //             'vendor_id'     => $validated['vendor_id'] ?? null,
    //             'purchase_date' => $validated['purchase_date'] ?? now(),
    //             'invoice_no'    => $validated['invoice_no'] ?? $nextInvoice,
    //             'note'          => $validated['note'] ?? null,
    //             'subtotal'      => 0,
    //             'discount'      => 0,
    //             'extra_cost'    => 0,
    //             'net_amount'    => 0,
    //             'paid_amount'   => 0,
    //             'due_amount'    => 0,
    //         ]);

    //         $subtotal = 0;

    //         // 🧾 Purchase Items
    //         $productIds = $validated['product_id'] ?? [];
    //         foreach ($productIds as $index => $productId) {
    //             $qty   = $validated['qty'][$index] ?? null;
    //             $price = $validated['price'][$index] ?? null;

    //             if (empty($productId) || empty($qty) || empty($price)) {
    //                 continue;
    //             }

    //             $disc = $validated['item_discount'][$index] ?? 0; // ✅ Correct name
    //             $unit = $validated['unit'][$index] ?? null;

    //             $lineTotal = ($price * $qty) - $disc;

    //             PurchaseItem::create([
    //                 'purchase_id'   => $purchase->id,
    //                 'product_id'    => $productId,
    //                 'unit'          => $unit,
    //                 'price'         => $price,
    //                 'item_discount' => $disc,
    //                 'qty'           => $qty,
    //                 'line_total'    => $lineTotal,
    //             ]);

    //             $subtotal += $lineTotal;

    //             // 📦 Update Stock
    //             $stock = Stock::where('branch_id', auth()->user()->id)
    //                 ->where('warehouse_id', $validated['warehouse_id'])
    //                 ->where('product_id', $productId)
    //                 ->first();

    //             if ($stock) {
    //                 $stock->qty += $qty;
    //                 $stock->save();
    //             } else {
    //                 Stock::create([
    //                     'branch_id'     => auth()->user()->id,
    //                     'warehouse_id'  => $validated['warehouse_id'],
    //                     'product_id'    => $productId,
    //                     'qty'           => $qty,
    //                 ]);
    //             }
    //         }

    //         // 💵 Final Calculations (use values from request safely)
    //         $discount   = $request->discount ?? 0;
    //         $extraCost  = $request->extra_cost ?? 0;
    //         $netAmount  = ($subtotal - $discount) + $extraCost;

    //         $purchase->update([
    //             'subtotal'    => $subtotal,
    //             'discount'    => $discount,
    //             'extra_cost'  => $extraCost,
    //             'net_amount'  => $netAmount,
    //             'due_amount'  => $netAmount,
    //         ]);

    //         // 📘 Vendor Ledger Update
    //         $previousBalance = VendorLedger::where('vendor_id', $validated['vendor_id'])
    //             ->value('closing_balance') ?? 0;

    //         $newClosingBalance = $previousBalance + $netAmount;

    //         VendorLedger::updateOrCreate(
    //             ['vendor_id' => $validated['vendor_id']],
    //             [
    //                 'vendor_id'         => $validated['vendor_id'],
    //                 'admin_or_user_id'  => auth()->id(),
    //                 'previous_balance'  => $subtotal,
    //                 'closing_balance'   => $newClosingBalance,
    //             ]
    //         );
    //     });

    //     return back()->with('success', 'Purchase saved successfully!');
    // }


    // public function store(Request $request)
    // {

    //         $validated = $request->validate([
    //             'invoice_no'     => 'nullable|string',
    //             'vendor_id'      => 'nullable|exists:vendors,id',
    //             // 'branch_id'      => 'required|exists:branches,id',
    //             'purchase_date'  => 'nullable|date',
    //             'warehouse_id'   => 'nullable|exists:warehouses,id',
    //             'note'           => 'nullable|string',
    //     'discount'       => 'nullable|numeric|min:0',
    //     'extra_cost'     => 'nullable|numeric|min:0',

    //             // Purchase Items
    //             'product_id'     => 'nullable|array',
    //             'product_id.*'   => 'nullable|exists:products,id',
    //             'qty'            => 'nullable|array',
    //             'qty.*'          => 'nullable|numeric|min:1',
    //             'price'          => 'nullable|array',
    //             'price.*'        => 'nullable|numeric|min:0',
    //             'unit'           => 'nullable|array',
    //             'unit.*'         => 'nullable|string',
    //             'item_discount'  => 'nullable|array',
    //             'item_discount.*'=> 'nullable|numeric|min:0',
    //         ]);
    // DB::transaction(function () use ($validated) {

    //     $lastInvoice = Purchase::latest()->value('invoice_no');

    //     $nextInvoice = $lastInvoice
    //         ? 'INV-' . str_pad(((int) filter_var($lastInvoice, FILTER_SANITIZE_NUMBER_INT)) + 1, 5, '0', STR_PAD_LEFT)
    //         : 'INV-00001';

    //     // 1️⃣ Create purchase
    //     $purchase = Purchase::create([
    //         'branch_id'     => Auth()->user()->id,
    //         'warehouse_id'  => $validated['warehouse_id'],
    //         'vendor_id'     => $validated['vendor_id'] ?? null,
    //         'purchase_date' => $validated['purchase_date'] ?? now(),
    //         'invoice_no'    => $validated['invoice_no'] ?? $nextInvoice,
    //         'note'          => $validated['note'] ?? null,
    //         'subtotal'      => $validated['subtotal'] ?? 0,
    //         'discount'      => $validated['discount'] ?? 0,
    //         'extra_cost'    => $validated['extra_cost'] ?? 0,
    //         'net_amount'    => $validated['net_amount'] ?? 0,
    //         'paid_amount'   => 0,
    //         'due_amount'    => 0,

    //     ]);

    //     $subtotal = 0;

    //     // 2️⃣ Loop & filter rows
    //     $productIds = $validated['product_id'] ?? [];
    //     foreach ($productIds as $index => $productId) {
    //         $qty   = $validated['qty'][$index] ?? null;
    //         $price = $validated['price'][$index] ?? null;

    //         // Skip row if any essential field is empty
    //         if (empty($productId) || empty($qty) || empty($price)) {
    //             continue;
    //         }

    //         $disc = $validated['item_disc'][$index] ?? 0;
    //         $unit = $validated['unit'][$index] ?? null;

    //         $lineTotal = ($price * $qty) - $disc;

    //         // Save item
    //         PurchaseItem::create([
    //             'purchase_id'   => $purchase->id,
    //             'product_id'    => $productId,
    //             'unit'          => $unit,
    //             'price'         => $price,
    //             'item_discount' => $disc,
    //             'qty'           => $qty,
    //             'line_total'    => $lineTotal,
    //         ]);

    //         $subtotal += $lineTotal;

    //         // 3️⃣ Update stock
    //         $stock = Stock::where('branch_id', Auth()->user()->id)
    //             ->where('warehouse_id', $validated['warehouse_id'])
    //             ->where('product_id', $productId)
    //             ->first();

    //         if ($stock) {
    //             $stock->qty += $qty;
    //             $stock->save();
    //         } else {
    //             Stock::create([
    //                 'branch_id'     => Auth()->user()->id,
    //                 'warehouse_id'  => $validated['warehouse_id'],
    //                 'product_id'    => $productId,
    //                 'qty'           => $qty,
    //             ]);
    //         }
    //     }

    //     // 4️⃣ Update totals
    //     $purchase->update([
    //         'subtotal'    => $subtotal,
    //         'net_amount'  => $subtotal,
    //         'due_amount'  => $subtotal,
    //     ]);

    //     // 5️⃣ Vendor ledger
    //     $previousBalance = VendorLedger::where('vendor_id', $validated['vendor_id'])
    //         ->value('closing_balance') ?? 0;

    //     $newClosingBalance = $previousBalance + $subtotal;

    //     VendorLedger::updateOrCreate(
    //         ['vendor_id' => $validated['vendor_id']],
    //         [
    //             'vendor_id' => $validated['vendor_id'],
    //             'admin_or_user_id' => Auth::id(),
    //             'previous_balance' => $subtotal,
    //             'closing_balance' => $newClosingBalance,
    //         ]
    //     );

    // });

    // // DB::transaction(function () use ($validated) {

    // // $lastInvoice = Purchase::latest()->value('invoice_no');

    // // // Agar last invoice mila to +1 karo, warna start karo INV-00001
    // // $nextInvoice = $lastInvoice
    // //     ? 'INV-' . str_pad(((int) filter_var($lastInvoice, FILTER_SANITIZE_NUMBER_INT)) + 1, 5, '0', STR_PAD_LEFT)
    // //     : 'INV-00001';

    // //     // 1️⃣ Save main Purchase
    // //     $purchase = Purchase::create([

    // //         'branch_id'     => Auth()->user()->id,
    // //         'warehouse_id'  => $validated['warehouse_id'],
    // //         'vendor_id'     => $validated['vendor_id'] ?? null,
    // //         'purchase_date' => $validated['purchase_date'] ?? now(),
    // //         'invoice_no'    => $validated['invoice_no'] ?? $nextInvoice,
    // //         'note'          => $validated['note'] ?? null,
    // //         'subtotal'      => 0,
    // //         'discount'      => 0,
    // //         'extra_cost'    => 0,
    // //         'net_amount'    => 0,
    // //         'paid_amount'   => 0,
    // //         'due_amount'    => 0,
    // //     ]);

    // //     $subtotal = 0;

    // //     // 2️⃣ Loop purchase items
    // //     foreach ($validated['product_id'] as $index => $productId) {
    // //         $qty     = $validated['qty'][$index];
    // //         $price   = $validated['price'][$index];
    // //         $disc    = $validated['item_discount'][$index] ?? 0;
    // //         $lineTotal = ($price * $qty) - $disc;

    // //         // Save purchase item
    // //         PurchaseItem::create([
    // //             'purchase_id'   => $purchase->id,
    // //             'product_id'    => $productId,
    // //             'unit'          => $validated['unit'][$index] ?? null,
    // //             'price'         => $price,
    // //             'item_discount' => $disc,
    // //             'qty'           => $qty,
    // //             'line_total'    => $lineTotal,
    // //         ]);

    // //         $subtotal += $lineTotal;

    // //         // 3️⃣ Update stock
    // //         $stock = Stock::where('branch_id',  Auth()->user()->id,)
    // //             ->where('warehouse_id', $validated['warehouse_id'])
    // //             ->where('product_id', $productId)
    // //             ->first();

    // //         if ($stock) {
    // //             $stock->qty += $qty;
    // //             $stock->save();
    // //         } else {
    // //             Stock::create([
    // //                 'branch_id'     => Auth()->user()->id,
    // //                 'warehouse_id'  => $validated['warehouse_id'],
    // //                 'product_id'    => $productId,
    // //                 'qty'           => $qty,
    // //             ]);
    // //         }
    // //     }

    // //     // 4️⃣ Update totals in purchase
    // //     $purchase->update([
    // //         'subtotal'    => $subtotal,
    // //         'net_amount'  => $subtotal,
    // //         'due_amount'  => $subtotal,
    // //     ]);

    // //     $previousBalance = VendorLedger::where('vendor_id', $validated['vendor_id'])
    // //         ->value('closing_balance') ?? 0; // If no previous balance, start from 0
    // //     // Calculate new balances

    // //     $newPreviousBalance = $subtotal;

    // //     $newClosingBalance = $previousBalance + $subtotal;
    // //     $userId = Auth::id();

    // //     // Update or create distributor ledger
    // //     VendorLedger::updateOrCreate(
    // //         ['vendor_id' => $validated['vendor_id']],
    // //         [
    // //             'vendor_id' => $validated['vendor_id'],
    // //             'admin_or_user_id' => $userId,
    // //             'previous_balance' => $newPreviousBalance,
    // //             'closing_balance' => $newClosingBalance,
    // //         ]
    // //     );

    // });

    //     return redirect()->back()->with('success', 'Purchase saved successfully!');
    // }


    public function edit($id)
    {
        @ini_set('memory_limit', '512M');
        $purchase = Purchase::with(['items.product', 'branch'])->findOrFail($id);
        $Vendor = Vendor::where('branch_id', $purchase->branch_id)->get();
        
        // ✅ Check if user is super admin
        $isSuperAdmin = Auth::user() && Auth::user()->hasRole('super admin');
        
        // ✅ ERP STANDARD: Fetch branches for dropdown
        $Branch = Branch::orderBy('name')->get();
        
        if ($isSuperAdmin) {
            $Warehouse = Warehouse::all();
        } else {
            $allowedBranchIds = $this->allowedBranches('purchase.view');
            $Warehouse = Warehouse::whereHas('branches', function ($q) use ($allowedBranchIds) {
                $q->whereIn('branches.id', $allowedBranchIds);
            })->get();
        }
        
        // ✅ CRITICAL: Fetch vendor_remaining for delivery tracking
        // Shows what's been received vs what's still pending
        $vendorRemaining = \App\Models\VendorRemaining::where('purchase_id', $purchase->id)
            ->get()
            ->keyBy('product_id');  // Index by product_id for easy lookup

        // ✅ NEW: Fetch bank accounts and pre-fill payment information
        $branchId = $purchase->branch_id;
        $bankAccounts = $this->getAccountsWithLiveBalances($branchId, $isSuperAdmin);

        $invNo = (string)$purchase->invoice_no;
        $voucher = \App\Models\PaymentVoucher::where(function ($q) {
                $q->whereNull('status')->orWhere('status', '!=', 'voided');
            })
            ->where(function ($q) use ($invNo) {
                $q->where('remarks', 'Payment for Purchase Invoice: ' . $invNo)
                  ->orWhere('remarks', 'like', 'Payment for Purchase Invoice: ' . $invNo . ' (%')
                  ->orWhere('reference_no', $invNo)
                  ->orWhere('reference_no', 'like', '%"' . $invNo . '"%');
            })
            ->get()
            ->first(function ($v) use ($invNo) {
                $refs = \App\Services\VoucherService::safeDecodeArray($v->reference_no);
                return in_array($invNo, array_map('strval', $refs), true)
                    || str_starts_with((string)$v->remarks, 'Payment for Purchase Invoice: ' . $invNo);
            });
        $prefilledPayments = [];
        if ($voucher) {
            $rowAccountIds = json_decode($voucher->row_account_id, true) ?? [];
            $amounts = json_decode($voucher->amount, true) ?? [];
            foreach ($rowAccountIds as $index => $accId) {
                $prefilledPayments[] = [
                    'account_id' => $accId,
                    'amount'     => (float)($amounts[$index] ?? 0),
                ];
            }
        }
        if (empty($prefilledPayments) && $purchase->paid_amount > 0) {
            $firstAcc = $bankAccounts->first();
            $prefilledPayments[] = [
                'account_id' => $firstAcc ? $firstAcc->id : 1,
                'amount'     => (float)$purchase->paid_amount,
            ];
        }

        // ✅ OPTIMIZED: Fetch products with only needed columns for view
        $Products = \App\Models\Product::with('unit:id,name')
            ->select('id', 'item_name', 'item_code', 'unit_id', 'piece_per_pack', 'pack_type', 'wholesale_price')
            ->get();

        // ✅ OPTIMIZED: Single query for last purchase prices (replaces N+1 loop)
        $latestPurchasePrices = \App\Models\PurchaseItem::whereIn('id', function ($sub) {
            $sub->selectRaw('MAX(id)')
                ->from('purchase_items')
                ->groupBy('product_id');
        })->pluck('price', 'product_id');

        foreach ($Products as $product) {
            $profileWholesale = (float)($product->wholesale_price ?? 0);
            $product->last_purchase_price = $profileWholesale > 0
                ? $profileWholesale
                : (float)($latestPurchasePrices[$product->id] ?? 0);
        }

        // ✅ OPTIMIZED: Fetch only latest ledger closing_balance using single subquery (prevents loading entire ledger table)
        $vendorIds = $Vendor->pluck('id')->filter()->toArray();
        $latestBalances = [];
        if (!empty($vendorIds)) {
            $latestBalances = VendorLedger::whereIn('id', function ($sub) use ($vendorIds) {
                $sub->selectRaw('MAX(id)')
                    ->from('vendor_ledgers')
                    ->whereIn('vendor_id', $vendorIds)
                    ->whereNull('deleted_at')
                    ->groupBy('vendor_id');
            })->pluck('closing_balance', 'vendor_id');
        }

        $Vendor->each(function ($v) use ($latestBalances) {
            $v->closing_balance = isset($latestBalances[$v->id])
                ? (float)$latestBalances[$v->id]
                : (float)($v->opening_balance ?? 0);
        });

        $branches = Branch::with('warehouses')->get();
        $allWarehouses = Warehouse::all();

        // ✅ OPTIMIZED: Fetch warehouse stocks only for items in this purchase and this branch (prevents memory exhaustion)
        $purchaseProductIds = $purchase->items->pluck('product_id')->filter()->unique()->toArray();
        $warehouseStocks = \App\Models\WarehouseStock::where('branch_id', $purchase->branch_id)
            ->whereIn('product_id', $purchaseProductIds)
            ->select('product_id', 'warehouse_id', 'quantity')
            ->get()
            ->toArray();

        $categories = \App\Models\Category::all();
        $brands = \App\Models\Brand::all();

        $users = \App\Models\User::orderBy('name')->get();
        return view('admin_panel.purchase.edit', compact('purchase', 'Vendor', 'Warehouse', 'Branch', 'vendorRemaining', 'isSuperAdmin', 'bankAccounts', 'prefilledPayments', 'Products', 'branches', 'allWarehouses', 'warehouseStocks', 'categories', 'brands', 'users'));
    }



    public function update(Request $request, $id)
    {
        // Resolve party if vendor_id_select was submitted with prefix
        if ($request->filled('vendor_id_select')) {
            $rawParty = $request->input('vendor_id_select');
            if (is_string($rawParty) && str_starts_with($rawParty, 'customer_')) {
                $cId = (int) str_replace('customer_', '', $rawParty);
                $request->merge(['customer_id' => $cId, 'vendor_id' => null, 'party_type' => 'customer']);
            } elseif (is_string($rawParty) && str_starts_with($rawParty, 'vendor_')) {
                $vId = (int) str_replace('vendor_', '', $rawParty);
                $request->merge(['vendor_id' => $vId, 'customer_id' => null, 'party_type' => 'vendor']);
            }
        }

        // Normalize composite product IDs (e.g. "415_var_3") before validation
        if ($request->has('product_id') && is_array($request->product_id)) {
            $cleanPids = [];
            $cleanVids = $request->input('variant_id', []);
            foreach ($request->product_id as $idx => $val) {
                if (is_string($val) && str_contains($val, '_var_')) {
                    $parts = explode('_var_', $val);
                    $cleanPids[$idx] = (int)$parts[0];
                    if (empty($cleanVids[$idx]) && !empty($parts[1])) {
                        $cleanVids[$idx] = (int)$parts[1];
                    }
                } else {
                    $cleanPids[$idx] = $val ? (int)$val : null;
                }
            }
            $request->merge([
                'product_id' => $cleanPids,
                'variant_id' => $cleanVids,
            ]);
        }

        $validated = $request->validate([
            'invoice_no'        => 'nullable|string',
            'manual_invoice'    => 'nullable|string',
            'vendor_invoice_no' => 'nullable|string',
            'vendor_id'         => 'nullable|exists:vendors,id',
            'customer_id'     => 'nullable|exists:customers,id',
            'party_type'      => 'nullable|string',
            'purchase_date'   => 'nullable|date',
            'branch_id'       => 'nullable|exists:branches,id',
            'warehouse_id'    => 'nullable',  // ✅ Now optional (per-line)
            'note'            => 'nullable|string',
            'transport_name'  => 'nullable|string',  // ✅ NEW: Transport field
            'discount'        => 'nullable|numeric|min:0',
            'extra_cost'      => 'nullable|numeric|min:0',

            'product_id'      => 'array',
            'product_id.*'    => 'nullable|exists:products,id',
            'qty'             => 'array',
            'qty.*'           => 'nullable|required_with:product_id.*|numeric|min:1',
            'price'           => 'array',
            'price.*'         => 'nullable|required_with:product_id.*|numeric|min:0',
            'unit'            => 'array',
            'unit.*'          => 'nullable|required_with:product_id.*|string',
            'item_discount'   => 'nullable|array',
            'item_discount.*' => 'nullable|numeric|min:0',
            
            // ✅ ERP STANDARD: Per-line warehouse assignment (REQUIRED)
            'line_warehouse_id'   => 'required|array',
            'line_warehouse_id.*' => 'nullable',

            // ✅ Payment fields (Arrays for multiple accounts)
            'payment_type'        => 'nullable|in:pay_now,pay_later',
            'payment_account_id'  => 'nullable|array',
            'payment_account_id.*'=> 'nullable',
            'payment_amount'      => 'nullable|array',
            'payment_amount.*'    => 'nullable|numeric|min:0',
        ]);

        // Validate payment rows before starting transaction / rolling back old vouchers
        $this->extractAndValidatePayments($request, $validated);
        $updatedPurchaseDate = null;

        try {
            DB::transaction(function () use ($validated, $request, $id, &$updatedPurchaseDate) {
                $purchase = Purchase::with('items')->findOrFail($id);

                $branchId    = (int)($validated['branch_id'] ?? $purchase->branch_id ?? 1);
                $warehouseId = (int)($validated['warehouse_id'] ?? $purchase->warehouse_id);

                // ✅ CRITICAL: If purchase is linked to gatepass, validate qty restrictions
                // User cannot decrease qty below what's already been received
                $isLinkedToGatepass = \App\Models\InwardGatepass::where('purchase_id', $purchase->id)->exists();
                $vendorRemainings = collect();
                
                if ($isLinkedToGatepass) {
                    $vendorRemainings = \App\Models\VendorRemaining::where('purchase_id', $purchase->id)
                        ->get()
                        ->keyBy('product_id');
                }

                // Validate that we are not removing items that have already been received
                $submittedPids = array_map('intval', $validated['product_id'] ?? []);
                if ($isLinkedToGatepass) {
                    foreach ($vendorRemainings as $vr) {
                        if (!in_array((int)$vr->product_id, $submittedPids)) {
                            if ($vr->received_qty > 0) {
                                throw new \Exception("Cannot remove Product: " . ($vr->product->item_name ?? 'Item') . " because it has already been received.");
                            }
                        }
                    }
                }

                $shouldUpdateStock = ($purchase->purchase_type === 'local');

                // --- 1. ROLLBACK OLD STOCKS (for local purchases) ---
                if ($shouldUpdateStock) {
                    $oldBranchId = $purchase->branch_id;
                    foreach ($purchase->items as $oldItem) {
                        $oldItemWarehouse = (int)($oldItem->warehouse_id ?: $purchase->warehouse_id);
                        $oldIpp = (float)($oldItem->item_per_piece ?? 0);
                        if ($oldIpp <= 0) {
                            $oldProd = Product::find($oldItem->product_id);
                            $oldIpp = (float)($oldProd?->piece_per_pack ?? 1);
                        }
                        $oldMult = $oldIpp > 1 ? $oldIpp : 1;
                        $oldStockDelta = \App\Models\Product::parseCartonQtyToPieces($oldItem->qty, $oldIpp);

                        $this->upsertStocks((int)$oldItem->product_id, -$oldStockDelta, $oldBranchId, $oldItemWarehouse, $oldItem->variant_id);
                        
                        DB::table('stock_movements')->insert([
                            'product_id' => (int)$oldItem->product_id,
                            'variant_id' => $oldItem->variant_id,
                            'branch_id'  => $oldBranchId,
                            'type'       => 'out',
                            'qty'        => $oldStockDelta,
                            'ref_type'   => 'PURCHASE_EDIT_REMOVE',
                            'ref_id'     => $purchase->id,
                            'note'       => 'Rollback old stock during purchase edit',
                            'created_at' => now(),
                            'updated_at' => now(),
                        ]);
                    }
                }

                // Rebuild items
                $purchase->items()->delete();

                $subtotal = 0;
                $newMap = collect();

                $pids = $validated['product_id'] ?? [];
                $qtys = $validated['qty'] ?? [];
                $prices = $validated['price'] ?? [];
                $units = $validated['unit'] ?? [];
                $colors = $request->color ?? []; // ✅ Get colors from request
                $variantIds = $request->variant_id ?? [];
                $itemDiscs = $validated['item_discount'] ?? [];
                $lineWarehouseIds = $validated['line_warehouse_id'] ?? [];

                // Extract packing fields from request
                $packingTypes   = $request->packing_type ?? [];
                $packingQtys    = $request->packing_qty ?? [];
                $itemsPerPieces = $request->item_per_piece ?? [];
                $loosePieces    = $request->loose_piece ?? [];

                foreach ($pids as $i => $pid) {
                    $pid = (int)($pid ?? 0);
                    $variantId = !empty($variantIds[$i]) ? (int)$variantIds[$i] : null;
                    $qty = (float)($qtys[$i] ?? 0);
                    $price = (float)($prices[$i] ?? 0);
                    if (!$pid || $qty <= 0 || $price < 0) continue;

                    // ✅ ERP STANDARD: Validate qty against received qty
                    if ($isLinkedToGatepass && $vendorRemainings->has($pid)) {
                        $remaining = $vendorRemainings[$pid];
                        if ($qty < $remaining->received_qty) {
                            throw new \Exception("Quantity for " . ($remaining->product->item_name ?? 'Item') . " cannot be less than the received quantity (" . $remaining->received_qty . ").");
                        }
                    }

                    $disc = (float)($itemDiscs[$i] ?? 0);
                    $unit = $units[$i] ?? null;
                    $color = $colors[$i] ?? null;
                    if (!$color && $variantId) {
                        $color = \App\Models\ProductVariant::where('id', $variantId)->value('color');
                    }

                    $newIpp = (float)($itemsPerPieces[$i] ?? 0);
                    if ($newIpp <= 0) {
                        $newProd = Product::find($pid);
                        $newIpp = (float)($newProd?->piece_per_pack ?? 1);
                    }
                    $lineTotal = \App\Models\Product::calculateCartonLineTotal($qtys[$i] ?? $qty, $price, $newIpp) - $disc;
                    
                    // ✅ ERP STANDARD: Per-line warehouse assignment
                    $lineWarehouse = (int)($lineWarehouseIds[$i] ?? 0);
                    $itemWarehouse = ($lineWarehouse > 0) ? $lineWarehouse : $warehouseId;

                    PurchaseItem::create([
                        'purchase_id'   => $purchase->id,
                        'product_id'    => $pid,
                        'variant_id'    => $variantId,
                        'color'         => $color, // ✅ Save color
                        'warehouse_id'  => $itemWarehouse ?: null,
                        'unit'          => $unit,
                        'price'         => $price,
                        'item_discount' => $disc,
                        'qty'           => $qty,
                        'line_total'    => $lineTotal,
                        // Store Packing Details
                        'packing_type'  => $packingTypes[$i] ?? null,
                        'packing_qty'   => $packingQtys[$i] ?? null,
                        'item_per_piece'=> $itemsPerPieces[$i] ?? null,
                        'loose_piece'   => $loosePieces[$i] ?? null,
                    ]);

                    \App\Services\ProductRateHistoryService::recordChange(
                        (int)$pid,
                        null,
                        (float)$price,
                        'purchase_edit',
                        $purchase->invoice_no,
                        (int)$branchId,
                        auth()->id(),
                        $purchase->purchase_date ?? now(),
                        true
                    );

                    // --- 2. APPLY NEW STOCKS (for local purchases) ---
                    if ($shouldUpdateStock) {
                        $newIpp = (float)($itemsPerPieces[$i] ?? 0);
                        if ($newIpp <= 0) {
                            $newProd = Product::find($pid);
                            $newIpp = (float)($newProd?->piece_per_pack ?? 1);
                        }
                        $newMult = $newIpp > 1 ? $newIpp : 1;
                        $newStockDelta = \App\Models\Product::parseCartonQtyToPieces($qtys[$i] ?? $qty, $newIpp);

                        $this->upsertStocks((int)$pid, +$newStockDelta, $branchId, (int)$itemWarehouse, $variantId);
                        
                        DB::table('stock_movements')->insert([
                            'product_id' => (int)$pid,
                            'variant_id' => $variantId,
                            'branch_id'  => $branchId,
                            'type'       => 'in',
                            'qty'        => $newStockDelta,
                            'ref_type'   => 'PURCHASE_EDIT_ADD',
                            'ref_id'     => $purchase->id,
                            'note'       => 'Reapply new stock during purchase edit',
                            'created_at' => now(),
                            'updated_at' => now(),
                        ]);
                    }

                    $subtotal += $lineTotal;
                    $newMap[$pid] = ($newMap[$pid] ?? 0) + $qty;
                }

                // header update
                $purchase->update([
                    'vendor_id'     => array_key_exists('vendor_id', $validated) ? $validated['vendor_id'] : $purchase->vendor_id,
                    'customer_id'   => array_key_exists('customer_id', $validated) ? $validated['customer_id'] : $purchase->customer_id,
                    'party_type'    => $validated['party_type'] ?? ($validated['vendor_id'] ?? null ? 'vendor' : ($validated['customer_id'] ?? null ? 'customer' : $purchase->party_type)),
                    'branch_id'     => $branchId,
                    'warehouse_id'  => $warehouseId,
                    'purchase_date' => $validated['purchase_date'] ?? $purchase->purchase_date,
                    'invoice_no'        => $validated['invoice_no'] ?? $purchase->invoice_no,
                    'manual_invoice'    => $request->manual_invoice ?? $validated['manual_invoice'] ?? $purchase->manual_invoice,
                    'vendor_invoice_no' => $request->vendor_invoice_no ?? $validated['vendor_invoice_no'] ?? $purchase->vendor_invoice_no,
                    'note'              => $validated['note'] ?? $purchase->note,
                    'transport_name'=> $validated['transport_name'] ?? $purchase->transport_name,
                ]);

                // totals
                $discount  = (float)($request->discount ?? 0);
                $extraCost = (float)($request->extra_cost ?? 0);
                $netAmount = ($subtotal - $discount) + $extraCost;

                $manualInv = trim((string)($request->manual_invoice ?? $validated['manual_invoice'] ?? $purchase->manual_invoice ?? ''));
                $checkVendorId = array_key_exists('vendor_id', $validated) ? $validated['vendor_id'] : $purchase->vendor_id;
                if ($manualInv !== '' && $checkVendorId && $request->input('confirm_duplicate') !== '1') {
                    $dup = $this->findDuplicatePurchase((int)$branchId, (int)$checkVendorId, $manualInv, (float)$netAmount, (int)$purchase->id);
                    if ($dup) {
                        $msg = "Duplicate Bill Warning: Vendor ke liye Bill #{$manualInv} (Amount: " . number_format($netAmount, 2) . ") pehle se {$dup->invoice_no} (Date: {$dup->purchase_date}) mein maujood hai. Agar waqai dobara save karna hai to 'Confirm Duplicate Bill' check karke submit karein.";
                        session()->flash('duplicate_warning', $msg);
                        throw \Illuminate\Validation\ValidationException::withMessages(['manual_invoice' => $msg]);
                    }
                }

                // ✅ Payment handling (Multiple Accounts)
                [$paymentType, $paymentAccountIds, $paymentAmounts, $paidAmount] = $this->extractAndValidatePayments($request, $validated);

                // ⚠️ Only validate if payment exceeds invoice net total
                if ($paidAmount > $netAmount) {
                    throw new \Exception("Total payment amount ({$paidAmount}) cannot exceed purchase amount ({$netAmount}).");
                }

                $updatedPurchaseDate = $purchase->purchase_date ? \Carbon\Carbon::parse($purchase->purchase_date)->format('Y-m-d') : now()->format('Y-m-d');

                // --- 2. ROLLBACK OLD PAYMENTS (Refund Bank/Cash accounts & delete old ledger/voucher entries) ---
                $invoiceNo = (string)$purchase->invoice_no;
                $candidateVouchers = \App\Models\PaymentVoucher::where(function ($q) use ($invoiceNo) {
                    $q->where('remarks', 'Payment for Purchase Invoice: ' . $invoiceNo)
                      ->orWhere('remarks', 'like', 'Payment for Purchase Invoice: ' . $invoiceNo . ' (%')
                      ->orWhere('reference_no', $invoiceNo)
                      ->orWhere('reference_no', 'like', '%"' . $invoiceNo . '"%');
                })->get();

                $oldVouchers = $candidateVouchers->filter(function ($v) use ($invoiceNo) {
                    $refs = \App\Services\VoucherService::safeDecodeArray($v->reference_no);
                    if (in_array($invoiceNo, array_map('strval', $refs), true)) {
                        return true;
                    }
                    return str_starts_with((string)$v->remarks, 'Payment for Purchase Invoice: ' . $invoiceNo);
                });

                $affectedAccountIds = [];
                foreach ($oldVouchers as $oldVoucher) {
                    $aleQuery = \App\Models\AccountLedgerEntry::where('voucher_type', 'payment')
                        ->where('voucher_no', $oldVoucher->pvid);
                    $affectedAccountIds = array_merge(
                        $affectedAccountIds,
                        (clone $aleQuery)->pluck('account_id')->toArray()
                    );
                    $aleQuery->delete();
                    $oldVoucher->delete();
                }

                foreach (array_unique(array_filter(array_map('intval', $affectedAccountIds))) as $accId) {
                    \App\Models\AccountLedgerEntry::recalculateRunningBalance($accId);
                }

                // Delete old vendor ledger entries for payment
                \App\Models\VendorLedger::where('reference_id', $purchase->id)
                    ->where('transaction_type', 'payment')
                    ->delete();

                $dueAmount = $netAmount - $paidAmount;

                $purchase->update([
                    'subtotal'    => $subtotal,
                    'discount'    => $discount,
                    'extra_cost'  => $extraCost,
                    'net_amount'  => $netAmount,
                    'paid_amount' => $paidAmount,
                    'due_amount'  => $dueAmount,
                ]);

                // --- 3. POST NEW PAYMENTS (if Pay Now is active) ---
                if ($paymentType === 'pay_now' && !empty($paymentAccountIds) && $paidAmount > 0) {
                    $rowAccountHeads = [];
                    foreach ($paymentAccountIds as $accId) {
                        $sourceAccount = \App\Models\Account::find($accId);
                        $rowAccountHeads[] = $sourceAccount?->head_id ?? 1;
                    }
                    $pvid = \App\Models\PaymentVoucher::generateInvoiceNo();

                    // Determine voucher branch: prefer paying account's branch, fallback to purchase branch, fallback to auth branch
                    $voucherBranchId = (int)$branchId;
                    if (!empty($paymentAccountIds)) {
                        $firstAcc = \App\Models\Account::find($paymentAccountIds[0]);
                        if ($firstAcc && $firstAcc->branch_id) {
                            $voucherBranchId = (int)$firstAcc->branch_id;
                        }
                    }
                    if (empty($voucherBranchId) && Auth::check() && Auth::user()->branch_id) {
                        $voucherBranchId = (int)Auth::user()->branch_id;
                    }

                    $discountsArray = array_fill(0, count($paymentAccountIds), 0);
                    $purchaseDateYmd = $purchase->purchase_date ? \Carbon\Carbon::parse($purchase->purchase_date)->format('Y-m-d') : now()->format('Y-m-d');

                    // Create payment voucher first so ALE rows always receive valid voucher_id
                    $pv = \App\Models\PaymentVoucher::create([
                        'pvid'                => $pvid,
                        'branch_id'           => $voucherBranchId ?? 1,
                        'receipt_date'        => $purchaseDateYmd,
                        'entry_date'          => now()->format('Y-m-d'),
                        'type'                => $purchase->vendor_id ? 'vendor' : 'local_market',
                        'party_id'            => $purchase->vendor_id,
                        'remarks'             => 'Payment for Purchase Invoice: ' . $purchase->invoice_no,
                        'narration_id'        => json_encode(['1']),
                        'reference_no'        => json_encode([$purchase->invoice_no]),
                        'row_account_head'    => json_encode($rowAccountHeads),
                        'row_account_id'      => json_encode($paymentAccountIds),
                        'discount_value'      => json_encode($discountsArray),
                        'amount'              => json_encode($paymentAmounts),
                        'total_amount'        => $paidAmount,
                        'status'              => 'active',
                        'processed'           => true,
                    ]);

                    foreach ($paymentAccountIds as $index => $accId) {
                        $amt = $paymentAmounts[$index];
                        $sourceAccount = \App\Models\Account::find($accId);
                        if ($sourceAccount) {
                            \App\Services\VoucherService::postLedgerEntry(
                                (int)$accId,
                                'payment',
                                $pvid,
                                $pv->id,
                                $purchaseDateYmd,
                                'Payment for Purchase Invoice: ' . $purchase->invoice_no,
                                0,
                                (float)$amt,
                                auth()->id(),
                                true,
                                true
                            );

                            // Post to vendor ledger for payment (temporary running balance, recalculated below)
                            if ($purchase->vendor_id) {
                                \App\Models\VendorLedger::create([
                                    'vendor_id'        => $purchase->vendor_id,
                                    'branch_id'        => $branchId,
                                    'admin_or_user_id' => auth()->id(),
                                    'transaction_type' => 'payment',
                                    'reference_id'     => $purchase->id,
                                    'transaction_date' => $purchaseDateYmd,
                                    'description'      => "Payment for Purchase #{$purchase->invoice_no} (via {$sourceAccount->title}) [{$pvid}]",
                                    'opening_balance'  => 0,
                                    'previous_balance' => 0,
                                    'debit_amount'     => $amt,
                                    'closing_balance'  => 0,
                                ]);
                            }
                        }
                    }
                }

                // Sync VendorRemaining records
                if ($purchase->vendor_id) {
                    // Delete VendorRemaining for products that were completely removed
                    \App\Models\VendorRemaining::where('purchase_id', $purchase->id)
                        ->whereNotIn('product_id', $submittedPids)
                        ->delete();

                    // For existing and new products, upsert VendorRemaining
                    $isLocal = ($purchase->purchase_type === 'local');
                    $isReceived = ($isLinkedToGatepass || $isLocal);

                    foreach ($pids as $i => $pid) {
                        $pid = (int)$pid;
                        $qty = (float)($qtys[$i] ?? 0);
                        if (!$pid || $qty <= 0) continue;

                        $existingVR = \App\Models\VendorRemaining::where('purchase_id', $purchase->id)
                            ->where('product_id', $pid)
                            ->first();

                        if ($existingVR) {
                            $newReceived = $existingVR->received_qty;
                            $newRemaining = $qty - $newReceived;
                            $existingVR->update([
                                'ordered_qty'   => $qty,
                                'remaining_qty' => max(0, $newRemaining),
                                'status'        => $newRemaining <= 0 ? 'completed' : ($newReceived > 0 ? 'partial' : 'pending'),
                            ]);
                        } else {
                            \App\Models\VendorRemaining::create([
                                'purchase_id'   => $purchase->id,
                                'vendor_id'     => $purchase->vendor_id,
                                'product_id'    => $pid,
                                'warehouse_id'  => $warehouseId ?: null,
                                'ordered_qty'   => $qty,
                                'received_qty'  => $isReceived ? $qty : 0,
                                'remaining_qty' => $isReceived ? 0 : $qty,
                                'status'        => $isReceived ? 'completed' : 'pending',
                            ]);
                        }
                    }
                }

                // --- 3. SYNC VENDOR LEDGER & RECALCULATE RUNNING BALANCES ---
                $newVendorId = $validated['vendor_id'] ?? null;
                
                // Find if there is an existing VendorLedger entry for this purchase
                $ledgerEntry = \App\Models\VendorLedger::where('reference_id', $purchase->id)
                    ->where('transaction_type', 'purchase')
                    ->first();

                if (!$ledgerEntry) {
                    $ledgerEntry = \App\Models\VendorLedger::where('vendor_id', $purchase->vendor_id)
                        ->where('description', 'LIKE', "%#{$purchase->invoice_no}%")
                        ->orderBy('id', 'desc')
                        ->first();
                }

                if ($newVendorId) {
                    if ($ledgerEntry) {
                        $oldVendorId = $ledgerEntry->vendor_id;
                        
                        $ledgerEntry->vendor_id = $newVendorId;
                        $ledgerEntry->branch_id = $branchId;
                        $ledgerEntry->credit_amount = $netAmount;
                        $ledgerEntry->debit_amount = 0;
                        $ledgerEntry->description = "Purchase Invoice #{$purchase->invoice_no}";
                        $ledgerEntry->transaction_date = $purchase->purchase_date ?? now();
                        $ledgerEntry->save();

                        if ($oldVendorId != $newVendorId) {
                            $this->recalculateLedgerBalances($oldVendorId);
                        }
                        
                        $this->recalculateLedgerBalances($newVendorId);
                    } else {
                        \App\Services\VendorLedgerService::recordPurchase(
                            vendorId: $newVendorId,
                            amount: $netAmount,
                            purchaseId: $purchase->id,
                            description: "Purchase Invoice #{$purchase->invoice_no}"
                        );
                        $this->recalculateLedgerBalances($newVendorId);
                    }
                } else {
                    if ($ledgerEntry) {
                        $oldVendorId = $ledgerEntry->vendor_id;
                        $ledgerEntry->delete();
                        $this->recalculateLedgerBalances($oldVendorId);
                    }
                }
            });

            return redirect()->route('Purchase.home')->with('success', 'Purchase updated successfully!' . $this->formatBackdateNotice($updatedPurchaseDate, 'ledger'));
        } catch (\Illuminate\Validation\ValidationException $e) {
            throw $e;
        } catch (\Exception $e) {
            return back()->withInput()->with('error', $e->getMessage());
        }
    }



    public function destroy($id)
    {
        try {
            DB::transaction(function () use ($id) {
                $purchase = Purchase::with('items')->findOrFail($id);
                $this->reverseAndDeletePurchase($purchase, 'PURCHASE_DELETE', 'Delete purchase (reverse)');
            });

            return redirect()->back()->with('success', 'Purchase deleted successfully.');
        } catch (\RuntimeException $e) {
            return redirect()->back()->with('error', $e->getMessage());
        }
    }

    /**
     * Void a Purchase Invoice and atomically reverse all stock, PO, payment vouchers,
     * account ledger balances, gatepass links, and vendor ledger entries.
     */
    public function voidPurchase(Request $request, $id)
    {
        try {
            $invoiceNo = '';
            DB::transaction(function () use ($id, &$invoiceNo) {
                $purchase = Purchase::with('items')->findOrFail($id);
                $invoiceNo = $purchase->formatted_invoice ?? $purchase->invoice_no ?? ('#' . $purchase->id);
                $this->reverseAndDeletePurchase($purchase, 'PURCHASE_VOID', 'Void purchase (reverse)');
            });

            $msg = "Purchase invoice {$invoiceNo} has been voided and all stock, ledger, and payment entries have been reversed.";
            if ($request->ajax() || $request->wantsJson()) {
                return response()->json(['success' => true, 'message' => $msg]);
            }
            return redirect()->back()->with('success', $msg);
        } catch (\RuntimeException $e) {
            if ($request->ajax() || $request->wantsJson()) {
                return response()->json(['success' => false, 'message' => $e->getMessage()], 422);
            }
            return redirect()->back()->with('error', $e->getMessage());
        } catch (\Throwable $e) {
            if ($request->ajax() || $request->wantsJson()) {
                return response()->json(['success' => false, 'message' => 'Failed to void invoice: ' . $e->getMessage()], 500);
            }
            return redirect()->back()->with('error', 'Failed to void invoice: ' . $e->getMessage());
        }
    }

    /**
     * Reverse all side-effects of a Purchase Invoice and remove the invoice record.
     */
    private function reverseAndDeletePurchase(Purchase $purchase, string $refType = 'PURCHASE_VOID', string $note = 'Void purchase (reverse)'): void
    {
        if (\App\Models\PurchaseReturn::where('purchase_id', $purchase->id)->exists()) {
            throw new \RuntimeException('Cannot void this purchase invoice because a Purchase Return already exists against it.');
        }

        $branchId    = (int)($purchase->branch_id ?? 1);
        $warehouseId = (int)($purchase->warehouse_id);

        // 1. Gatepass check: unlink if linked, otherwise reverse stock only if stock was added
        $isLinkedToGatepass = \App\Models\InwardGatepass::where('purchase_id', $purchase->id)->exists();

        if ($isLinkedToGatepass) {
            \App\Models\InwardGatepass::where('purchase_id', $purchase->id)->update([
                'purchase_id' => null,
                'status'      => 'pending',
                'updated_at'  => now(),
            ]);
        } else {
            $hasPurchaseMovement = DB::table('stock_movements')
                ->where('ref_type', 'PURCHASE')
                ->where('ref_id', $purchase->id)
                ->exists();

            $stockAddedOnPurchase = $hasPurchaseMovement || ($purchase->purchase_type === 'local');

            if ($stockAddedOnPurchase) {
                $movs = [];
                $now = now();

                foreach ($purchase->items as $it) {
                    $pid = (int)$it->product_id;
                    $itemWarehouse = $it->warehouse_id ?: $warehouseId;

                    $itIpp = (float)($it->item_per_piece ?? 0);
                    if ($itIpp <= 0) {
                        $itProd = Product::find($pid);
                        $itIpp = (float)($itProd?->piece_per_pack ?? 1);
                    }
                    $itStockDelta = \App\Models\Product::parseCartonQtyToPieces($it->qty, $itIpp);

                    $movs[] = [
                        'product_id' => $pid,
                        'variant_id' => $it->variant_id,
                        'branch_id'  => $branchId,
                        'type'       => 'out',
                        'qty'        => $itStockDelta,
                        'ref_type'   => $refType,
                        'ref_id'     => $purchase->id,
                        'note'       => $note,
                        'created_at' => $now,
                        'updated_at' => $now,
                    ];

                    $this->upsertStocks($pid, -$itStockDelta, $branchId, (int)$itemWarehouse, $it->variant_id);
                }

                if (!empty($movs)) {
                    DB::table('stock_movements')->insert($movs);
                }
            }
        }

        // 2. Reverse Purchase Order quantities & status if linked
        if (!empty($purchase->purchase_order_id)) {
            $po = \App\Models\PurchaseOrder::find($purchase->purchase_order_id);
            if ($po) {
                foreach ($purchase->items as $it) {
                    $poItem = \App\Models\PurchaseOrderItem::where('purchase_order_id', $po->id)
                        ->where('product_id', $it->product_id)
                        ->first();
                    if ($poItem) {
                        $newReceived = max(0, (float)$poItem->received_qty - (float)$it->qty);
                        $newRemaining = max(0, (float)$poItem->ordered_qty - $newReceived);
                        $poItem->update([
                            'received_qty'  => $newReceived,
                            'remaining_qty' => $newRemaining,
                            'status'        => $newReceived >= (float)$poItem->ordered_qty
                                ? 'completed'
                                : ($newReceived > 0 ? 'partial' : 'pending'),
                        ]);
                    }
                }
                $allItems = \App\Models\PurchaseOrderItem::where('purchase_order_id', $po->id)->get();
                $allCompleted = $allItems->count() > 0 && $allItems->every(fn($i) => (float)$i->remaining_qty <= 0);
                $anyReceived  = $allItems->some(fn($i) => (float)$i->received_qty > 0);
                $po->update([
                    'status' => $allCompleted ? 'completed' : ($anyReceived ? 'partial' : 'pending'),
                ]);
            }
        }

        // 3. Clean linked Payment Vouchers and Account Ledger entries for this purchase
        $invoiceNo = (string)$purchase->invoice_no;
        $candidateVouchers = \App\Models\PaymentVoucher::where(function ($q) use ($invoiceNo) {
            $q->where('remarks', 'Payment for Purchase Invoice: ' . $invoiceNo)
              ->orWhere('remarks', 'like', 'Payment for Purchase Invoice: ' . $invoiceNo . ' (%')
              ->orWhere('reference_no', $invoiceNo)
              ->orWhere('reference_no', 'like', '%"' . $invoiceNo . '"%');
        })->get();

        $linkedVouchers = $candidateVouchers->filter(function ($v) use ($invoiceNo) {
            $refs = \App\Services\VoucherService::safeDecodeArray($v->reference_no);
            if (in_array($invoiceNo, array_map('strval', $refs), true)) {
                return true;
            }
            return str_starts_with((string)$v->remarks, 'Payment for Purchase Invoice: ' . $invoiceNo);
        });

        $affectedAleAccountIds = [];
        foreach ($linkedVouchers as $lv) {
            $aleQ = \App\Models\AccountLedgerEntry::where('voucher_type', 'payment')
                ->where(function ($q) use ($lv) {
                    $q->where('voucher_no', $lv->pvid)
                      ->orWhere('voucher_id', $lv->id);
                });
            $affectedAleAccountIds = array_merge($affectedAleAccountIds, (clone $aleQ)->pluck('account_id')->toArray());
            $aleQ->delete();
            $lv->delete();
        }
        foreach (array_unique(array_filter(array_map('intval', $affectedAleAccountIds))) as $accId) {
            \App\Models\AccountLedgerEntry::recalculateRunningBalance($accId);
        }

        // 4. Sync Vendor Ledger: delete only entries created by this purchase and recalculate
        $ledgerEntries = \App\Models\VendorLedger::where('reference_id', $purchase->id)
            ->whereIn('transaction_type', ['purchase', 'payment'])
            ->get();
        $affectedVendorIds = [];
        foreach ($ledgerEntries as $le) {
            $affectedVendorIds[] = $le->vendor_id;
            $le->delete();
        }
        foreach (array_unique($affectedVendorIds) as $vId) {
            $this->recalculateLedgerBalances($vId);
        }

        // 5. Soft-delete Purchase; keep items intact when voided so Voided Invoices can be viewed for reference
        if ($refType !== 'PURCHASE_VOID') {
            $purchase->items()->delete();
        }
        $purchase->delete();
    }

    /**
     * List all Voided (soft-deleted) Purchase Invoices for reference.
     */
    public function voidedIndex()
    {
        $isSuperAdmin = Auth::check() && Auth::user()->hasRole('super admin');
        $query = Purchase::onlyTrashed()
            ->with(['branch', 'vendor', 'warehouse', 'customer'])
            ->orderByDesc('deleted_at');

        if (!$isSuperAdmin) {
            $allowedBranchIds = $this->allowedBranches('purchase.view');
            $query->whereIn('branch_id', $allowedBranchIds);
        }

        $voidedPurchases = $query->get();
        $showBranchColumn = $isSuperAdmin || (count($this->allowedBranches('purchase.view')) > 1);

        return view('admin_panel.purchase.voided', compact('voidedPurchases', 'showBranchColumn'));
    }

    /**
     * Show a single Voided Purchase Invoice for reference only.
     */
    public function voidedShow($id)
    {
        $purchase = Purchase::onlyTrashed()
            ->with(['items.product.unit', 'items.product.brand', 'branch', 'vendor', 'warehouse', 'customer'])
            ->findOrFail($id);

        $fallbackMovements = collect();
        if ($purchase->items->isEmpty()) {
            $movs = DB::table('stock_movements')
                ->leftJoin('products', 'products.id', '=', 'stock_movements.product_id')
                ->where('stock_movements.ref_id', $purchase->id)
                ->whereIn('stock_movements.ref_type', ['PURCHASE_VOID', 'PURCHASE_DELETE'])
                ->select('products.item_name', 'products.model', 'stock_movements.qty')
                ->get();

            if ($movs->isEmpty()) {
                $movs = DB::table('stock_movements')
                    ->leftJoin('products', 'products.id', '=', 'stock_movements.product_id')
                    ->where('stock_movements.ref_id', $purchase->id)
                    ->where('stock_movements.ref_type', 'PURCHASE')
                    ->select('products.item_name', 'products.model', 'stock_movements.qty')
                    ->get();
            }
            $fallbackMovements = $movs;
        }

        return view('admin_panel.purchase.voided_show', compact('purchase', 'fallbackMovements'));
    }



    public function Invoice($id)
    {
        // ✅ Load relations to display in invoice header
        $purchase   = Purchase::with(['items.product', 'branch', 'vendor', 'warehouse', 'inwardGatepasses'])->findOrFail($id);
        $Vendor     = Vendor::where('branch_id', $purchase->branch_id)->get();
        $isSuperAdmin = Auth::check() && Auth::user()->hasRole('super admin');
        if ($isSuperAdmin) {
            $Warehouse = Warehouse::all();
        } else {
            $allowedBranchIds = $this->allowedBranches('purchase.view');
            $Warehouse = Warehouse::whereHas('branches', function ($q) use ($allowedBranchIds) {
                $q->whereIn('branches.id', $allowedBranchIds);
            })->get();
        }

        // Fetch all payment vouchers linked to this purchase invoice
        $paymentVouchers = \App\Models\PaymentVoucher::where(function($q) use ($purchase) {
            $q->where('reference_no', 'LIKE', '%' . $purchase->invoice_no . '%')
              ->orWhere('remarks', 'LIKE', '%' . $purchase->invoice_no . '%');
        })->orderBy('id', 'asc')->get();

        $paymentHistory = [];
        foreach ($paymentVouchers as $pv) {
            $accIds = json_decode($pv->row_account_id, true) ?? [];
            $amounts = json_decode($pv->amount, true) ?? [];
            if (is_array($accIds)) {
                foreach ($accIds as $idx => $accId) {
                    $account = \App\Models\Account::find($accId);
                    $paymentHistory[] = [
                        'voucher_no'   => $pv->pvid ?? ('PV-' . str_pad($pv->id, 4, '0', STR_PAD_LEFT)),
                        'date'         => $pv->receipt_date ?? $pv->entry_date ?? ($pv->created_at ? $pv->created_at->format('Y-m-d') : now()->format('Y-m-d')),
                        'account_name' => $account ? ($account->title . ' (' . ($account->head->name ?? $account->head->title ?? 'Account') . ')') : 'Payment Account',
                        'amount'       => (float)($amounts[$idx] ?? 0),
                        'remarks'      => $pv->remarks,
                    ];
                }
            }
        }

        // Fetch bank accounts with live balances for the payment modal
        $bankAccounts = $this->getAccountsWithLiveBalances($purchase->branch_id, $isSuperAdmin);

        return view('admin_panel.purchase.Invoice', compact('purchase', 'Vendor', 'Warehouse', 'paymentVouchers', 'paymentHistory', 'bankAccounts'));
    }

    /**
     * Render 80mm Thermal POS print view for a Purchase Invoice.
     */
    public function thermalInvoice($id)
    {
        $purchase = Purchase::with(['items.product.unit', 'branch', 'vendor', 'warehouse'])->findOrFail($id);
        return view('admin_panel.purchase.thermal_invoice', compact('purchase'));
    }





    // purchase_reutun



    public function showReturnForm($id)
    {
        $purchase = Purchase::with(['vendor', 'warehouse', 'branch.warehouses', 'items.product'])->findOrFail($id);
        $Vendor = \App\Models\Vendor::where('branch_id', $purchase->branch_id)->get();
        if (Auth::check() && Auth::user()->hasRole('super admin')) {
            $Warehouse = \App\Models\Warehouse::all();
        } else {
            $allowedBranchIds = $this->allowedBranches('purchase.view');
            $Warehouse = \App\Models\Warehouse::whereHas('branches', function ($q) use ($allowedBranchIds) {
                $q->whereIn('branches.id', $allowedBranchIds);
            })->get();
        }

        $branchWarehouses = $purchase->branch
            ? $purchase->branch->warehouses->sortBy('warehouse_name')->values()
            : collect();

        $branchId = (int)($purchase->branch_id ?? 1);
        $productIds = $purchase->items->pluck('product_id')->unique()->filter()->values();
        $locationStockMap = [];
        foreach ($productIds as $pid) {
            $pid = (int)$pid;
            $shopSnap = \App\Services\StockGuardService::inspectLocationStock($pid, $branchId, null, null, false);
            $locationStockMap[$pid] = [
                'shop' => round((float)($shopSnap['available_loc'] ?? 0), 4),
                'warehouses' => [],
            ];
            foreach ($branchWarehouses as $wh) {
                $whSnap = \App\Services\StockGuardService::inspectLocationStock($pid, $branchId, (int)$wh->id, null, false);
                $locationStockMap[$pid]['warehouses'][(string)$wh->id] = round((float)($whSnap['available_loc'] ?? 0), 4);
            }
        }

        // Fetch already returned quantities for this purchase's products
        $alreadyReturned = \App\Models\PurchaseReturnItem::whereHas('purchaseReturn', function($q) use ($id) {
            $q->where('purchase_id', $id);
        })
        ->select('product_id', \DB::raw('SUM(qty) as total_returned'))
        ->groupBy('product_id')
        ->pluck('total_returned', 'product_id')
        ->toArray();

        return view('admin_panel.purchase.purchase_return.create', compact('purchase', 'Vendor', 'Warehouse', 'branchWarehouses', 'locationStockMap', 'alreadyReturned'));
    }

    // store return
    public function storeReturn(Request $request)
    {
        $validated = $request->validate([
            'vendor_id'            => 'required|exists:vendors,id',
            'purchase_id'          => 'required|exists:purchases,id',
            'return_location_type' => 'nullable|in:shop,warehouse',
            'warehouse_id'         => 'nullable|exists:warehouses,id',
            'return_date'          => 'required|date',
            'return_reason'        => 'nullable|string|max:255',
            'transport'            => 'nullable|string|max:255',
            'vehicle_no'           => 'nullable|string|max:255',
            'driver_name'          => 'nullable|string|max:255',
            'delivery_person'      => 'nullable|string|max:255',
            'remarks'              => 'nullable|string',
            'product_id'           => 'required|array',
            'product_id.*'         => 'required|exists:products,id',
            'qty'                  => 'required|array',
            'qty.*'                => 'required|numeric|min:0',
            'price'                => 'required|array',
            'price.*'              => 'required|numeric|min:0',
            'unit'                 => 'required|array',
            'unit.*'               => 'required|string',
            'item_disc'            => 'nullable|array',
            'item_disc.*'          => 'nullable|numeric|min:0',
            'discount'             => 'nullable|numeric|min:0',
        ]);

        $purchase = Purchase::with(['items', 'branch.warehouses'])->findOrFail($validated['purchase_id']);

        $locationType = $validated['return_location_type']
            ?? (!empty($validated['warehouse_id']) ? 'warehouse' : 'shop');

        $selectedWarehouseId = null;
        if ($locationType === 'warehouse') {
            if (empty($validated['warehouse_id'])) {
                return redirect()->back()
                    ->withErrors(['warehouse_id' => 'Please select a warehouse for the purchase return.'])
                    ->withInput();
            }
            $selectedWarehouseId = (int)$validated['warehouse_id'];
            if ($purchase->branch_id && $purchase->branch) {
                $branchWarehouseIds = $purchase->branch->warehouses->pluck('id')->map(fn($id) => (int)$id)->toArray();
                if (!in_array($selectedWarehouseId, $branchWarehouseIds, true)) {
                    return redirect()->back()
                        ->withErrors(['warehouse_id' => 'Selected warehouse does not belong to the purchase invoice branch.'])
                        ->withInput();
                }
            }
        }

        // Check if there are any products to return
        $hasReturn = false;
        foreach ($validated['qty'] as $qty) {
            if ((float)$qty > 0) {
                $hasReturn = true;
                break;
            }
        }
        if (!$hasReturn) {
            return redirect()->back()->withErrors(['error' => 'Please enter a quantity greater than 0 for at least one item.'])->withInput();
        }

        // Calculate already returned quantities
        $alreadyReturned = \App\Models\PurchaseReturnItem::whereHas('purchaseReturn', function($q) use ($purchase) {
            $q->where('purchase_id', $purchase->id);
        })
        ->select('product_id', \DB::raw('SUM(qty) as total_returned'))
        ->groupBy('product_id')
        ->pluck('total_returned', 'product_id')
        ->toArray();

        // Calculate purchased quantities
        $purchasedQty = $purchase->items->groupBy('product_id')->map(function($group) {
            return $group->sum('qty');
        })->toArray();

        // Validate quantities against limits
        foreach ($validated['product_id'] as $index => $productId) {
            $qty = (float)$validated['qty'][$index];
            if ($qty <= 0) continue;

            $origQty = (float)($purchasedQty[$productId] ?? 0);
            $returnedQty = (float)($alreadyReturned[$productId] ?? 0);
            $remainingQty = $origQty - $returnedQty;

            if ($qty > $remainingQty) {
                return redirect()->back()->withErrors(['error' => "Cannot return more than the remaining quantity for product ID: {$productId}. Remaining: {$remainingQty}, Attempted: {$qty}"])->withInput();
            }
        }

        try {
            \DB::transaction(function () use ($validated, $purchase, $alreadyReturned, $purchasedQty, $selectedWarehouseId) {
                // Generate Return Invoice #
                $lastReturn = \App\Models\PurchaseReturn::latest()->first();
                $nextInvoice = 'RTN-' . str_pad(($lastReturn ? $lastReturn->id : 0) + 1, 5, '0', STR_PAD_LEFT);

                // Create main return record
                $return = \App\Models\PurchaseReturn::create([
                    'vendor_id'       => $validated['vendor_id'],
                    'purchase_id'     => $purchase->id,
                    'warehouse_id'    => $selectedWarehouseId,
                    'return_invoice'  => $nextInvoice,
                    'return_date'     => $validated['return_date'],
                    'return_reason'   => $validated['return_reason'] ?? null,
                    'transport'       => $validated['transport'] ?? null,
                    'vehicle_no'      => $validated['vehicle_no'] ?? null,
                    'driver_name'     => $validated['driver_name'] ?? null,
                    'delivery_person' => $validated['delivery_person'] ?? null,
                    'bill_amount'     => 0, // calculated below
                    'item_discount'   => 0,
                    'extra_discount'  => $validated['discount'] ?? 0,
                    'net_amount'      => 0,
                    'paid'            => 0,
                    'balance'         => 0,
                    'remarks'         => $validated['remarks'] ?? null,
                ]);

                $subtotal = 0; // Gross subtotal before item discount
                $totalItemDiscount = 0;
                $branchId = (int)($purchase->branch_id ?? 1);
                $warehouseId = $selectedWarehouseId;

                foreach ($validated['product_id'] as $index => $productId) {
                    $qty   = (float)$validated['qty'][$index];
                    if ($qty <= 0) continue;

                    $price = (float)$validated['price'][$index];
                    $disc  = (float)($validated['item_disc'][$index] ?? 0);
                    $unit  = $validated['unit'][$index];
                    
                    $lineTotal = ($price * $qty) - $disc;

                    \App\Models\PurchaseReturnItem::create([
                        'purchase_return_id' => $return->id,
                        'product_id'         => $productId,
                        'qty'                => $qty,
                        'price'              => $price,
                        'item_discount'      => $disc,
                        'unit'               => $unit,
                        'line_total'         => $lineTotal,
                    ]);

                    $retProd = Product::find($productId);
                    $retIpp = (float)($retProd?->piece_per_pack ?? 1);
                    $retStockDelta = \App\Models\Product::parseCartonQtyToPieces($qty, $retIpp);

                    // Deduct warehouse/shop and branch stock (allows negative stock on purchase return)
                    $this->deductPurchaseReturnStock(
                        productId: (int)$productId,
                        branchId: $branchId,
                        warehouseId: $warehouseId,
                        qtyPieces: (float)$retStockDelta
                    );

                    // Add Stock Movement
                    \DB::table('stock_movements')->insert([
                        'product_id' => (int)$productId,
                        'branch_id'  => $branchId,
                        'type'       => 'out',
                        'qty'        => $retStockDelta,
                        'ref_type'   => 'PURCHASE_RETURN',
                        'ref_id'     => $return->id,
                        'note'       => "Purchase Return Invoice #{$nextInvoice} against Purchase Invoice #{$purchase->invoice_no}",
                        'created_at' => now(),
                        'updated_at' => now(),
                    ]);

                    $subtotal += ($price * $qty);
                    $totalItemDiscount += $disc;
                }

                $extraDisc = (float)($validated['discount'] ?? 0);
                $netAmount = ($subtotal - $totalItemDiscount) - $extraDisc;

                $return->update([
                    'bill_amount'   => $subtotal,
                    'item_discount' => $totalItemDiscount,
                    'net_amount'    => $netAmount,
                    'balance'       => $netAmount,
                ]);

                // Update Vendor Ledger (via ERP standard Credit Note)
                \App\Services\VendorLedgerService::recordCreditNote(
                    vendorId: $validated['vendor_id'],
                    amount: $netAmount,
                    referenceId: $return->id,
                    description: "Purchase Return Invoice #{$nextInvoice} against Purchase Invoice #{$purchase->invoice_no}"
                );

                // Recalculate Vendor Ledger balances
                $this->recalculateLedgerBalances($validated['vendor_id']);
            });
        } catch (\App\Exceptions\InsufficientStockException $e) {
            return redirect()->back()->with('error', $e->getMessage())->withErrors(['error' => $e->getMessage()])->withInput();
        }

        return redirect()->route('purchase.return.index')->with('success', 'Purchase return successfully created.');
    }

    /**
     * Deduct stock for a purchase return at the selected Shop (warehouseId = null)
     * or Warehouse, allowing negative balances when stock is not yet recorded there.
     */
    private function deductPurchaseReturnStock(int $productId, int $branchId, ?int $warehouseId, float $qtyPieces): void
    {
        $req = round($qtyPieces, 4);
        if ($req <= 0) {
            return;
        }

        $whId = \App\Services\StockGuardService::normalizeWarehouseId($warehouseId);

        $wsQuery = WarehouseStock::lockForUpdate()
            ->where('product_id', $productId)
            ->where('branch_id', $branchId)
            ->whereNull('variant_id');

        if ($whId !== null) {
            $wsQuery->where('warehouse_id', $whId);
        } else {
            $wsQuery->where(function ($q) {
                $q->whereNull('warehouse_id')->orWhere('warehouse_id', 0);
            });
        }

        $ws = $wsQuery->first();
        if ($ws) {
            $ws->quantity = round((float) $ws->quantity - $req, 4);
            $ws->save();
        } else {
            WarehouseStock::create([
                'product_id'   => $productId,
                'variant_id'   => null,
                'branch_id'    => $branchId,
                'warehouse_id' => $whId,
                'quantity'     => round(0.0 - $req, 4),
                'remarks'      => 'Created via Purchase Return',
            ]);
        }

        $mainStock = Stock::lockForUpdate()
            ->where('product_id', $productId)
            ->where('branch_id', $branchId)
            ->whereNull('variant_id')
            ->first();

        if ($mainStock) {
            $mainStock->qty = round((float) $mainStock->qty - $req, 4);
            $mainStock->save();
        } else {
            $branchTotal = round((float) WarehouseStock::where('product_id', $productId)
                ->where('branch_id', $branchId)
                ->whereNull('variant_id')
                ->sum('quantity'), 4);

            Stock::create([
                'product_id'   => $productId,
                'variant_id'   => null,
                'branch_id'    => $branchId,
                'qty'          => $branchTotal,
                'reserved_qty' => 0,
            ]);
        }
    }

    public function purchaseReturnIndex()
    {
        $returns = \App\Models\PurchaseReturn::with(['vendor', 'warehouse'])->latest()->get();
        return view('admin_panel.purchase.purchase_return.index', compact('returns'));
    }

    public function editPurchaseReturn($id)
    {
        $isAdmin = Auth::check() && Auth::user()->hasAnyRole(['super admin', 'Super Admin', 'admin', 'Admin']);
        if (!$isAdmin) {
            abort(403, 'Only Admin / Super Admin can edit purchase return rates.');
        }

        $return = \App\Models\PurchaseReturn::with(['vendor', 'warehouse', 'purchase', 'items.product'])->findOrFail($id);
        $branchId = $return->purchase?->branch_id ?? Auth::user()->branch_id ?? null;
        $accounts = \App\Models\Account::when($branchId, fn($q) => $q->where('branch_id', $branchId))->orderBy('title')->get();

        $existingRefunds = DB::table('account_ledger_entries')
            ->where('voucher_type', 'receipt')
            ->where('voucher_id', $return->id)
            ->where('voucher_no', $return->return_invoice)
            ->select('id', 'account_id', 'debit as amount')
            ->get();

        $currentRefundType = ($existingRefunds->isNotEmpty() || (float)($return->paid ?? 0) > 0) ? 'cash' : 'credit';

        return view('admin_panel.purchase.purchase_return.edit', compact('return', 'accounts', 'existingRefunds', 'currentRefundType'));
    }

    public function updatePurchaseReturn(Request $request, $id)
    {
        $isAdmin = Auth::check() && Auth::user()->hasAnyRole(['super admin', 'Super Admin', 'admin', 'Admin']);
        if (!$isAdmin) {
            abort(403, 'Only Admin / Super Admin can edit purchase return rates.');
        }

        $request->validate([
            'items'          => 'required|array|min:1',
            'items.*.price'  => 'required|numeric|min:0',
            'items.*.disc'   => 'nullable|numeric|min:0',
            'extra_discount' => 'nullable|numeric|min:0',
            'refund_type'    => 'nullable|in:credit,cash',
            'remarks'        => 'nullable|string|max:500',
        ]);

        $return = \App\Models\PurchaseReturn::with(['items', 'purchase'])->findOrFail($id);
        $changeRefund = $request->filled('refund_type');
        $newRefundType = $changeRefund ? $request->input('refund_type') : null;

        // Calculate new net amount & validate cash refund lines before modifying DB
        $validatedRefundLines = [];
        $totalRefundPaid = 0.0;
        if ($changeRefund && $newRefundType === 'cash') {
            $refundAccountIds = $request->input('refund_account_id', []);
            $refundAmounts    = $request->input('refund_amount', []);
            foreach ($refundAccountIds as $i => $accountId) {
                $amt = (float)($refundAmounts[$i] ?? 0);
                if (!empty($accountId) && $amt > 0) {
                    $validatedRefundLines[] = ['account_id' => (int)$accountId, 'amount' => $amt];
                    $totalRefundPaid += $amt;
                }
            }
            if (empty($validatedRefundLines) || $totalRefundPaid <= 0) {
                return back()->withInput()->with('error', 'Please select at least one Cash/Bank account and enter a valid refund amount.');
            }
        }

        DB::beginTransaction();
        try {
            $subtotal = 0.0;
            $totalItemDiscount = 0.0;
            $itemInputs = $request->input('items', []);

            foreach ($return->items as $item) {
                $inp = $itemInputs[$item->id] ?? null;
                if ($inp === null) {
                    $subtotal += ((float)$item->price * (float)$item->qty);
                    $totalItemDiscount += (float)$item->item_discount;
                    continue;
                }

                $price = max(0.0, (float)($inp['price'] ?? 0));
                $disc  = max(0.0, (float)($inp['disc'] ?? 0));
                $qty   = (float)$item->qty;
                $lineTotal = max(0.0, ($price * $qty) - $disc);

                $item->price         = $price;
                $item->item_discount = $disc;
                $item->line_total    = $lineTotal;
                $item->save();

                $subtotal += ($price * $qty);
                $totalItemDiscount += $disc;
            }

            $extraDiscount = max(0.0, (float)$request->input('extra_discount', 0));
            $netAmount = max(0.0, ($subtotal - $totalItemDiscount) - $extraDiscount);

            if ($changeRefund && $newRefundType === 'cash' && $totalRefundPaid > $netAmount + 0.01) {
                DB::rollBack();
                return back()->withInput()->with('error', 'Total cash refund (Rs. ' . number_format($totalRefundPaid, 2) . ') cannot exceed net return total (Rs. ' . number_format($netAmount, 2) . ').');
            }

            $effectivePaid = $changeRefund
                ? ($newRefundType === 'cash' ? $totalRefundPaid : 0.0)
                : (float)($return->paid ?? 0);

            $return->bill_amount    = $subtotal;
            $return->item_discount  = $totalItemDiscount;
            $return->extra_discount = $extraDiscount;
            $return->net_amount     = $netAmount;
            $return->paid           = $effectivePaid;
            $return->balance        = max(0.0, $netAmount - $effectivePaid);
            if ($request->has('remarks')) {
                $return->remarks = $request->input('remarks');
            }
            $return->save();

            // Update existing Vendor Ledger credit_note row in-place (ZERO double entry!)
            $vendorId = (int)$return->vendor_id;
            $branchId = $return->purchase?->branch_id ?? Auth::user()->branch_id ?? 1;
            $txnDate  = $return->return_date ?: now()->toDateString();
            $txnTs    = \Carbon\Carbon::parse($txnDate)->setTime(12, 0, 0);

            if ($vendorId > 0) {
                $ledgerRow = VendorLedger::where('vendor_id', $vendorId)
                    ->where('transaction_type', 'credit_note')
                    ->where('reference_id', $return->id)
                    ->whereNull('deleted_at')
                    ->first();

                if ($ledgerRow) {
                    $ledgerRow->debit_amount = $netAmount;
                    $ledgerRow->credit_amount = 0;
                    $ledgerRow->save();
                } else {
                    $desc = $return->purchase
                        ? "Purchase Return Invoice #{$return->return_invoice} against Purchase Invoice #{$return->purchase->invoice_no}"
                        : "Direct Purchase Return #{$return->return_invoice}";

                    VendorLedger::create([
                        'vendor_id'        => $vendorId,
                        'branch_id'        => $branchId,
                        'admin_or_user_id' => auth()->id() ?? 1,
                        'transaction_type' => 'credit_note',
                        'reference_id'     => $return->id,
                        'transaction_date' => $txnDate,
                        'description'      => $desc,
                        'opening_balance'  => 0,
                        'previous_balance' => 0,
                        'debit_amount'     => $netAmount,
                        'credit_amount'    => 0,
                        'closing_balance'  => 0,
                        'running_balance'  => 0,
                        'created_at'       => $txnTs,
                    ]);
                }
            }

            // Safely sync Cash Refund account_ledger_entries & vendor_ledgers offset (ZERO double entry!)
            $affectedAccountIds = [];
            if ($changeRefund) {
                $oldAccEntries = DB::table('account_ledger_entries')
                    ->where('voucher_type', 'receipt')
                    ->where('voucher_id', $return->id)
                    ->where('voucher_no', $return->return_invoice)
                    ->get();

                foreach ($oldAccEntries as $ae) {
                    $affectedAccountIds[] = (int)$ae->account_id;
                }

                if ($oldAccEntries->isNotEmpty()) {
                    DB::table('account_ledger_entries')
                        ->whereIn('id', $oldAccEntries->pluck('id')->all())
                        ->delete();
                }

                DB::table('vendor_ledgers')
                    ->where('reference_id', $return->id)
                    ->where('transaction_type', 'Purchase Return Cash Refund')
                    ->delete();

                if ($newRefundType === 'cash' && !empty($validatedRefundLines)) {
                    foreach ($validatedRefundLines as $line) {
                        $accId = $line['account_id'];
                        $refAmt = $line['amount'];
                        $affectedAccountIds[] = $accId;

                        \App\Services\VoucherService::postLedgerEntry(
                            $accId,
                            'receipt',
                            $return->return_invoice,
                            $return->id,
                            $txnDate,
                            "Purchase Return Cash Refund — {$return->return_invoice}",
                            $refAmt,
                            0,
                            auth()->id() ?? 1,
                            true,
                            true
                        );
                    }

                    if ($vendorId > 0 && $totalRefundPaid > 0) {
                        VendorLedger::create([
                            'vendor_id'        => $vendorId,
                            'branch_id'        => $branchId,
                            'admin_or_user_id' => auth()->id() ?? 1,
                            'transaction_type' => 'Purchase Return Cash Refund',
                            'reference_id'     => $return->id,
                            'transaction_date' => $txnDate,
                            'description'      => "Purchase Return Cash Refund #{$return->return_invoice}",
                            'opening_balance'  => 0,
                            'previous_balance' => 0,
                            'debit_amount'     => 0,
                            'credit_amount'    => $totalRefundPaid,
                            'closing_balance'  => 0,
                            'running_balance'  => 0,
                            'created_at'       => $txnTs,
                        ]);
                    }
                }
            }

            if ($vendorId > 0) {
                $this->recalculateLedgerBalances($vendorId);
            }
            foreach (array_unique($affectedAccountIds) as $accId) {
                \App\Models\AccountLedgerEntry::recalculateRunningBalance($accId);
            }

            DB::commit();
            return redirect()->route('purchase.return.index')->with('success', "Purchase Return #{$return->return_invoice} rates, refund settlement & ledgers updated successfully.");
        } catch (\Exception $e) {
            DB::rollBack();
            return back()->withInput()->with('error', 'Failed to update purchase return: ' . $e->getMessage());
        }
    }

    /**
     * Direct Purchase Return form (without invoice reference), mirroring Direct Sale Return.
     */
    public function createDirectReturn()
    {
        $isSuper = Auth::check() && Auth::user()->hasRole('super admin');
        $branches = Branch::with('warehouses')->get();

        if (Auth::check() && !$isSuper) {
            $defaultBranchId = Auth::user()->branch_id ?? optional($branches->first())->id ?? 1;
        } else {
            $defaultBranchId = optional($branches->first())->id ?? 1;
        }

        $branchWarehouseMap = [];
        foreach ($branches as $b) {
            $branchWarehouseMap[$b->id] = $b->warehouses->map(function ($w) {
                return [
                    'id'             => $w->id,
                    'name'           => $w->warehouse_name ?? $w->name,
                    'warehouse_name' => $w->warehouse_name ?? $w->name,
                ];
            })->values()->toArray();
        }

        $vendors = Vendor::when(!$isSuper && $defaultBranchId, function ($q) use ($defaultBranchId) {
            $q->where('branch_id', $defaultBranchId);
        })->orderBy('name')->get();

        $vendorIds = $vendors->pluck('id')->filter()->toArray();
        $latestBalances = [];
        if (!empty($vendorIds)) {
            $latestBalances = VendorLedger::whereIn('id', function ($sub) use ($vendorIds) {
                $sub->selectRaw('MAX(id)')
                    ->from('vendor_ledgers')
                    ->whereIn('vendor_id', $vendorIds)
                    ->whereNull('deleted_at')
                    ->groupBy('vendor_id');
            })->pluck('closing_balance', 'vendor_id');
        }
        $vendors->each(function ($v) use ($latestBalances) {
            $v->closing_balance = isset($latestBalances[$v->id])
                ? (float)$latestBalances[$v->id]
                : (float)($v->opening_balance ?? 0);
        });

        $accounts = \App\Models\Account::where(function ($q) {
            $q->whereIn('status', [1, '1', 'active'])->orWhereNull('status');
        })->whereIn('head_id', [1, 2, 6])
          ->when(!$isSuper && $defaultBranchId, function ($q) use ($defaultBranchId) {
              $q->where(function ($sub) use ($defaultBranchId) {
                  $sub->where('branch_id', $defaultBranchId)->orWhereNull('branch_id');
              });
          })
          ->orderBy('title')
          ->get();

        $accountIds = $accounts->pluck('id')->filter()->toArray();
        $latestAccountBalances = [];
        if (!empty($accountIds)) {
            $latestAccountBalances = \App\Models\AccountLedgerEntry::whereIn('id', function ($sub) use ($accountIds) {
                $sub->selectRaw('MAX(id)')
                    ->from('account_ledger_entries')
                    ->whereIn('account_id', $accountIds)
                    ->groupBy('account_id');
            })->pluck('running_balance', 'account_id');
        }
        $accounts->each(function ($acc) use ($latestAccountBalances) {
            $acc->current_balance = isset($latestAccountBalances[$acc->id])
                ? (float)$latestAccountBalances[$acc->id]
                : (float)($acc->opening_balance ?? 0);
        });

        $nextReturnNumber = 'PRET-' . date('YmdHis');
        $canManagePrices = Auth::check() && Auth::user()->hasRole(['super admin', 'admin']);

        return view('admin_panel.purchase.purchase_return.direct_return', compact(
            'branches',
            'defaultBranchId',
            'branchWarehouseMap',
            'vendors',
            'accounts',
            'nextReturnNumber',
            'canManagePrices'
        ));
    }

    /**
     * Store Direct Purchase Return (without purchase invoice reference).
     * Enforces non-negative stock via StockGuardService and updates VendorLedger + Cash/Bank accounts.
     */
    public function storeDirectReturn(Request $request)
    {
        $validated = $request->validate([
            'vendor_id'   => 'required|exists:vendors,id',
            'return_date' => 'required|date',
            'product_id'  => 'required|array',
            'qty'         => 'required|array',
            'price'       => 'required|array',
        ]);

        try {
            $saleReturnId = null;

            DB::transaction(function () use ($request, $validated, &$saleReturnId) {
                $branchId = (int)($request->input('branch_id', Auth::user()->branch_id ?? 1));
                $globalWhRaw = $request->input('warehouse_id');
                $globalWhId = null;
                if ($globalWhRaw && str_starts_with((string)$globalWhRaw, 'warehouse_')) {
                    $globalWhId = (int)str_replace('warehouse_', '', (string)$globalWhRaw);
                } elseif ($globalWhRaw && is_numeric($globalWhRaw) && (int)$globalWhRaw > 0) {
                    $globalWhId = (int)$globalWhRaw;
                }

                $parsedDate = \Carbon\Carbon::parse($validated['return_date']);
                $returnTimestamp = $parsedDate->isToday() ? now() : $parsedDate->setTime(12, 0, 0);

                $productIds    = $request->input('product_id', []);
                $variantIds    = $request->input('variant_id', []);
                $units         = $request->input('unit', []);
                $prices        = $request->input('price', []);
                $discounts     = $request->input('item_disc', []);
                $quantities    = $request->input('qty', []);
                $rowWarehouses = $request->input('row_warehouse', []);

                $resolvedItems = [];
                $stockCheckLines = [];
                $subtotal = 0.0;
                $totalItemDiscount = 0.0;

                foreach ($productIds as $i => $rawPId) {
                    $qty = max(0.0, (float)($quantities[$i] ?? 0));
                    if (!$rawPId || $qty <= 0) {
                        continue;
                    }

                    $pId = (int)$rawPId;
                    $vId = !empty($variantIds[$i]) ? (int)$variantIds[$i] : null;
                    if (is_string($rawPId) && str_contains($rawPId, '_var_')) {
                        [$pPart, $vPart] = explode('_var_', $rawPId);
                        $pId = (int)$pPart;
                        if (!$vId && !empty($vPart)) {
                            $vId = (int)$vPart;
                        }
                    }
                    if (!$pId) {
                        continue;
                    }

                    $rowWh = $rowWarehouses[$i] ?? null;
                    $targetWhId = null;
                    if ($rowWh && str_starts_with((string)$rowWh, 'warehouse_')) {
                        $targetWhId = (int)str_replace('warehouse_', '', (string)$rowWh);
                    } elseif ($rowWh && str_starts_with((string)$rowWh, 'branch_')) {
                        $targetWhId = null;
                    } elseif ($rowWh && is_numeric($rowWh) && (int)$rowWh > 0) {
                        $targetWhId = (int)$rowWh;
                    } else {
                        $targetWhId = $globalWhId;
                    }

                    $prod = Product::find($pId);
                    if (!$prod) {
                        continue;
                    }

                    $unitStr = (string)($units[$i] ?? 'pcs');
                    $isPiece = strtolower(trim($unitStr)) === 'pcs' || strtolower(trim($unitStr)) === 'piece';
                    $ppp = (float)($prod->piece_per_pack ?? 1);
                    $multiplier = (!$isPiece && $ppp > 1) ? $ppp : 1.0;
                    $retPieces = $qty * $multiplier;

                    $unitPrice = $this->resolvePurchasePrice($pId, $vId, max(0.0, (float)($prices[$i] ?? 0)));
                    $disc      = max(0.0, (float)($discounts[$i] ?? 0));
                    $lineTotal = max(0.0, ($unitPrice * $qty) - $disc);

                    $resolvedItems[] = [
                        'product_id'   => $pId,
                        'variant_id'   => $vId,
                        'product_name' => $prod->item_name,
                        'warehouse_id' => $targetWhId,
                        'qty'          => $qty,
                        'qty_pieces'   => $retPieces,
                        'price'        => $unitPrice,
                        'disc'         => $disc,
                        'unit'         => $unitStr,
                        'line_total'   => $lineTotal,
                    ];

                    $stockCheckLines[] = [
                        'product_id'   => $pId,
                        'branch_id'    => $branchId,
                        'warehouse_id' => $targetWhId,
                        'variant_id'   => $vId,
                        'qty_pieces'   => $retPieces,
                        'product_name' => $prod->item_name,
                    ];

                    $subtotal += ($unitPrice * $qty);
                    $totalItemDiscount += $disc;
                }

                if (empty($resolvedItems)) {
                    throw new \RuntimeException('Please add at least one product with quantity > 0 to return.');
                }

                // Validate aggregate physical stock BEFORE deducting anything
                \App\Services\StockGuardService::validateAvailabilityBatch($stockCheckLines);

                $extraDiscount = max(0.0, (float)($request->input('total_extra_discount', 0)));
                $netAmount = max(0.0, ($subtotal - $totalItemDiscount) - $extraDiscount);

                $returnInvoice = trim((string)$request->input('reference', ''));
                if ($returnInvoice === '' || \App\Models\PurchaseReturn::where('return_invoice', $returnInvoice)->exists()) {
                    $lastReturn = \App\Models\PurchaseReturn::latest('id')->first();
                    $returnInvoice = 'PRET-' . str_pad(($lastReturn ? $lastReturn->id : 0) + 1, 5, '0', STR_PAD_LEFT);
                }

                $refundType = $request->input('refund_type', 'credit');
                $totalRefundPaid = 0.0;
                $refundAccountIds = $request->input('refund_account_id', []);
                $refundAmounts    = $request->input('refund_amount', []);

                if ($refundType === 'cash' && is_array($refundAccountIds)) {
                    foreach ($refundAccountIds as $idx => $accId) {
                        $amt = (float)($refundAmounts[$idx] ?? 0);
                        if ($accId && $amt > 0) {
                            $totalRefundPaid += $amt;
                        }
                    }
                }

                $return = \App\Models\PurchaseReturn::create([
                    'vendor_id'      => (int)$validated['vendor_id'],
                    'purchase_id'    => null,
                    'warehouse_id'   => $globalWhId,
                    'return_invoice' => $returnInvoice,
                    'return_date'    => $parsedDate->toDateString(),
                    'return_reason'  => $request->input('return_note'),
                    'bill_amount'    => $subtotal,
                    'item_discount'  => $totalItemDiscount,
                    'extra_discount' => $extraDiscount,
                    'net_amount'     => $netAmount,
                    'paid'           => $totalRefundPaid,
                    'balance'        => max(0.0, $netAmount - $totalRefundPaid),
                    'remarks'        => $request->input('return_note') ?: 'Direct Purchase Return',
                ]);
                $saleReturnId = $return->id;

                foreach ($resolvedItems as $it) {
                    \App\Models\PurchaseReturnItem::create([
                        'purchase_return_id' => $return->id,
                        'product_id'         => $it['product_id'],
                        'qty'                => $it['qty'],
                        'price'              => $it['price'],
                        'item_discount'      => $it['disc'],
                        'unit'               => $it['unit'],
                        'line_total'         => $it['line_total'],
                    ]);

                    \App\Services\StockGuardService::validateAndDeduct(
                        productId: $it['product_id'],
                        branchId: $branchId,
                        warehouseId: $it['warehouse_id'],
                        qtyPieces: $it['qty_pieces'],
                        variantId: $it['variant_id'],
                        productName: $it['product_name']
                    );

                    DB::table('stock_movements')->insert([
                        'product_id' => $it['product_id'],
                        'branch_id'  => $branchId,
                        'type'       => 'out',
                        'qty'        => $it['qty_pieces'],
                        'ref_type'   => 'DIRECT_PURCHASE_RETURN',
                        'ref_id'     => $return->id,
                        'note'       => "Direct Purchase Return #{$returnInvoice}" . ($it['warehouse_id'] ? " (Warehouse: {$it['warehouse_id']})" : " (Shop Stock)"),
                        'created_at' => $returnTimestamp,
                        'updated_at' => $returnTimestamp,
                    ]);
                }

                // Vendor Ledger: Credit Note (decreases payable)
                $vendorId = (int)$validated['vendor_id'];
                $lastLedger = VendorLedger::where('vendor_id', $vendorId)
                    ->where('branch_id', $branchId)
                    ->whereNull('deleted_at')
                    ->orderBy('id', 'desc')
                    ->first();
                $prevBal = $lastLedger ? (float)$lastLedger->closing_balance : (float)(Vendor::find($vendorId)?->opening_balance ?? 0);

                VendorLedger::create([
                    'vendor_id'        => $vendorId,
                    'branch_id'        => $branchId,
                    'admin_or_user_id' => auth()->id() ?? 1,
                    'transaction_type' => 'credit_note',
                    'reference_id'     => $return->id,
                    'transaction_date' => $parsedDate->toDateString(),
                    'description'      => "Direct Purchase Return #{$returnInvoice}",
                    'opening_balance'  => $prevBal,
                    'previous_balance' => $prevBal,
                    'debit_amount'     => $netAmount,
                    'credit_amount'    => 0,
                    'closing_balance'  => $prevBal - $netAmount,
                    'running_balance'  => $prevBal - $netAmount,
                    'created_at'       => $returnTimestamp,
                ]);

                // Cash Refund received back from Vendor (Debit Cash/Bank, Credit VendorLedger offset)
                if ($refundType === 'cash' && $totalRefundPaid > 0) {
                    foreach ($refundAccountIds as $idx => $accountId) {
                        $refAmt = (float)($refundAmounts[$idx] ?? 0);
                        if (!$accountId || $refAmt <= 0) {
                            continue;
                        }
                        \App\Services\VoucherService::postLedgerEntry(
                            (int)$accountId,
                            'receipt',
                            $returnInvoice,
                            $return->id,
                            $parsedDate->toDateString(),
                            "Direct Purchase Return Cash Refund — {$returnInvoice}",
                            $refAmt,
                            0,
                            auth()->id() ?? 1
                        );
                    }

                    $newPrev = $prevBal - $netAmount;
                    VendorLedger::create([
                        'vendor_id'        => $vendorId,
                        'branch_id'        => $branchId,
                        'admin_or_user_id' => auth()->id() ?? 1,
                        'transaction_type' => 'Purchase Return Cash Refund',
                        'reference_id'     => $return->id,
                        'transaction_date' => $parsedDate->toDateString(),
                        'description'      => "Direct Purchase Return Cash Refund #{$returnInvoice}",
                        'opening_balance'  => $newPrev,
                        'previous_balance' => $newPrev,
                        'debit_amount'     => 0,
                        'credit_amount'    => $totalRefundPaid,
                        'closing_balance'  => $newPrev + $totalRefundPaid,
                        'running_balance'  => $newPrev + $totalRefundPaid,
                        'created_at'       => $returnTimestamp,
                    ]);
                }

                \App\Services\VoucherService::recalculateVendorLedger($vendorId, $branchId);
            });

            if ($request->ajax() || $request->wantsJson()) {
                return response()->json([
                    'success'   => true,
                    'message'   => 'Direct Purchase Return successfully recorded!',
                    'return_id' => $saleReturnId,
                    'redirect'  => route('purchase.return.index'),
                ]);
            }

            return redirect()->route('purchase.return.index')->with('success', 'Direct Purchase Return successfully recorded!');
        } catch (\App\Exceptions\InsufficientStockException $e) {
            if ($request->ajax() || $request->wantsJson()) {
                return response()->json(['success' => false, 'message' => $e->getMessage()], 422);
            }
            return redirect()->back()->with('error', $e->getMessage())->withInput();
        } catch (\Throwable $e) {
            if ($request->ajax() || $request->wantsJson()) {
                return response()->json(['success' => false, 'message' => $e->getMessage()], 422);
            }
            return redirect()->back()->with('error', $e->getMessage())->withInput();
        }
    }

    /**
     * Helper to retrieve accounts with real-time ledger closing balances.
     */
    private function getAccountsWithLiveBalances($branchId = null, bool $isSuperAdmin = false)
    {
        $query = \App\Models\Account::with(['head', 'branch'])
            ->where(function ($q) {
                $q->whereIn('status', [1, '1', 'active'])
                  ->orWhereNull('status');
            });

        if (!$isSuperAdmin && $branchId) {
            $query->where(function ($q) use ($branchId) {
                $q->where('branch_id', $branchId)->orWhereNull('branch_id');
            });
        }

        $allAccounts = $query->orderBy('title')->get();

        // Calculate real-time closing ledger balances
        $accountIds = $allAccounts->pluck('id')->toArray();
        $ledgerTotals = \Illuminate\Support\Facades\DB::table('account_ledger_entries')
            ->whereIn('account_id', $accountIds)
            ->where('voucher_type', '!=', 'opening_balance')
            ->groupBy('account_id')
            ->selectRaw('account_id, COALESCE(SUM(debit), 0) as total_debit, COALESCE(SUM(credit), 0) as total_credit')
            ->get()
            ->keyBy('account_id');

        $allAccounts->each(function ($acc) use ($ledgerTotals) {
            $ob = (float)($acc->opening_balance ?? 0);
            $isCredit = trim(strtolower((string)($acc->type ?? 'debit'))) === 'credit';
            $totals = $ledgerTotals->get($acc->id);
            $totDebit = (float)($totals->total_debit ?? 0);
            $totCredit = (float)($totals->total_credit ?? 0);
            $closing = $isCredit ? ($ob + $totCredit - $totDebit) : ($ob + $totDebit - $totCredit);

            $acc->closing_balance = round($closing, 2);
            $acc->current_balance = round($closing, 2);
            $acc->balance         = round($closing, 2);
        });

        // Filter bank & cash accounts first
        $bankAccounts = $allAccounts->filter(function ($acc) {
            $headName = strtolower($acc->head->name ?? '');
            $code = strtoupper($acc->account_code ?? '');
            return str_contains($headName, 'bank') || 
                   str_contains($headName, 'cash') || 
                   str_contains($headName, 'asset') ||
                   str_contains($code, 'BANK') || 
                   str_contains($code, 'CASH');
        });

        return $bankAccounts->isNotEmpty() ? $bankAccounts->values() : $allAccounts->values();
    }

    /**
     * ✅ SHOW LOCAL PURCHASE FORM (Direct Stock Addition)
     */
    public function addLocalPurchase()
    {
        @ini_set('memory_limit', '512M');
        $currentBranch = Auth::user()->branch_id ?? 1;
        $isSuperAdmin = Auth::user() && Auth::user()->hasRole('super admin');

        // ✅ Super admin gets all vendors; regular user gets their branch vendors
        $Vendor = $isSuperAdmin ? Vendor::orderBy('name')->get() : Vendor::where('branch_id', $currentBranch)->orderBy('name')->get();
        $Branch = Branch::all();
        // ✅ OPTIMIZED: Fetch products with only needed columns for view
        $Products = Product::with(['unit:id,name', 'variants'])
            ->select('id', 'item_name', 'item_code', 'unit_id', 'piece_per_pack', 'pack_type', 'wholesale_price', 'has_variants', 'tracking_type')
            ->get();

        // ✅ OPTIMIZED: Single query for last purchase prices (replaces N+1 loop)
        $latestPurchasePrices = \App\Models\PurchaseItem::whereIn('id', function ($sub) {
            $sub->selectRaw('MAX(id)')
                ->from('purchase_items')
                ->groupBy('product_id');
        })->pluck('price', 'product_id');

        $latestVariantPurchasePrices = \App\Models\PurchaseItem::whereNotNull('variant_id')
            ->whereIn('id', function ($sub) {
                $sub->selectRaw('MAX(id)')
                    ->from('purchase_items')
                    ->whereNotNull('variant_id')
                    ->groupBy('variant_id');
            })->pluck('price', 'variant_id');

        foreach ($Products as $product) {
            $profileWholesale = (float)($product->wholesale_price ?? 0);
            $product->last_purchase_price = $profileWholesale > 0
                ? $profileWholesale
                : (float)($latestPurchasePrices[$product->id] ?? 0);

            if ($product->relationLoaded('variants')) {
                foreach ($product->variants as $variant) {
                    $varWholesale = (float)($variant->wholesale_price ?? 0);
                    $variant->last_purchase_price = $varWholesale > 0
                        ? $varWholesale
                        : ($profileWholesale > 0
                            ? $profileWholesale
                            : (float)($latestVariantPurchasePrices[$variant->id] ?? $product->last_purchase_price));
                }
            }
        }
        
        // Fetch warehouses with branch info for better identification
        $warehouseQuery = Warehouse::with('branches');
        if (!$isSuperAdmin) {
            $warehouseQuery->whereHas('branches', function($q) use ($currentBranch) {
                $q->where('branch_id', $currentBranch);
            });
        }
        $Warehouse = $warehouseQuery->get();

        // Calculate next invoice
        $branch = Branch::find($currentBranch);
        $nextPurchaseNumber = ((int)($branch->purchase_counter ?? 0)) + 1;
        $nextInvoice = 'P-INV-' . str_pad($nextPurchaseNumber, 4, '0', STR_PAD_LEFT);

        $bankAccounts = $this->getAccountsWithLiveBalances($currentBranch, $isSuperAdmin);

        // ✅ OPTIMIZED: Fetch only latest ledger closing_balance using single subquery
        $vendorIds = $Vendor->pluck('id')->filter()->toArray();
        $latestBalances = [];
        if (!empty($vendorIds)) {
            $latestBalances = VendorLedger::whereIn('id', function ($sub) use ($vendorIds) {
                $sub->selectRaw('MAX(id)')
                    ->from('vendor_ledgers')
                    ->whereIn('vendor_id', $vendorIds)
                    ->whereNull('deleted_at')
                    ->groupBy('vendor_id');
            })->pluck('closing_balance', 'vendor_id');
        }

        $Vendor->each(function ($v) use ($latestBalances) {
            $v->closing_balance = isset($latestBalances[$v->id])
                ? (float)$latestBalances[$v->id]
                : (float)($v->opening_balance ?? 0);
        });

        $branches = Branch::with('warehouses')->get();
        $allWarehouses = Warehouse::all();

        // ✅ OPTIMIZED: Filter by branch and select only needed columns
        $warehouseStocks = \App\Models\WarehouseStock::where('branch_id', $currentBranch)
            ->select('product_id', 'variant_id', 'warehouse_id', 'quantity')
            ->get()
            ->toArray();

        $shopStocks = \App\Models\Stock::where('branch_id', $currentBranch)
            ->select('product_id', 'variant_id', 'qty as quantity')
            ->get();

        $whStockKeys = [];
        foreach ($warehouseStocks as $ws) {
            $whStockKeys[$ws['product_id'] . '_' . ($ws['variant_id'] ?? 0) . '_' . ($ws['warehouse_id'] ?? 0)] = true;
        }
        foreach ($shopStocks as $ss) {
            $key = $ss->product_id . '_' . ($ss->variant_id ?? 0) . '_0';
            if (!isset($whStockKeys[$key])) {
                $warehouseStocks[] = [
                    'product_id'   => $ss->product_id,
                    'variant_id'   => $ss->variant_id,
                    'warehouse_id' => null,
                    'quantity'     => (float)$ss->quantity,
                ];
            }
        }
        $categories = \App\Models\Category::all();
        $brands = \App\Models\Brand::all();

        $users = \App\Models\User::orderBy('name')->get();
        return view('admin_panel.purchase.add_local_purchase', compact('Vendor', 'Warehouse', 'Branch', 'nextInvoice', 'bankAccounts', 'isSuperAdmin', 'currentBranch', 'Products', 'branches', 'allWarehouses', 'warehouseStocks', 'categories', 'brands', 'users'));
    }

    /**
     * ✅ STORE LOCAL PURCHASE (Direct Stock Update)
     * Supports two modes:
     *   1. Local Market  → vendor_id = null, vendor_name = free text
     *   2. Registered Vendor → vendor_id = selected vendor, vendor_name = vendor name, ledger updated by store()
     */
    public function storeLocalPurchase(Request $request)
    {
        // Mark as local so store() updates stock immediately
        $request->merge(['purchase_type' => 'local']);

        $mode = $request->input('_vendor_mode', 'local');

        // Explicit Local Market mode
        if ($mode === 'local') {
            $shopName = $request->input('local_vendor_name') ?: $request->input('vendor_name') ?: $request->input('vendor_name_text');
            $request->merge([
                'party_type'  => 'vendor',
                'vendor_id'   => null,
                'customer_id' => null,
                'vendor_name' => $shopName ? trim($shopName) : 'Local Market'
            ]);
        } else {
            // Mode is registered party (vendor or contra customer)
            $rawParty = $request->input('vendor_id_select') ?: ($request->input('vendor_id') ?: $request->input('customer_id'));
            
            $isCustomer = false;
            $partyId = null;

            if (is_string($rawParty) && str_starts_with($rawParty, 'customer_')) {
                $isCustomer = true;
                $partyId = (int) str_replace('customer_', '', $rawParty);
            } elseif (is_string($rawParty) && str_starts_with($rawParty, 'vendor_')) {
                $isCustomer = false;
                $partyId = (int) str_replace('vendor_', '', $rawParty);
            } elseif ($request->input('party_type') === 'customer' || $request->filled('customer_id')) {
                $isCustomer = true;
                $partyId = (int) ($request->input('customer_id') ?: $rawParty);
            } else {
                $isCustomer = false;
                $partyId = (int) ($request->input('vendor_id') ?: $rawParty);
            }

            if ($isCustomer && $partyId > 0) {
                $customer = \App\Models\Customer::find($partyId);
                $request->merge([
                    'party_type'  => 'customer',
                    'customer_id' => $customer ? $customer->id : null,
                    'vendor_id'   => null,
                    'vendor_name' => $customer ? $customer->customer_name : $request->input('vendor_name')
                ]);
            } elseif ($partyId > 0) {
                $vendor = Vendor::find($partyId);
                $request->merge([
                    'party_type'  => 'vendor',
                    'customer_id' => null,
                    'vendor_id'   => $vendor ? $vendor->id : null,
                    'vendor_name' => $vendor ? $vendor->name : $request->input('vendor_name')
                ]);
            } else {
                $shopName = $request->input('local_vendor_name') ?: $request->input('vendor_name') ?: $request->input('vendor_name_text');
                $request->merge([
                    'party_type'  => 'vendor',
                    'customer_id' => null,
                    'vendor_id'   => null,
                    'vendor_name' => $shopName ? trim($shopName) : 'Local Market'
                ]);
            }
        }

        return $this->store($request);
    }

    /**
     * ✅ NEW: Pay Local Purchase directly from Report
     * This allows adding payments to an existing purchase after it's been created.
     */
    /**
     * ✅ Pay Purchase Invoice (Supports both Vendor & Local Market Purchases)
     * Handles Double-Entry bookkeeping for Account Ledger & Vendor Ledger
     */
    public function payPurchase(Request $request, $id = null)
    {
        $purchaseId = $id ?: $request->input('purchase_id');
        $validated = $request->validate([
            'account_id'  => 'required|exists:accounts,id',
            'amount'      => 'required|numeric|min:0.01',
            'date'        => 'required|date',
            'note'        => 'nullable|string',
        ]);

        $purchase = Purchase::with(['vendor', 'branch'])->findOrFail($purchaseId);
        $amount   = (float)$validated['amount'];

        if ($amount > (float)$purchase->due_amount) {
            $msg = "Payment amount (Rs. " . number_format($amount, 2) . ") cannot exceed due balance (Rs. " . number_format($purchase->due_amount, 2) . ").";
            if ($request->ajax() || $request->wantsJson()) {
                return response()->json(['error' => $msg], 422);
            }
            return back()->with('error', $msg);
        }

        DB::transaction(function () use ($purchase, $validated, $amount) {
            $account = \App\Models\Account::lockForUpdate()->find($validated['account_id']);
            $branchId = $purchase->branch_id;
            $pvid = \App\Models\PaymentVoucher::generateInvoiceNo();

            // 1. Update Purchase Totals
            $purchase->paid_amount = (float)$purchase->paid_amount + $amount;
            $purchase->due_amount  = max(0, (float)$purchase->due_amount - $amount);
            $purchase->save();

            $partyLabel = $purchase->vendor->name ?? $purchase->vendor_name ?? 'Local Supplier';

            // 2. Create Payment Voucher record FIRST so ALE always links to $pv->id
            $pv = \App\Models\PaymentVoucher::create([
                'pvid'                => $pvid,
                'branch_id'           => $branchId,
                'receipt_date'        => $validated['date'],
                'entry_date'          => now()->format('Y-m-d'),
                'type'                => $purchase->vendor_id ? 'vendor' : 'local_market',
                'party_id'            => $purchase->vendor_id ? $purchase->vendor_id : null,
                'remarks'             => "Payment for Purchase Invoice: {$purchase->invoice_no} ({$partyLabel}). " . ($validated['note'] ?? ''),
                'narration_id'        => json_encode(['1']),
                'reference_no'        => json_encode([$purchase->invoice_no]),
                'row_account_head'    => json_encode([$account->head_id ?? 1]),
                'row_account_id'      => json_encode([$account->id]),
                'discount_value'      => json_encode([0]),
                'amount'              => json_encode([$amount]),
                'total_amount'        => $amount,
                'status'              => 'active',
                'processed'           => true,
            ]);

            // 3. Post to Account Ledger (Credit Bank/Cash)
            \App\Services\VoucherService::postLedgerEntry(
                (int)$account->id,
                'payment',
                $pvid,
                $pv->id,
                $validated['date'],
                "Payment for Purchase Inv #{$purchase->invoice_no} ({$partyLabel}). " . ($validated['note'] ?? ''),
                0,
                (float)$amount,
                auth()->id(),
                true,
                true
            );

            // 4. Post to Vendor Ledger if vendor exists (Debit Vendor Payable)
            if ($purchase->vendor_id) {
                $lastLedger = VendorLedger::where('vendor_id', $purchase->vendor_id)
                    ->where('branch_id', $branchId)
                    ->orderBy('id', 'desc')
                    ->first();

                $currentVendorBal = $lastLedger 
                    ? (float)$lastLedger->closing_balance 
                    : (float)($purchase->vendor->opening_balance ?? 0);

                VendorLedger::create([
                    'vendor_id'        => $purchase->vendor_id,
                    'branch_id'        => $branchId,
                    'admin_or_user_id' => auth()->id(),
                    'transaction_type' => 'payment',
                    'reference_id'     => $purchase->id,
                    'transaction_date' => $validated['date'],
                    'description'      => "Payment for Purchase #{$purchase->invoice_no} (via {$account->title}) [{$pvid}]" . (!empty($validated['note']) ? ' - ' . $validated['note'] : ''),
                    'opening_balance'  => $currentVendorBal,
                    'previous_balance' => $currentVendorBal,
                    'debit_amount'     => $amount,
                    'closing_balance'  => $currentVendorBal - $amount,
                ]);
            }
        });

        $msg = "Payment of Rs. " . number_format($amount, 2) . " recorded successfully for Purchase Invoice #{$purchase->invoice_no}.";
        if ($request->ajax() || $request->wantsJson()) {
            return response()->json(['success' => $msg]);
        }
        return back()->with('success', $msg);
    }

    public function payLocalPurchase(Request $request)
    {
        return $this->payPurchase($request, $request->input('purchase_id'));
    }

    /**
     * Update both warehouse_stocks and stocks tables (ERP standard - dual sync)
     * Handles nullable warehouse_id (Branch-level stock)
     */
    private function upsertStocks(int $productId, float $qtyDelta, int $branchId, int $warehouseId, ?int $variantId = null): void
    {
        $now = now();
        $whId = $warehouseId > 0 ? $warehouseId : null;

        // STEP 1: Update warehouse_stocks
        $query = DB::table('warehouse_stocks')
            ->where('product_id', $productId)
            ->where('branch_id', $branchId);
        
        if ($variantId) {
            $query->where('variant_id', $variantId);
        } else {
            $query->whereNull('variant_id');
        }

        if ($whId) {
            $query->where('warehouse_id', $whId);
        } else {
            $query->whereNull('warehouse_id');
        }

        $affectedWarehouse = $query->update([
            'quantity'   => DB::raw('quantity + '.((float)$qtyDelta)),
            'updated_at' => $now,
        ]);

        if ($affectedWarehouse === 0) {
            DB::table('warehouse_stocks')->insert([
                'branch_id'    => $branchId,
                'warehouse_id' => $whId,
                'product_id'   => $productId,
                'variant_id'   => $variantId,
                'quantity'     => (float)$qtyDelta,
                'price'        => null,
                'remarks'      => 'Direct purchase stock',
                'created_at'   => $now,
                'updated_at'   => $now,
            ]);
        }

        // STEP 2: Update stocks (summary table)
        $stocksQuery = DB::table('stocks')
            ->where('product_id', $productId)
            ->where('branch_id', $branchId);

        if ($variantId) {
            $stocksQuery->where('variant_id', $variantId);
        } else {
            $stocksQuery->whereNull('variant_id');
        }

        $affectedStocks = $stocksQuery->update([
            'qty'        => DB::raw('qty + '.((float)$qtyDelta)),
            'updated_at' => $now,
        ]);

        if ($affectedStocks === 0) {
            DB::table('stocks')->insert([
                'branch_id'    => $branchId,
                'product_id'   => $productId,
                'variant_id'   => $variantId,
                'qty'          => (float)$qtyDelta,
                'reserved_qty' => 0,
                'created_at'   => $now,
                'updated_at'   => $now,
            ]);
        }
    }

    /**
     * ✅ ERP STANDARD: Account Ledger Entry Posting Helper
     */
    private function postLedgerEntry(
        int    $accountId,
        string $voucherType,
        string $voucherNo,
        ?int   $voucherId,
        string $date,
        ?string $description,
        float  $debit,
        float  $credit
    ): void {
        $account = \App\Models\Account::find($accountId);
        if (!$account) return;

        // Get last running balance for this account
        $lastEntry = \App\Models\AccountLedgerEntry::where('account_id', $accountId)
            ->orderByDesc('id')
            ->first();

        if ($lastEntry) {
            $previousBalance = (float)$lastEntry->running_balance;
        } else {
            // First ever entry — use account's current opening_balance AS PRE-POSTING balance
            // Since we already subtracted the amount in store(), we should add it back to get previous
            $previousBalance = (float)($account->opening_balance ?? 0) + $credit - $debit;
            
            // Post opening balance if not exists (ERP Standard)
            $obEntryNo = \App\Models\AccountLedgerEntry::generateEntryNo($accountId, 'opening_balance');
            \App\Models\AccountLedgerEntry::create([
                'account_id'        => $accountId,
                'branch_id'         => $account->branch_id,
                'voucher_type'      => 'opening_balance',
                'voucher_no'        => null,
                'voucher_id'        => null,
                'entry_no'          => $obEntryNo,
                'transaction_date'  => $date,
                'description'       => 'Opening Balance',
                'debit'             => $previousBalance >= 0 ? $previousBalance : 0,
                'credit'            => $previousBalance < 0 ? abs($previousBalance) : 0,
                'running_balance'   => $previousBalance,
                'created_by'        => auth()->id(),
            ]);
        }

        // Calculate new running balance
        $newBalance = $previousBalance + $debit - $credit;

        // Generate sequential entry number
        $entryNo = \App\Models\AccountLedgerEntry::generateEntryNo($accountId, $voucherType);

        \App\Models\AccountLedgerEntry::create([
            'account_id'        => $accountId,
            'branch_id'         => $account->branch_id,
            'voucher_type'      => $voucherType,
            'voucher_no'        => $voucherNo,
            'voucher_id'        => $voucherId,
            'entry_no'          => $entryNo,
            'transaction_date'  => $date,
            'description'       => $description ?? ucfirst($voucherType) . ' Voucher #' . $voucherNo,
            'debit'             => $debit,
            'credit'            => $credit,
            'running_balance'   => $newBalance,
            'created_by'        => auth()->id(),
        ]);

        \App\Models\AccountLedgerEntry::recalculateRunningBalance($accountId);
    }

    /**
     * Recalculate running balances for all ledger transactions of a given vendor
     * 
     * @param int $vendorId
     * @return void
     */
    private function recalculateLedgerBalances(int $vendorId): void
    {
        \App\Services\VoucherService::recalculateVendorLedger($vendorId);
    }

    /**
     * Extract and validate payment rows so pay_now with amount > 0 never silently drops missing accounts.
     */
    private function extractAndValidatePayments(Request $request, array $validated): array
    {
        $paymentType = $validated['payment_type'] ?? $request->input('payment_type', 'pay_later');
        $paymentAccountIds = [];
        $paymentAmounts = [];
        $paidAmount = 0.0;

        $reqAccounts = $request->input('payment_account_id', $validated['payment_account_id'] ?? []);
        $reqAmounts  = $request->input('payment_amount', $validated['payment_amount'] ?? []);

        if ($paymentType === 'pay_now' && is_array($reqAmounts)) {
            $reqAccounts = is_array($reqAccounts) ? $reqAccounts : [];
            foreach ($reqAmounts as $index => $rawAmt) {
                $amt = (float)($rawAmt ?? 0);
                $accId = $reqAccounts[$index] ?? null;

                if ($amt > 0 && empty($accId)) {
                    throw \Illuminate\Validation\ValidationException::withMessages([
                        'payment_account_id' => 'Please select a payment account for every payment amount greater than zero.',
                    ]);
                }

                if ($accId && $amt > 0) {
                    $paymentAccountIds[] = $accId;
                    $paymentAmounts[] = $amt;
                    $paidAmount += $amt;
                }
            }
        }

        return [$paymentType, $paymentAccountIds, $paymentAmounts, $paidAmount];
    }

    /**
     * Detect duplicate vendor bill by branch, vendor, manual_invoice, and net_amount.
     */
    private function findDuplicatePurchase(int $branchId, int $vendorId, string $manualInvoice, float $netAmount, ?int $excludePurchaseId = null): ?Purchase
    {
        $query = Purchase::whereNull('deleted_at')
            ->where('branch_id', $branchId)
            ->where('vendor_id', $vendorId)
            ->where('manual_invoice', $manualInvoice)
            ->whereRaw('ABS(net_amount - ?) < 0.01', [$netAmount]);

        if ($excludePurchaseId) {
            $query->where('id', '!=', $excludePurchaseId);
        }

        return $query->first();
    }

    /**
     * Build a clear notice when a backdated date is saved.
     */
    private function formatBackdateNotice(?string $dateValue, string $target = 'ledger'): string
    {
        if (empty($dateValue)) {
            return '';
        }
        $ymd = \Carbon\Carbon::parse($dateValue)->toDateString();
        if ($ymd < now()->toDateString()) {
            return " (Backdated: {$ymd} — {$target} mein yeh {$ymd} ki date mein show hogi)";
        }
        return '';
    }

    /**
     * Non-admin roles cannot change product prices during purchase; enforce Product Profile wholesale_price.
     */
    private function resolvePurchasePrice(int $productId, ?int $variantId, float $submittedPrice): float
    {
        $user = Auth::user();
        if ($user && $user->hasRole(['super admin', 'admin'])) {
            return $submittedPrice;
        }
        if (!$productId) {
            return $submittedPrice;
        }
        if ($variantId) {
            $var = \App\Models\ProductVariant::find($variantId);
            if ($var && (float)$var->wholesale_price > 0) {
                return (float)$var->wholesale_price;
            }
        }
        $prod = Product::find($productId);
        if ($prod && (float)$prod->wholesale_price > 0) {
            return (float)$prod->wholesale_price;
        }
        return $submittedPrice;
    }
}
