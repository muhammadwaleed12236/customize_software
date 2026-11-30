<?php

namespace App\Services;

use App\Exceptions\InsufficientStockException;
use App\Models\Product;
use App\Models\Stock;
use App\Models\Warehouse;
use App\Models\WarehouseStock;
use Illuminate\Support\Facades\DB;

/**
 * Atomic, transaction-safe stock guard preventing negative inventory across
 * sales, deliveries, booking conversions, transfers, and purchase returns.
 */
class StockGuardService
{
    /**
     * Normalize warehouse identifier to positive int or null (branch/shop).
     */
    public static function normalizeWarehouseId($warehouseId): ?int
    {
        if ($warehouseId === null || $warehouseId === '' || $warehouseId === 0 || $warehouseId === '0') {
            return null;
        }
        $id = (int) $warehouseId;
        return $id > 0 ? $id : null;
    }

    /**
     * Parse raw location inputs ("warehouse_5", "branch_2", "shop", numeric id) into [branchId, warehouseId].
     *
     * @return array{branch_id: int, warehouse_id: ?int}
     */
    public static function parseLocation($rawLocation, int $defaultBranchId): array
    {
        $branchId = $defaultBranchId;
        $warehouseId = null;

        if (!empty($rawLocation)) {
            if (is_string($rawLocation) && str_starts_with($rawLocation, 'branch_')) {
                $extracted = (int) str_replace('branch_', '', $rawLocation);
                $branchId = $extracted > 0 ? $extracted : $defaultBranchId;
                $warehouseId = null;
            } elseif (is_string($rawLocation) && ($rawLocation === 'branch' || $rawLocation === 'shop')) {
                $warehouseId = null;
            } elseif (is_string($rawLocation) && str_starts_with($rawLocation, 'warehouse_')) {
                $warehouseId = self::normalizeWarehouseId(str_replace('warehouse_', '', $rawLocation));
            } elseif (is_numeric($rawLocation) && (int) $rawLocation > 0) {
                $numId = (int) $rawLocation;
                if (Warehouse::where('id', $numId)->exists()) {
                    $warehouseId = $numId;
                } else {
                    $branchId = $numId;
                    $warehouseId = null;
                }
            }
        }

        return [
            'branch_id'    => $branchId,
            'warehouse_id' => $warehouseId,
        ];
    }

