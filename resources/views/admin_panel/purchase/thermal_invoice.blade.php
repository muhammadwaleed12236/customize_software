<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Thermal Purchase Invoice - {{ $purchase->invoice_no }}</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <style>
        *, *::before, *::after {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
            color: #000000 !important;
            -webkit-print-color-adjust: exact !important;
            print-color-adjust: exact !important;
        }

        body {
            font-family: Arial, Helvetica, sans-serif;
            background: #eef2f5;
            font-size: 11px;
            line-height: 1.35;
            color: #000000 !important;
            -webkit-font-smoothing: antialiased;
        }

        .receipt-action-bar {
            width: 80mm;
            max-width: 80mm;
            margin: 15px auto 6px auto;
            display: flex;
            justify-content: space-between;
            align-items: center;
            gap: 8px;
        }

        .btn-thermal-print {
            background: #000000 !important;
            color: #ffffff !important;
            border: 1px solid #000000 !important;
            font-weight: bold !important;
            font-size: 12px !important;
            padding: 7px 14px !important;
            border-radius: 4px;
            cursor: pointer;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            gap: 6px;
            text-transform: uppercase;
            flex: 1;
            font-family: Arial, Helvetica, sans-serif;
        }
        .btn-thermal-print * {
            color: #ffffff !important;
        }

        .btn-thermal-close {
            background: #ffffff !important;
            color: #000000 !important;
            border: 1px solid #000000 !important;
            font-weight: bold !important;
            font-size: 12px !important;
            padding: 7px 14px !important;
            border-radius: 4px;
            cursor: pointer;
            text-transform: uppercase;
            font-family: Arial, Helvetica, sans-serif;
        }

        .thermal-receipt {
            width: 80mm;
            max-width: 80mm;
            margin: 8px auto 35px auto;
            background: #ffffff;
            padding: 5mm;
            border: 1px solid #333333;
            box-shadow: 0 2px 10px rgba(0, 0, 0, 0.12);
            font-size: 11px;
        }

        .header {
            text-align: center;
            border-bottom: 1px dashed #000;
            padding-bottom: 3.5mm;
            margin-bottom: 3.5mm;
        }

        .company-name {
            font-size: 15px;
            font-weight: 800;
            text-transform: uppercase;
            margin-bottom: 2px;
        }

        .company-sub {
            font-size: 10px;
            margin-bottom: 2px;
        }

        .doc-badge {
            display: inline-block;
            margin-top: 4px;
            padding: 2px 8px;
            border: 1px solid #000;
            font-size: 10.5px;
            font-weight: 800;
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }

        .meta-section {
            border-bottom: 1px dashed #000;
            padding-bottom: 3mm;
            margin-bottom: 3mm;
            font-size: 10.5px;
        }

        .meta-row {
            display: flex;
            justify-content: space-between;
            gap: 6px;
            margin-bottom: 2px;
        }

        .meta-label {
            font-weight: 700;
            white-space: nowrap;
        }

        .meta-val {
            text-align: right;
            word-break: break-word;
        }

        table.items-table {
            width: 100%;
            border-collapse: collapse;
            font-size: 10.5px;
            margin-bottom: 3mm;
        }

        table.items-table thead th {
            border-top: 1px solid #000;
            border-bottom: 1px solid #000;
            padding: 3px 2px;
            font-weight: 800;
            text-align: left;
        }

        table.items-table tbody td {
            padding: 4px 2px;
            border-bottom: 1px dotted #999;
            vertical-align: top;
        }

        .text-right { text-align: right !important; }
        .text-center { text-align: center !important; }

        .totals-section {
            border-top: 1px dashed #000;
            padding-top: 3mm;
            font-size: 11px;
        }

        .total-row {
            display: flex;
            justify-content: space-between;
            margin-bottom: 2px;
        }

        .total-row.grand {
            border-top: 1px solid #000;
            border-bottom: 1px solid #000;
            padding: 4px 0;
            margin: 4px 0;
            font-size: 13px;
            font-weight: 800;
        }

        .status-box {
            text-align: center;
            margin: 4mm 0 3mm 0;
            padding: 3px;
            border: 1px dashed #000;
            font-weight: 800;
            font-size: 10.5px;
            text-transform: uppercase;
        }

        .note-box {
            font-size: 10px;
            border-top: 1px dashed #000;
            padding-top: 2.5mm;
            margin-top: 2.5mm;
            word-wrap: break-word;
        }

        .footer {
            text-align: center;
            font-size: 9.5px;
            border-top: 1px dashed #000;
            padding-top: 3mm;
            margin-top: 4mm;
        }

        @media print {
            @page {
                size: 80mm auto;
                margin: 0;
            }
            body {
                background: #ffffff !important;
                margin: 0 !important;
                padding: 0 !important;
            }
            .receipt-action-bar {
                display: none !important;
            }
            .thermal-receipt {
                width: 80mm !important;
                max-width: 80mm !important;
                margin: 0 !important;
                border: none !important;
                box-shadow: none !important;
                padding: 4mm !important;
            }
        }
    </style>
