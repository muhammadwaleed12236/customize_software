<!DOCTYPE html>
<html>
<head>
    <title>Purchase Requisition Slip - {{ $requisition->req_no }}</title>
    <style>
        @page { size: A4; margin: 0; }
        body { font-family: 'Segoe UI', Arial, sans-serif; font-size: 13px; color: #1e293b; margin: 0; padding: 15mm; }
        .top-header { display: flex; justify-content: space-between; align-items: center; border-bottom: 3px solid #1e293b; padding-bottom: 12px; margin-bottom: 16px; }
        .brand-title { font-size: 22px; font-weight: 800; color: #0f172a; margin: 0; letter-spacing: 0.5px; }
        .doc-title { font-size: 16px; font-weight: 700; color: #1d4ed8; text-transform: uppercase; margin: 0; text-align: right; }
        .meta-box { display: flex; justify-content: space-between; background: #f8fafc; border: 1px solid #cbd5e1; border-radius: 6px; padding: 10px 14px; margin-bottom: 16px; }
        .meta-col p { margin: 3px 0; font-size: 12.5px; }
        .badge { display: inline-block; padding: 2px 8px; border-radius: 4px; font-size: 11px; font-weight: 700; background: #e2e8f0; color: #0f172a; }
        table { width: 100%; border-collapse: collapse; margin-top: 8px; }
        th { background: #1e293b; color: #ffffff; padding: 8px 10px; font-size: 12px; text-transform: uppercase; border: 1px solid #1e293b; }
        td { border: 1px solid #cbd5e1; padding: 7px 10px; font-size: 12.5px; }
        tbody tr:nth-child(even) { background: #f8fafc; }
        .text-end { text-align: right; }
        tfoot th { background: #f1f5f9; color: #0f172a; border: 1px solid #cbd5e1; font-size: 13px; }
        .signatures { display: flex; justify-content: space-between; margin-top: 60px; padding-top: 10px; }
        .sig-box { width: 28%; text-align: center; border-top: 1px solid #334155; padding-top: 6px; font-size: 12px; font-weight: 600; color: #334155; }
        @media print { .no-print { display: none; } }
    </style>
</head>
<body onload="window.print()">
    <div class="no-print" style="margin-bottom:12px; text-align:right;">
        <button onclick="window.print()" style="padding:6px 14px; background:#1e293b; color:#fff; border:none; border-radius:4px; cursor:pointer;">Print Slip</button>
    </div>

    <div class="top-header">
        <div>
            <h1 class="brand-title">{{ $requisition->branch?->name ?? 'PROWAVE ERP' }}</h1>
            <div style="font-size:12px; color:#64748b;">{{ $requisition->branch?->address ?? 'Corporate Inventory & Accounts' }}</div>
        </div>
        <div>
            <h2 class="doc-title">Purchase Requisition Slip</h2>
            <div style="text-align:right; font-size:12px; margin-top:4px;">
                <strong>Req #:</strong> {{ $requisition->req_no }} &nbsp;|&nbsp;
                <span class="badge">{{ strtoupper($requisition->status) }}</span>
            </div>
        </div>
    </div>

    <div class="meta-box">
        <div class="meta-col">
            <p><strong>Vendor:</strong> {{ $requisition->vendor?->name ?? $requisition->local_vendor_name ?? 'Local Market' }}</p>
            <p><strong>Branch:</strong> {{ $requisition->branch?->name ?? '—' }}</p>
        </div>
        <div class="meta-col" style="text-align:right;">
            <p><strong>Date:</strong> {{ $requisition->req_date?->format('d M Y') }}</p>
            <p><strong>Prepared By:</strong> {{ $requisition->creator?->name ?? 'Admin' }}</p>
        </div>
    </div>

    <table>
        <thead>
            <tr>
                <th style="width:6%;">#</th>
                <th style="width:16%;">Item Code</th>
                <th style="width:40%;">Item Name</th>
                <th class="text-end" style="width:12%;">Qty</th>
                <th class="text-end" style="width:13%;">Est. Rate</th>
                <th class="text-end" style="width:13%;">Total (Rs.)</th>
            </tr>
        </thead>
        <tbody>
            @foreach($requisition->items as $idx => $item)
                <tr>
                    <td>{{ $idx + 1 }}</td>
                    <td><strong>{{ $item->product?->item_code }}</strong></td>
                    <td>{{ $item->product?->item_name }}</td>
                    <td class="text-end">{{ number_format($item->qty, 2) }}</td>
                    <td class="text-end">{{ number_format($item->rate, 2) }}</td>
                    <td class="text-end"><strong>{{ number_format($item->total, 2) }}</strong></td>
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
        <p style="margin-top:12px;"><strong>Remarks:</strong> {{ $requisition->remarks }}</p>
    @endif

    <div class="signatures">
        <div class="sig-box">Prepared By</div>
        <div class="sig-box">Approved By (Accountant)</div>
        <div class="sig-box">Received By</div>
    </div>
</body>
</html>