    /**
     * Validate aggregate stock availability across all items inside the active transaction
     * before creating headers/ledgers or deducting stock. Handles duplicate lines cleanly.
     *
     * @param  array<int, array<string, mixed>>  $lines  Each: product_id, branch_id, warehouse_id, qty_pieces, variant_id?, product_name?
     * @throws InsufficientStockException
     */
    public static function validateAvailabilityBatch(array $lines): void
    {
        $locBuckets = [];
        $branchBuckets = [];

        foreach ($lines as $line) {
            $productId = (int) ($line['product_id'] ?? 0);
            $branchId = (int) ($line['branch_id'] ?? 1);
            $whId = self::normalizeWarehouseId($line['warehouse_id'] ?? null);
            $variantId = !empty($line['variant_id']) ? (int) $line['variant_id'] : null;
            $qty = round((float) ($line['qty_pieces'] ?? 0), 4);
            $productName = $line['product_name'] ?? null;

            if ($productId <= 0 || $qty <= 0) {
                continue;
            }

            $locKey = "{$productId}:" . ($variantId ?? 0) . ":{$branchId}:" . ($whId ?? 0);
            if (!isset($locBuckets[$locKey])) {
                $locBuckets[$locKey] = [
                    'product_id'   => $productId,
                    'variant_id'   => $variantId,
                    'branch_id'    => $branchId,
                    'warehouse_id' => $whId,
                    'qty'          => 0.0,
                    'product_name' => $productName,
                ];
            }
            $locBuckets[$locKey]['qty'] = round($locBuckets[$locKey]['qty'] + $qty, 4);

            $branchKey = "{$productId}:" . ($variantId ?? 0) . ":{$branchId}";
            if (!isset($branchBuckets[$branchKey])) {
                $branchBuckets[$branchKey] = [
                    'product_id'   => $productId,
                    'variant_id'   => $variantId,
                    'branch_id'    => $branchId,
                    'qty'          => 0.0,
                    'product_name' => $productName,
                ];
            }
            $branchBuckets[$branchKey]['qty'] = round($branchBuckets[$branchKey]['qty'] + $qty, 4);
        }

        ksort($locBuckets);
        ksort($branchBuckets);

        $shortages = [];
        $messages = [];

        foreach ($locBuckets as $bucket) {
            $snapshot = self::inspectLocationStock(
                $bucket['product_id'],
                $bucket['branch_id'],
                $bucket['warehouse_id'],
                $bucket['variant_id'],
                true
            );

            $avail = round($snapshot['available_loc'], 4);
            $req = round($bucket['qty'], 4);

            if ($avail < $req || $avail <= 0) {
                $name = self::resolveProductName($bucket['product_id'], $bucket['product_name']);
                $locLabel = self::resolveLocationLabel($bucket['branch_id'], $bucket['warehouse_id']);
                $shortages[] = [
                    'product_id'   => $bucket['product_id'],
                    'product_name' => $name,
                    'location'     => $locLabel,
                    'available'    => $avail,
                    'requested'    => $req,
                ];
                $messages[] = "{$name} ({$locLabel}: Available " . self::formatQty($avail) . ", Requested " . self::formatQty($req) . ")";
            }
        }

        foreach ($branchBuckets as $bBucket) {
            $mainStock = self::queryMainStock($bBucket['product_id'], $bBucket['branch_id'], $bBucket['variant_id'], true)->first();
            if (!$mainStock) {
                continue;
            }
            $availBranch = round((float) $mainStock->qty, 4);
            $reqBranch = round($bBucket['qty'], 4);
            if ($availBranch < $reqBranch || $availBranch <= 0) {
                $alreadyReported = collect($shortages)->contains('product_id', $bBucket['product_id']);
                if (!$alreadyReported) {
                    $name = self::resolveProductName($bBucket['product_id'], $bBucket['product_name']);
                    $shortages[] = [
                        'product_id'   => $bBucket['product_id'],
                        'product_name' => $name,
                        'location'     => 'Branch Stock',
                        'available'    => $availBranch,
                        'requested'    => $reqBranch,
                    ];
                    $messages[] = "{$name} (Branch Stock: Available " . self::formatQty($availBranch) . ", Requested " . self::formatQty($reqBranch) . ")";
                }
            }
        }

        if (!empty($messages)) {
            throw new InsufficientStockException(
                'Insufficient stock for: ' . implode('; ', $messages),
                $shortages
            );
        }
    }

    /**
     * Atomically validate non-negative stock and deduct pieces from both
     * warehouse_stocks (location) and stocks (branch total) inside a DB transaction.
     *
     * @return array{warehouse_stock: ?WarehouseStock, stock: ?Stock, qty_before: float, qty_after: float}
     * @throws InsufficientStockException
     */
    public static function validateAndDeduct(
        int $productId,
        int $branchId,
        ?int $warehouseId,
        float $qtyPieces,
        ?int $variantId = null,
        ?string $productName = null
    ): array {
        $req = round($qtyPieces, 4);
        if ($req <= 0) {
            return [
                'warehouse_stock' => null,
                'stock'           => null,
                'qty_before'      => 0.0,
                'qty_after'       => 0.0,
            ];
        }

        $whId = self::normalizeWarehouseId($warehouseId);
        $snapshot = self::inspectLocationStock($productId, $branchId, $whId, $variantId, true);

        $ws = $snapshot['ws'];
        $mainStock = $snapshot['stock'];
        $availLoc = round($snapshot['available_loc'], 4);

        if ($availLoc < $req || $availLoc <= 0) {
            $name = self::resolveProductName($productId, $productName);
            $locLabel = self::resolveLocationLabel($branchId, $whId);
            throw new InsufficientStockException(
                "Insufficient stock for {$name} at {$locLabel}. Available: " . self::formatQty($availLoc) . ", Requested: " . self::formatQty($req) . ".",
                [[
                    'product_id'   => $productId,
                    'product_name' => $name,
                    'location'     => $locLabel,
                    'available'    => $availLoc,
                    'requested'    => $req,
                ]]
            );
        }

        if ($mainStock) {
            $availBranch = round((float) $mainStock->qty, 4);
            if ($availBranch < $req || $availBranch <= 0) {
                $name = self::resolveProductName($productId, $productName);
                throw new InsufficientStockException(
                    "Insufficient branch stock for {$name}. Available: " . self::formatQty($availBranch) . ", Requested: " . self::formatQty($req) . ".",
                    [[
                        'product_id'   => $productId,
                        'product_name' => $name,
                        'location'     => 'Branch Stock',
                        'available'    => $availBranch,
                        'requested'    => $req,
                    ]]
                );
            }
        }

        // Materialize legacy shop row only when migrating from Stock-only legacy product with positive stock
        if (!$ws && $snapshot['legacy_stock_fallback']) {
            $ws = WarehouseStock::create([
                'product_id'   => $productId,
                'variant_id'   => $variantId,
                'branch_id'    => $branchId,
                'warehouse_id' => $whId,
                'quantity'     => $availLoc,
            ]);
        }

        $afterLoc = max(0.0, round($availLoc - $req, 4));
        if ($ws) {
            $ws->quantity = $afterLoc;
            $ws->save();
        }

        if (!$mainStock) {
            $branchTotalBefore = round((float) WarehouseStock::where('product_id', $productId)
                ->where('branch_id', $branchId)
                ->when($variantId, fn($q) => $q->where('variant_id', $variantId), fn($q) => $q->whereNull('variant_id'))
                ->sum('quantity'), 4);

            $mainStock = Stock::create([
                'product_id'   => $productId,
                'variant_id'   => $variantId,
                'branch_id'    => $branchId,
                'qty'          => $branchTotalBefore,
                'reserved_qty' => 0,
            ]);
        } else {
            $mainStock->qty = max(0.0, round((float) $mainStock->qty - $req, 4));
            $mainStock->save();
        }

        return [
            'warehouse_stock' => $ws,
            'stock'           => $mainStock,
            'qty_before'      => $availLoc,
            'qty_after'       => $afterLoc,
        ];
    }

