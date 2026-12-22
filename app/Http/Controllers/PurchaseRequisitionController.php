<?php

namespace App\Http\Controllers;

use App\Models\Account;
use App\Models\Branch;
use App\Models\Product;
use App\Models\Purchase;
use App\Models\PurchaseItem;
use App\Models\PurchaseRequisition;
use App\Models\PurchaseRequisitionItem;
use App\Models\Vendor;
use App\Models\VendorLedger;
use App\Models\Warehouse;
use App\Models\WarehouseStock;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\DB;

class PurchaseRequisitionController extends Controller
{
    public function index()
    {
        $user = Auth::user();
        $isSuper = $user && $user->hasRole('super admin');

        $query = PurchaseRequisition::with(['vendor', 'branch', 'creator', 'items.product'])
            ->latest('id');

        if (!$isSuper && $user?->branch_id) {
            $query->where('branch_id', $user->branch_id);
        }

        $requisitions = $query->get();
        $warehouses = Warehouse::orderBy('warehouse_name')->get();
        $accounts = SaleController::getCashBankAccountsQuery(!$isSuper ? $user?->branch_id : null)->get();

        return view('admin_panel.purchase_requisitions.index', compact('requisitions', 'warehouses', 'accounts'));
    }

    public function create()
    {
        $user = Auth::user();
        $isSuper = $user && $user->hasRole('super admin');

        $branches = $isSuper ? Branch::orderBy('name')->get() : Branch::where('id', $user?->branch_id)->get();
        $allBranches = Branch::orderBy('name')->get();
        $warehouses = Warehouse::orderBy('warehouse_name')->get();
        $vendors = Vendor::when(!$isSuper && $user?->branch_id, fn($q) => $q->where('branch_id', (int) $user->branch_id))
            ->orderBy('name')->get();
        $products = Product::with('variants')->orderBy('item_name')->get();
        $stockMap = \App\Models\WarehouseStock::select('branch_id', 'warehouse_id', 'product_id', DB::raw('SUM(quantity) as qty'))
            ->groupBy('branch_id', 'warehouse_id', 'product_id')
            ->get()
            ->mapWithKeys(fn($s) => [($s->branch_id . '_' . ($s->warehouse_id ?: 'shop') . '_' . $s->product_id) => (float)$s->qty]);
        $branchWarehousesMap = \App\Models\WarehouseStock::whereNotNull('warehouse_id')
            ->select('branch_id', 'warehouse_id')
            ->distinct()
            ->get()
            ->groupBy('branch_id')
            ->map(fn($rows) => $rows->pluck('warehouse_id')->values());

        $lastId = (int) PurchaseRequisition::max('id') + 1;
        $nextReqNo = 'PR-' . str_pad($lastId, 4, '0', STR_PAD_LEFT);

        return view('admin_panel.purchase_requisitions.create', compact('branches', 'allBranches', 'warehouses', 'vendors', 'products', 'stockMap', 'branchWarehousesMap', 'nextReqNo', 'isSuper'));
    }

    public function store(Request $request)
    {
        $request->validate([
            'req_date'   => 'required|date',
            'product_id' => 'required|array|min:1',
            'qty'        => 'required|array|min:1',
        ]);

        $branchId = $request->input('branch_id') ?: (Auth::user()->branch_id ?? Branch::value('id'));
        $lastId = (int) PurchaseRequisition::max('id') + 1;
        $reqNo = 'PR-' . str_pad($lastId, 4, '0', STR_PAD_LEFT);

        DB::transaction(function () use ($request, $branchId, $reqNo) {
            $targetBranchName = null;
            if ($request->input('req_source_type') === 'branch' && $request->filled('target_branch_id')) {
                $targetBranchName = 'Branch: ' . (Branch::find((int)$request->input('target_branch_id'))?->name ?? '');
            }

            $remarksText = trim((string) $request->input('remarks', ''));
            if ($request->filled('vehicle_no')) {
                $remarksText = 'Gaadi #: ' . trim($request->input('vehicle_no')) . ($remarksText ? ' — ' . $remarksText : '');
            }

            $req = PurchaseRequisition::create([
                'req_no'            => $reqNo,
                'branch_id'         => $branchId,
                'vendor_id'         => ($request->input('req_source_type') === 'branch') ? null : ($request->input('vendor_id') ?: null),
                'local_vendor_name' => $targetBranchName ?? $request->input('local_vendor_name'),
                'req_date'          => $request->input('req_date'),
                'status'            => 'pending',
                'remarks'           => $remarksText,
                'created_by'        => Auth::id(),
            ]);

            $totalAmount = 0;
            $products = $request->input('product_id', []);
            $variants = $request->input('variant_id', []);
            $qtys     = $request->input('qty', []);
            $rates    = $request->input('rate', []);

            foreach ($products as $i => $pid) {
                if (!$pid) continue;
                $q = (float) ($qtys[$i] ?? 0);
                if ($q <= 0) continue;
                $r = (float) ($rates[$i] ?? 0);
                $lineTotal = round($q * $r, 2);
                $totalAmount += $lineTotal;

                PurchaseRequisitionItem::create([
                    'purchase_requisition_id' => $req->id,
                    'product_id'              => (int) $pid,
                    'variant_id'              => !empty($variants[$i]) ? (int) $variants[$i] : null,
                    'qty'                     => $q,
                    'rate'                    => $r,
                    'total'                   => $lineTotal,
                ]);
            }

            $req->update(['total_amount' => $totalAmount]);
        });

        $redirectRoute = (Auth::user()->hasRole('super admin') || Auth::user()->can('purchase.requisition.view'))
            ? 'purchase.requisitions.index'
            : 'purchase.requisitions.create';

        return redirect()->route($redirectRoute)->with('success', "Purchase Requisition {$reqNo} created.");
    }

