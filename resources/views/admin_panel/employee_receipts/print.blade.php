<!DOCTYPE html>
<html>
<head>
    <title>Salesman Recovery Receipt - {{ $voucher->voucher_no }}</title>
    <style>
        @page { size: A4; margin: 0; }
        body { font-family: 'Segoe UI', Arial, sans-serif; font-size: 13px; color: #1e293b; margin: 0; padding: 15mm; }
        .box { border: 2px solid #1e293b; border-radius: 8px; padding: 18px 22px; max-width: 720px; margin: 0 auto; }
        .header { display: flex; justify-content: space-between; align-items: center; border-bottom: 2px solid #1e293b; padding-bottom: 10px; margin-bottom: 14px; }
        .title { font-size: 20px; font-weight: 800; margin: 0; }
        .subtitle { font-size: 14px; font-weight: 700; color: #1d4ed8; text-align: right; margin: 0; }
        .badge { display: inline-block; padding: 2px 8px; border-radius: 4px; font-size: 11px; font-weight: 700; background: #e2e8f0; }
        table { width: 100%; border-collapse: collapse; margin: 12px 0; }
        td { padding: 7px 10px; border: 1px solid #cbd5e1; }
        .label { background: #f8fafc; font-weight: 700; width: 32%; }
        .amount-box { text-align: center; background: #ecfdf5; border: 1.5px solid #10b981; border-radius: 6px; padding: 10px; font-size: 18px; font-weight: 800; color: #065f46; margin: 14px 0; }
        .sigs { display: flex; justify-content: space-between; margin-top: 50px; }
        .sig { width: 30%; text-align: center; border-top: 1px solid #334155; padding-top: 5px; font-size: 12px; font-weight: 600; }
        @media print { .no-print { display: none; } }
    </style>
</head>
<body onload="window.print()">
    <div class="no-print" style="text-align:right; max-width:720px; margin:0 auto 10px;">
        <button onclick="window.print()" style="padding:6px 14px; background:#1e293b; color:#fff; border:none; border-radius:4px; cursor:pointer;">Print Receipt</button>
    </div>
    <div class="box">
        <div class="header">
            <div>
                <h1 class="title">{{ $voucher->branch?->name ?? 'PROWAVE ERP' }}</h1>
                <div style="font-size:12px; color:#64748b;">Field Recovery / Salesman Receipt Voucher</div>
            </div>
            <div>
                <div class="subtitle">{{ $voucher->voucher_no }}</div>
                <div style="text-align:right; margin-top:4px;"><span class="badge">{{ strtoupper($voucher->status) }}</span></div>
            </div>
        </div>

        <table>
            <tr>
                <td class="label">Collection Date &amp; Time</td>
                <td>{{ $voucher->collection_date?->format('d M Y') }} {{ $voucher->collection_time ? '— ' . $voucher->collection_time : '' }}</td>
            </tr>
            <tr>
                <td class="label">Customer Name</td>
                <td><strong>{{ $voucher->customer?->customer_name ?? '—' }}</strong> {{ $voucher->customer?->mobile ? '(' . $voucher->customer->mobile . ')' : '' }}</td>
            </tr>
            <tr>
                <td class="label">Collected By (Salesman)</td>
                <td><strong>{{ $voucher->employee?->name ?? '—' }}</strong></td>
            </tr>
            <tr>
                <td class="label">Payment Mode</td>
                <td>{{ strtoupper($voucher->payment_mode) }}
                    @if($voucher->instrument_no) — #{{ $voucher->instrument_no }} @endif
                    @if($voucher->instrument_date) (Due: {{ $voucher->instrument_date->format('d M Y') }}) @endif
                </td>
            </tr>
            @if($voucher->status === 'posted')
                <tr>
                    <td class="label">Received Into Account</td>
                    <td>{{ $voucher->account?->title ?? '—' }} (Posted by {{ $voucher->poster?->name ?? 'Accounts' }} on {{ $voucher->posted_at?->format('d M Y H:i') }})</td>
                </tr>
            @endif
            @if($voucher->remarks)
                <tr>
                    <td class="label">Remarks</td>
                    <td>{{ $voucher->remarks }}</td>
                </tr>
            @endif
        </table>

        <div class="amount-box">
            Received Amount: Rs. {{ number_format((float)$voucher->amount, 2) }}
        </div>

        <div class="sigs">
            <div class="sig">Customer Signature</div>
            <div class="sig">Collected By ({{ $voucher->employee?->name ?? 'Employee' }})</div>
            <div class="sig">Received By (Accounts)</div>
        </div>
    </div>
</body>
</html>
