<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Thermal Slip - {{ $requisition->req_no }}</title>
    <style>
        @page { size: 80mm auto; margin: 0; }
        * { box-sizing: border-box; }
        body {
            font-family: 'Courier New', monospace;
            font-size: 11px;
            color: #000;
            margin: 0 auto;
            padding: 4mm;
            width: 80mm;
        }
        .center { text-align: center; }
        .right { text-align: right; }
        .bold { font-weight: bold; }
        .line { border-top: 1px dashed #000; margin: 5px 0; }
        .solid-line { border-top: 1px solid #000; margin: 5px 0; }
        table { width: 100%; border-collapse: collapse; }
        th, td { font-size: 10.5px; padding: 2px 0; vertical-align: top; }
        th { border-bottom: 1px dashed #000; text-align: left; }
        .meta td { padding: 1px 0; font-size: 10.5px; }
        .total-row td { font-size: 12px; font-weight: bold; padding-top: 4px; }
        .sig { margin-top: 18px; display: flex; justify-content: space-between; font-size: 9.5px; }
        .sig div { width: 45%; text-align: center; border-top: 1px dashed #000; padding-top: 3px; }
        @media print { .no-print { display: none; } }
    </style>
</head>
<body onload="window.print()">
    <div class="no-print center" style="margin-bottom: 8px;">
        <button onclick="window.print()" style="padding: 5px 12px; font-size: 12px; cursor: pointer;">Print Thermal</button>
    </div>

    <div class="center">
        <div class="bold" style="font-size: 14px;">{{ strtoupper($requisition->branch?->name ?? 'PROWAVE ERP') }}</div>
        @if($requisition->branch?->address)
            <div style="font-size: 10px;">{{ $requisition->branch->address }}</div>
        @endif
        <div class="bold" style="margin-top: 4px; font-size: 12px;">PURCHASE REQUISITION</div>
        <div style="font-size: 10px;">[ {{ strtoupper($requisition->status) }} ]</div>
    </div>

    <div class="line"></div>

    <table class="meta">
        <tr>
            <td class="bold">Req #:</td>
            <td class="right">{{ $requisition->req_no }}</td>
        </tr>
        <tr>
            <td class="bold">Date:</td>
            <td class="right">{{ $requisition->req_date?->format('d-m-Y') }}</td>
        </tr>
        <tr>
            <td class="bold">Vendor:</td>
            <td class="right">{{ $requisition->vendor?->name ?? $requisition->local_vendor_name ?? 'Local Market' }}</td>
        </tr>
        <tr>
            <td class="bold">By:</td>
            <td class="right">{{ $requisition->creator?->name ?? 'Admin' }}</td>
        </tr>
    </table>

    <div class="line"></div>

    <table>
        <thead>
            <tr>
                <th style="width: 48%;">Item</th>
                <th style="width: 14%;" class="right">Qty</th>
                <th style="width: 18%;" class="right">Rate</th>
                <th style="width: 20%;" class="right">Total</th>
            </tr>
        </thead>
        <tbody>
            @foreach($requisition->items as $item)
                <tr>
                    <td>
                        {{ $item->product?->item_name ?? '-' }}
                        @if($item->variant)
                            <br><small>({{ $item->variant->color ?: $item->variant->variant_name }})</small>
                        @endif
                    </td>
                    <td class="right">{{ number_format((float)$item->qty, 2) }}</td>
                    <td class="right">{{ number_format((float)$item->rate, 0) }}</td>
                    <td class="right">{{ number_format((float)$item->total, 0) }}</td>
                </tr>
            @endforeach
        </tbody>
    </table>

    <div class="solid-line"></div>

    <table>
        <tr class="total-row">
            <td>GRAND TOTAL</td>
            <td class="right">Rs. {{ number_format((float)$requisition->total_amount, 2) }}</td>
        </tr>
        @if((float)$requisition->paid_amount > 0)
            <tr>
                <td>Paid Amount</td>
                <td class="right">Rs. {{ number_format((float)$requisition->paid_amount, 2) }}</td>
            </tr>
            <tr>
                <td class="bold">Balance</td>
                <td class="right bold">Rs. {{ number_format(max(0, (float)$requisition->total_amount - (float)$requisition->paid_amount), 2) }}</td>
            </tr>
        @endif
    </table>

    @if($requisition->remarks)
        <div class="line"></div>
        <div style="font-size: 10px;"><strong>Note:</strong> {{ $requisition->remarks }}</div>
    @endif

    <div class="sig">
        <div>Prepared By</div>
        <div>Approved By</div>
    </div>

    <div class="line" style="margin-top: 12px;"></div>
    <div class="center" style="font-size: 9.5px;">Printed: {{ now()->format('d-m-Y h:i A') }}</div>
</body>
</html>