    public function accept($id)
    {
        $req = PurchaseRequisition::findOrFail($id);
        if ($req->status !== 'pending') {
            return back()->with('error', 'Only pending requisitions can be accepted.');
        }
        $req->update([
            'status'      => 'accepted',
            'approved_by' => Auth::id(),
            'approved_at' => now(),
        ]);
        return back()->with('success', "{$req->req_no} marked as Accepted.");
    }

    public function cancel($id)
    {
        $req = PurchaseRequisition::findOrFail($id);
        if ($req->status === 'received') {
            return back()->with('error', 'Received requisition cannot be cancelled.');
        }
        $req->update([
            'status'      => 'cancelled',
            'approved_by' => Auth::id(),
            'approved_at' => now(),
        ]);
        return back()->with('success', "{$req->req_no} cancelled.");
    }

    public function receiveForm($id)
    {
        $requisition = PurchaseRequisition::with(['vendor', 'branch', 'items.product', 'items.variant'])->findOrFail($id);
        $warehouses = Warehouse::orderBy('warehouse_name')->get();
        $accounts = SaleController::getCashBankAccountsQuery($requisition->branch_id ?: Auth::user()?->branch_id)->get();
        return view('admin_panel.purchase_requisitions.receive', compact('requisition', 'warehouses', 'accounts'));
    }

    public function receive(Request $request, $id)
    {
        $req = PurchaseRequisition::with('items')->findOrFail($id);
        if (!in_array($req->status, ['pending', 'accepted'])) {
            return back()->with('error', 'This requisition is already processed.');
        }

        $warehouseId = $request->filled('warehouse_id') ? (int) $request->input('warehouse_id') : null;
        $paidAmount  = (float) $request->input('paid_amount', 0);
        $accountId   = $request->filled('account_id') ? (int) $request->input('account_id') : null;

        DB::transaction(function () use ($req, $warehouseId, $paidAmount, $accountId) {
            $invoiceNo = 'PUR-' . $req->req_no;
            $purchase = Purchase::create([
                'branch_id'     => $req->branch_id,
                'warehouse_id'  => $warehouseId,
                'vendor_id'     => $req->vendor_id,
                'vendor_name'   => $req->vendor?->name ?? $req->local_vendor_name ?? 'Local Market',
                'invoice_no'    => $invoiceNo,
                'purchase_date' => now()->toDateString(),
                'net_amount'    => $req->total_amount,
                'paid_amount'   => $paidAmount,
                'note'          => 'From Requisition ' . $req->req_no . ($req->remarks ? ' — ' . $req->remarks : ''),
            ]);

            foreach ($req->items as $item) {
                PurchaseItem::create([
                    'purchase_id'  => $purchase->id,
                    'product_id'   => $item->product_id,
                    'variant_id'   => $item->variant_id,
                    'warehouse_id' => $warehouseId,
                    'qty'          => $item->qty,
                    'price'        => $item->rate,
                    'line_total'   => $item->total,
                ]);

                $ws = WarehouseStock::firstOrCreate(
                    [
                        'branch_id'    => $req->branch_id,
                        'warehouse_id' => $warehouseId,
                        'product_id'   => $item->product_id,
                        'variant_id'   => $item->variant_id,
                    ],
                    ['quantity' => 0, 'price' => $item->rate]
                );
                $ws->quantity += $item->qty;
                $ws->save();
            }

            if ($req->vendor_id) {
                $lastVL = VendorLedger::where('vendor_id', $req->vendor_id)->latest('id')->first();
                $prev = $lastVL ? (float) $lastVL->closing_balance : (float) (Vendor::find($req->vendor_id)?->opening_balance ?? 0);
                $close = $prev + (float) $req->total_amount - $paidAmount;
                VendorLedger::create([
                    'vendor_id'        => $req->vendor_id,
                    'admin_or_user_id' => Auth::id(),
                    'opening_balance'  => $prev,
                    'previous_balance' => $prev,
                    'credit_amount'    => $req->total_amount,
                    'debit_amount'     => $paidAmount,
                    'closing_balance'  => $close,
                    'description'      => "Purchase Requisition {$req->req_no} ({$invoiceNo})",
                ]);
            }

            if ($paidAmount > 0 && $accountId) {
                \App\Services\VoucherService::postLedgerEntry(
                    $accountId,
                    'payment',
                    $invoiceNo,
                    $purchase->id,
                    now()->toDateString(),
                    "Paid for Purchase Requisition {$req->req_no}",
                    0,
                    $paidAmount,
                    Auth::id() ?? 1,
                    true,
                    true
                );
            }

            $req->update([
                'status'      => 'received',
                'paid_amount' => $paidAmount,
                'account_id'  => $accountId,
                'purchase_id' => $purchase->id,
                'received_at' => now(),
            ]);
        });

        return back()->with('success', "{$req->req_no} received! Stock and Vendor Ledger updated.");
    }

    public function print(Request $request, $id)
    {
        $requisition = PurchaseRequisition::with(['vendor', 'branch', 'creator', 'items.product', 'items.variant'])->findOrFail($id);
        if ($request->query('type') === 'thermal') {
            return view('admin_panel.purchase_requisitions.thermal_print', compact('requisition'));
        }
        return view('admin_panel.purchase_requisitions.print', compact('requisition'));
    }
}
