<!DOCTYPE html>
<html>
<head>
    <title>Purchase Requisition Slip - {{ $requisition->req_no }}</title>
    <style>
        body { font-family: Arial, sans-serif; font-size: 13px; margin: 20px; }
        .header { text-align: center; border-bottom: 2px solid #000; padding-bottom: 10px; margin-bottom: 15px; }
        table { width: 100%; border-collapse: collapse; margin-top: 10px; }
        th, td { border: 1px solid #333; padding: 6px 8px; text-align: left; }
        th { background: #f2f2f2; }
        .text-end { text-align: right; }
        @media print { .no-print { display: none; } }
    </style>
</head>
<body onload="window.print()">
    <div class="no-print" style="margin-bottom:10px;">
        <button onclick="window.print()">Print</button>
    </div>
    <div class="header">
        <h2 style="margin:0;">PURCHASE REQUISITION SLIP</h2>
        <div><strong>Req #:</strong> {{ $requisition->req_no }} | <strong>Date:</strong> {{ $requisition->req_date?->format('d-m-Y') }} | <strong>Status:</strong> {{ strtoupper($requisition->status) }}</div>
    </div>
    <p><strong>Branch:</strong> {{ $requisition->branch?->name ?? '—' }} &nbsp;|&nbsp; <strong>Vendor / Market:</strong> {{ $requisition->vendor?->name ?? $requisition->local_vendor_name ?? 'Local Market' }}</p>
    <table>
        <thead>
            <tr>
                <th>#</th>
                <th>Item Code</th>
                <th>Item Name</th>
                <th class="text-end">Qty</th>
                <th class="text-end">Est. Rate</th>
                <th class="text-end">Total</th>
            </tr>
        </thead>
        <tbody>
            @foreach($requisition->items as $idx => $item)
                <tr>
                    <td>{{ $idx + 1 }}</td>
                    <td>{{ $item->product?->item_code }}</td>
                    <td>{{ $item->product?->item_name }}</td>
                    <td class="text-end">{{ number_format($item->qty, 2) }}</td>
                    <td class="text-end">{{ number_format($item->rate, 2) }}</td>
                    <td class="text-end">{{ number_format($item->total, 2) }}</td>
                </tr>
            @endforeach
        </tbody>
        <tfoot>
            <tr>
                <th colspan="5" class="text-end">Grand Total:</th>
                <th class="text-end">Rs. {{ number_format($requisition->total_amount, 2) }}</th>
            </tr>
        </tfoot>
    </table>
    @if($requisition->remarks)
        <p><strong>Remarks:</strong> {{ $requisition->remarks }}</p>
    @endif
</body>
</html>