</head>
<body>
    <div class="receipt-action-bar">
        <button type="button" class="btn-thermal-print" onclick="window.print()">
            <i class="fas fa-print"></i> Print Thermal
        </button>
        <button type="button" class="btn-thermal-close" onclick="window.close()">
            Close
        </button>
    </div>

    <div class="thermal-receipt">
        <div class="header">
            <div class="company-name">{{ $purchase->branch->name ?? config('app.name', 'ERP System') }}</div>
            @if(!empty($purchase->branch->address))
                <div class="company-sub">{{ $purchase->branch->address }}</div>
            @endif
            @if(!empty($purchase->branch->phone))
                <div class="company-sub">Ph: {{ $purchase->branch->phone }}</div>
            @endif
            <div class="doc-badge">Purchase Invoice</div>
        </div>

        <div class="meta-section">
            <div class="meta-row">
                <span class="meta-label">Invoice #:</span>
                <span class="meta-val"><strong>{{ $purchase->formatted_invoice ?? $purchase->invoice_no }}</strong></span>
            </div>
            <div class="meta-row">
                <span class="meta-label">Date:</span>
                <span class="meta-val">{{ \Carbon\Carbon::parse($purchase->purchase_date)->format('d M, Y') }}</span>
            </div>
            <div class="meta-row">
                <span class="meta-label">Type:</span>
                <span class="meta-val">{{ strtoupper($purchase->purchase_type ?? 'LOCAL') }}</span>
            </div>
            @if(!empty($purchase->manual_invoice))
                <div class="meta-row">
                    <span class="meta-label">M. Bill #:</span>
                    <span class="meta-val">{{ $purchase->manual_invoice }}</span>
                </div>
            @endif
            @if(!empty($purchase->vendor_invoice_no))
                <div class="meta-row">
                    <span class="meta-label">Vendor Inv #:</span>
                    <span class="meta-val">{{ $purchase->vendor_invoice_no }}</span>
                </div>
            @endif
            <div class="meta-row">
                <span class="meta-label">Supplier:</span>
                <span class="meta-val">
                    @if($purchase->party_type === 'customer' || $purchase->customer_id)
                        {{ $purchase->customer->customer_name ?? $purchase->vendor_name ?? 'Walk-in Customer' }}
                    @else
                        {{ $purchase->vendor->name ?? $purchase->vendor_name ?? 'Local Supplier' }}
                    @endif
                </span>
            </div>
            <div class="meta-row">
                <span class="meta-label">Destination:</span>
                <span class="meta-val">{{ $purchase->warehouse->warehouse_name ?? 'Branch Inventory' }}</span>
            </div>
        </div>

        @php
            $groupedItems = $purchase->items->groupBy(function($item) {
                return $item->product_id . '-' . $item->packing_type . '-' . $item->unit;
            });
            $totalQtySum = 0;
        @endphp

        <table class="items-table">
            <thead>
                <tr>
                    <th style="width: 44%;">Item</th>
                    <th class="text-center" style="width: 16%;">Qty</th>
                    <th class="text-right" style="width: 18%;">Rate</th>
                    <th class="text-right" style="width: 22%;">Total</th>
                </tr>
            </thead>
            <tbody>
                @foreach($groupedItems as $items)
                    @php
                        $first = $items->first();
                        $totalQty = (float) $items->sum('qty');
                        $totalLine = (float) $items->sum('line_total');
                        $totalDisc = (float) $items->sum('item_discount');
                        $totalQtySum += $totalQty;
                    @endphp
                    <tr>
                        <td>
                            <strong>{{ $first->product->item_name ?? 'N/A' }}</strong>
                            @if(!empty($first->product->model))
                                <div style="font-size: 9px;">{{ $first->product->model }}</div>
                            @endif
                            @if($totalDisc > 0)
                                <div style="font-size: 9px;">Disc: -{{ number_format($totalDisc, 2) }}</div>
                            @endif
                        </td>
                        <td class="text-center">
                            {{ $totalQty }}
                            @if(!empty($first->unit))
                                <div style="font-size: 8.5px; text-transform: uppercase;">{{ $first->unit }}</div>
                            @endif
                        </td>
                        <td class="text-right">{{ number_format((float)$first->price, 2) }}</td>
                        <td class="text-right"><strong>{{ number_format($totalLine, 2) }}</strong></td>
                    </tr>
                @endforeach
            </tbody>
        </table>

        <div class="totals-section">
            <div class="total-row">
                <span>Total Items / Qty:</span>
                <span><strong>{{ $groupedItems->count() }} / {{ $totalQtySum }}</strong></span>
            </div>
            <div class="total-row">
                <span>Subtotal:</span>
                <span>Rs. {{ number_format((float)$purchase->subtotal, 2) }}</span>
            </div>
            @if((float)$purchase->discount > 0)
                <div class="total-row">
                    <span>Discount:</span>
                    <span>- Rs. {{ number_format((float)$purchase->discount, 2) }}</span>
                </div>
            @endif
            @if((float)$purchase->extra_cost > 0)
                <div class="total-row">
                    <span>Extra Cost / Freight:</span>
                    <span>+ Rs. {{ number_format((float)$purchase->extra_cost, 2) }}</span>
                </div>
            @endif
            <div class="total-row grand">
                <span>NET AMOUNT:</span>
                <span>Rs. {{ number_format((float)$purchase->net_amount, 2) }}</span>
            </div>
            <div class="total-row">
                <span>Paid Amount:</span>
                <span>Rs. {{ number_format((float)$purchase->paid_amount, 2) }}</span>
            </div>
            <div class="total-row">
                <span><strong>Due Balance:</strong></span>
                <span><strong>Rs. {{ number_format((float)$purchase->due_amount, 2) }}</strong></span>
            </div>
        </div>

        <div class="status-box">
            @if((float)$purchase->due_amount <= 0)
                Status: PAID
            @elseif((float)$purchase->paid_amount > 0)
                Status: PARTIAL PAID (DUE: Rs. {{ number_format((float)$purchase->due_amount, 2) }})
            @else
                Status: UNPAID / DUE
            @endif
        </div>

        @if(!empty($purchase->note))
            <div class="note-box">
                <strong>Note:</strong> {{ $purchase->note }}
            </div>
        @endif

        <div class="footer">
            <div>Printed: {{ now()->format('d M, Y h:i A') }}</div>
            <div>Thank you for your business!</div>
        </div>
    </div>
</body>
</html>
