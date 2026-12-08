<?php

namespace App\Services;

use App\Models\Product;
use App\Models\ProductRateHistory;
use Carbon\Carbon;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

class ProductRateHistoryService
{
    /**
     * Ensure the rate history table exists (safe fallback if shared hosting hasn't run artisan migrate).
     */
    public static function ensureTableExists(): void
    {
        if (!Schema::hasTable('product_rate_histories')) {
            Schema::create('product_rate_histories', function (Blueprint $table) {
                $table->id();
                $table->unsignedBigInteger('product_id')->index();
                $table->unsignedBigInteger('branch_id')->nullable()->index();
                $table->decimal('wholesale_rate', 15, 2)->default(0);
                $table->decimal('purchase_rate', 15, 2)->default(0);
                $table->decimal('old_wholesale_rate', 15, 2)->nullable();
                $table->decimal('old_purchase_rate', 15, 2)->nullable();
                $table->string('source_type', 50)->default('product_edit');
                $table->string('reference_no', 100)->nullable();
                $table->unsignedBigInteger('changed_by')->nullable();
                $table->timestamp('changed_at')->useCurrent()->index();
                $table->timestamps();
            });
        }
    }

    /**
     * Record a rate change entry for a product (wholesale_rate and/or purchase_rate).
     */
    public static function recordChange(
        int $productId,
        ?float $wholesaleRate = null,
        ?float $purchaseRate = null,
        string $sourceType = 'product_edit',
        ?string $referenceNo = null,
        ?int $branchId = null,
        ?int $userId = null,
        $changedAt = null,
        bool $onlyIfChanged = true
    ): ?ProductRateHistory {
        self::ensureTableExists();

        $product = Product::find($productId);
        if (!$product) {
            return null;
        }

        $latest = ProductRateHistory::where('product_id', $productId)
            ->orderByDesc('changed_at')
            ->orderByDesc('id')
            ->first();

        $oldWholesale = $latest ? (float)$latest->wholesale_rate : null;
        $oldPurchase  = $latest ? (float)$latest->purchase_rate : null;

        $newWholesale = $wholesaleRate !== null
            ? round((float)$wholesaleRate, 2)
            : ($latest ? (float)$latest->wholesale_rate : round((float)($product->wholesale_price ?? 0), 2));

        if ($purchaseRate !== null) {
            $newPurchase = round((float)$purchaseRate, 2);
        } elseif ($latest) {
            $newPurchase = (float)$latest->purchase_rate;
        } else {
            $lastPurchasePrice = DB::table('purchase_items')
                ->join('purchases', 'purchases.id', '=', 'purchase_items.purchase_id')
                ->where('purchase_items.product_id', $productId)
                ->whereNull('purchases.deleted_at')
                ->orderByDesc('purchases.purchase_date')
                ->orderByDesc('purchase_items.id')
                ->value('purchase_items.price');
            $newPurchase = round((float)($lastPurchasePrice ?? 0), 2);
        }

        if ($onlyIfChanged && $latest) {
            $sameWholesale = abs($newWholesale - (float)$latest->wholesale_rate) < 0.001;
            $samePurchase  = abs($newPurchase - (float)$latest->purchase_rate) < 0.001;
            if ($sameWholesale && $samePurchase) {
                return null;
            }
        }

        $ts = $changedAt ? Carbon::parse($changedAt) : now();

        return ProductRateHistory::create([
            'product_id'         => $productId,
            'branch_id'          => $branchId ?? $product->branch_id,
            'wholesale_rate'     => $newWholesale,
            'purchase_rate'      => $newPurchase,
            'old_wholesale_rate' => $oldWholesale,
            'old_purchase_rate'  => $oldPurchase,
            'source_type'        => $sourceType,
            'reference_no'       => $referenceNo,
            'changed_by'         => $userId ?? Auth::id(),
            'changed_at'         => $ts,
        ]);
    }

    /**
     * One-time idempotent backfill from existing purchase_items and products if history table is empty.
     */
    public static function backfillIfEmpty(): void
    {
        self::ensureTableExists();

        if (ProductRateHistory::exists()) {
            return;
        }

        // 1. Chronological purchase rate changes from active purchases
        $purchaseRows = DB::table('purchase_items')
            ->join('purchases', 'purchases.id', '=', 'purchase_items.purchase_id')
            ->join('products', 'products.id', '=', 'purchase_items.product_id')
            ->whereNull('purchases.deleted_at')
            ->orderBy('purchases.purchase_date', 'asc')
            ->orderBy('purchase_items.id', 'asc')
            ->select([
                'purchase_items.product_id',
                'purchase_items.price as purchase_rate',
                'purchases.branch_id',
                'purchases.invoice_no',
                'purchases.purchase_date',
                'purchases.created_at',
                'products.wholesale_price',
            ])
            ->get();

        $lastPurchaseByProduct = [];
        $now = now();
        $batch = [];

        foreach ($purchaseRows as $row) {
            $pid = (int)$row->product_id;
            $rate = round((float)$row->purchase_rate, 2);
            $prevRate = $lastPurchaseByProduct[$pid] ?? null;

            if ($prevRate !== null && abs($rate - $prevRate) < 0.001) {
                continue;
            }

            $changedAt = $row->purchase_date
                ? Carbon::parse($row->purchase_date)->format('Y-m-d H:i:s')
                : ($row->created_at ?? $now->format('Y-m-d H:i:s'));

            $wsRate = round((float)($row->wholesale_price ?? 0), 2);

            $batch[] = [
                'product_id'         => $pid,
                'branch_id'          => $row->branch_id,
                'wholesale_rate'     => $wsRate,
                'purchase_rate'      => $rate,
                'old_wholesale_rate' => $prevRate !== null ? $wsRate : null,
                'old_purchase_rate'  => $prevRate,
                'source_type'        => 'purchase_invoice',
                'reference_no'       => $row->invoice_no,
                'changed_by'         => null,
                'changed_at'         => $changedAt,
                'created_at'         => $now,
                'updated_at'         => $now,
            ];

            $lastPurchaseByProduct[$pid] = $rate;

            if (count($batch) >= 500) {
                ProductRateHistory::insert($batch);
                $batch = [];
            }
        }

        // 2. Ensure products without any purchase history still get their baseline wholesale rate entry
        $products = Product::select('id', 'branch_id', 'item_code', 'wholesale_price', 'created_at')->get();
        foreach ($products as $prod) {
            if (isset($lastPurchaseByProduct[$prod->id])) {
                continue;
            }
            $wsRate = round((float)($prod->wholesale_price ?? 0), 2);
            if ($wsRate <= 0) {
                continue;
            }
            $batch[] = [
                'product_id'         => $prod->id,
                'branch_id'          => $prod->branch_id,
                'wholesale_rate'     => $wsRate,
                'purchase_rate'      => 0,
                'old_wholesale_rate' => null,
                'old_purchase_rate'  => null,
                'source_type'        => 'product_create',
                'reference_no'       => $prod->item_code,
                'changed_by'         => null,
                'changed_at'         => $prod->created_at ? $prod->created_at->format('Y-m-d H:i:s') : $now->format('Y-m-d H:i:s'),
                'created_at'         => $now,
                'updated_at'         => $now,
            ];
            if (count($batch) >= 500) {
                ProductRateHistory::insert($batch);
                $batch = [];
            }
        }

        if (!empty($batch)) {
            ProductRateHistory::insert($batch);
        }
    }
}
