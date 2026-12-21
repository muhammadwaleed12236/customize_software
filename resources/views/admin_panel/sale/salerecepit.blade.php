<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Receipt</title>

<style>
body {
    font-family: 'Courier New', monospace;
    font-size: 12px;
    margin: 0;
}
.receipt-container {
    max-width: 340px;
    margin: auto;
    padding: 10px;
}
.center { text-align:center }
.bold { font-weight:bold }
.line { border-top:1px dashed #000; margin:6px 0 }
table { width:100%; border-collapse:collapse }
th, td { font-size:11px; padding:2px 0 }
th { text-align:left }
td:last-child, th:last-child { text-align:right }
.footer { text-align:center; margin-top:8px; font-size:11px }
</style>
</head>

<body>
<div class="receipt-container">

    {{-- HEADER --}}
    <div class="center">
        <div class="bold" style="font-size:14px;">AMEER & SONS</div>
        <div>EXCLUSIVE STORE</div>
        <div>Hyderabad</div>
    </div>

    <div class="line"></div>
    <div class="center bold">DELIVERY RECEIPT</div>
    <div class="line"></div>

    @php
        $record    = $booking ?? $sale ?? null;
        $lineItems = $items ?? $saleItems ?? [];
        $invoiceNo = $record->invoice_no ?? ('#' . ($record->id ?? '-'));
        $custName  = $record->customer?->customer_name ?? $record->party_type ?? 'Walk-in Customer';
        $custAddr  = $record->address ?? $record->customer?->address ?? '-';
        $recDate   = $record?->created_at ? \Carbon\Carbon::parse($record->created_at)->format('d-m-Y H:i') : '-';
        $totalQty  = $record->quantity ?? $record->total_items ?? collect($lineItems)->sum(fn($x) => (float)(is_array($x) ? ($x['qty'] ?? 0) : ($x->sales_qty ?? $x->qty ?? 0)));
        $subTotal  = (float)($record->sub_total2 ?? $record->total_bill_amount ?? $record->total_net ?? 0);
        $discount  = (float)($record->discount_amount ?? $record->total_extradiscount ?? 0);
        $netAmount = (float)($record->total_net ?? ($subTotal - $discount));
    @endphp

    {{-- DETAILS --}}
    <table>
        <tr>
            <th>Invoice:</th>
            <td>{{ $invoiceNo }}</td>
        </tr>
        <tr>
            <th>Customer:</th>
            <td>{{ $custName }}</td>
        </tr>
        <tr>
            <th>Address:</th>
            <td>{{ $custAddr }}</td>
        </tr>
        <tr>
            <th>Date:</th>
            <td>{{ $recDate }}</td>
        </tr>
    </table>

    <div class="line"></div>

    {{-- ITEMS --}}
    <table>
        <thead>
            <tr>
                <th>Item</th>
                <th>Qty</th>
                <th>Rate</th>
                <th>Amt</th>
            </tr>
        </thead>
        <tbody>
            @foreach($lineItems as $it)
            @php
                if (is_array($it)) {
                    $itName = $it['item_name'] ?? '-';
                    $itQty  = $it['qty'] ?? 0;
                    $itRate = (float)($it['price'] ?? 0);
                    $itAmt  = (float)($it['total'] ?? 0);
                } else {
                    $rawUrdu = $it->product->item_name_urdu ?? $it->product->urdu_name ?? null;
                    $pUrdu = !empty(trim($rawUrdu ?? '')) ? trim($rawUrdu) : null;
                    $itName = !empty($pUrdu) ? $pUrdu : ($it->product->item_name ?? $it->item_name ?? '-');
                    $itQty  = $it->sales_qty ?? $it->qty ?? 0;
                    $itRate = (float)($it->retail_price ?? $it->price ?? 0);
                    $itAmt  = (float)($it->amount ?? $it->total ?? 0);
                }
            @endphp
            <tr>
                <td>{{ $itName }}</td>
                <td>{{ $itQty }}</td>
                <td>{{ number_format($itRate, 0) }}</td>
                <td>{{ number_format($itAmt, 0) }}</td>
            </tr>
            @endforeach
        </tbody>
    </table>

    <div class="line"></div>

    {{-- TOTALS --}}
    <table>
        <tr>
            <th>Total Qty</th>
            <td>{{ $totalQty }}</td>
        </tr>
        <tr>
            <th>Sub Total</th>
            <td>{{ number_format($subTotal, 0) }}</td>
        </tr>
        <tr>
            <th>Discount</th>
            <td>{{ number_format($discount, 0) }}</td>
        </tr>
        <tr class="bold">
            <th>Net Amount</th>
            <td>{{ number_format($netAmount, 0) }}</td>
        </tr>
    </table>

    <div class="line"></div>

    <div class="footer">
        <div>Goods once sold will not be returned</div>
        <div>*** THANK YOU – VISIT AGAIN ***</div>
    </div>

</div>

<script>
window.onload = function () {
    window.print();
};
</script>

</body>
</html>