    /**
     * Inspect current stock row(s) for a specific location with optional pessimistic locking.
     *
     * @return array{ws: ?WarehouseStock, stock: ?Stock, available_loc: float, legacy_stock_fallback: bool}
     */
    public static function inspectLocationStock(
        int $productId,
        int $branchId,
        ?int $whId,
        ?int $variantId = null,
        bool $lock = true
    ): array {
        $wsQuery = WarehouseStock::where('product_id', $productId)
            ->where('branch_id', $branchId)
            ->when($variantId, fn($q) => $q->where('variant_id', $variantId), fn($q) => $q->whereNull('variant_id'));

        if ($whId !== null) {
            $wsQuery->where('warehouse_id', $whId);
        } else {
            $wsQuery->where(function ($q) {
                $q->whereNull('warehouse_id')->orWhere('warehouse_id', 0);
            });
        }

        if ($lock) {
            $wsQuery->lockForUpdate();
        }

        $ws = $wsQuery->first();
        $mainStock = self::queryMainStock($productId, $branchId, $variantId, $lock)->first();

        $legacyFallback = false;
        if ($ws) {
            $availLoc = (float) ($ws->quantity ?? 0);
        } elseif ($whId === null && $mainStock) {
            $hasAnyWhInBranch = WarehouseStock::where('product_id', $productId)
                ->where('branch_id', $branchId)
                ->when($variantId, fn($q) => $q->where('variant_id', $variantId), fn($q) => $q->whereNull('variant_id'))
                ->exists();
            if (!$hasAnyWhInBranch && (float) ($mainStock->qty ?? 0) > 0) {
                $availLoc = (float) $mainStock->qty;
                $legacyFallback = true;
            } else {
                $availLoc = 0.0;
            }
        } else {
            $availLoc = 0.0;
        }

        return [
            'ws'                    => $ws,
            'stock'                 => $mainStock,
            'available_loc'         => $availLoc,
            'legacy_stock_fallback' => $legacyFallback,
        ];
    }

    private static function queryMainStock(int $productId, int $branchId, ?int $variantId, bool $lock)
    {
        $q = Stock::where('product_id', $productId)
            ->where('branch_id', $branchId)
            ->when($variantId, fn($sub) => $sub->where('variant_id', $variantId), fn($sub) => $sub->whereNull('variant_id'));

        return $lock ? $q->lockForUpdate() : $q;
    }

    private static function resolveProductName(int $productId, ?string $fallback = null): string
    {
        if ($fallback) {
            return $fallback;
        }
        return Product::where('id', $productId)->value('item_name') ?? "Product #{$productId}";
    }

    private static function resolveLocationLabel(int $branchId, ?int $whId): string
    {
        if ($whId !== null) {
            return Warehouse::where('id', $whId)->value('warehouse_name') ?? "Warehouse #{$whId}";
        }
        return "Shop (Branch #{$branchId})";
    }

    private static function formatQty(float $qty): string
    {
        $rounded = round($qty, 2);
        return ($rounded == (int) $rounded) ? (string) (int) $rounded : number_format($rounded, 2, '.', '');
    }
}
