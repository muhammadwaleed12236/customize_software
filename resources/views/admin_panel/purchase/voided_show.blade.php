@extends('admin_panel.layout.app')

@section('content')
@can('purchase.view')
<div class="container py-4">
    <div class="d-flex justify-content-between align-items-center mb-3 no-print">
        <a href="{{ route('purchase.voided') }}" class="btn btn-sm btn-outline-secondary font-weight-bold">
            <i class="fas fa-arrow-left me-1"></i> Back to Voided Invoices
        </a>
        <button onclick="window.print()" class="btn btn-sm btn-dark font-weight-bold">
            <i class="fas fa-print me-1"></i> Print Reference
        </button>
    </div>

    <div class="card border-danger shadow-sm" style="border-radius: 12px; overflow: hidden;">
        <div class="card-header bg-danger text-white d-flex justify-content-between align-items-center py-3 px-4">
            <div>
                <h5 class="mb-0 font-weight-bold text-white">
                    <i class="fas fa-ban me-2"></i> VOIDED PURCHASE INVOICE (REFERENCE ONLY)
                </h5>
                <small class="text-white-50">
                    Voided on: {{ $purchase->deleted_at ? \Carbon\Carbon::parse($purchase->deleted_at)->format('d M, Y h:i A') : '-' }}
                </small>
            </div>
            <div class="text-end">
                <span class="badge bg-light text-danger px-3 py-2 font-weight-bold" style="font-size: 13px;">
                    {{ $purchase->formatted_invoice ?? $purchase->invoice_no }}
                </span>
            </div>
        </div>

        <div class="card-body p-4 bg-white">
            <div class="row mb-4">
                <div class="col-md-6">
                    <p class="mb-1 text-muted small text-uppercase font-weight-bold">Supplier / Party</p>
                    <h6 class="font-weight-bold text-dark mb-1">
                        @if($purchase->party_type === 'customer' || $purchase->customer_id)
                            {{ $purchase->customer->customer_name ?? $purchase->vendor_name ?? 'Customer' }}
                        @else
                            {{ $purchase->vendor->name ?? $purchase->vendor_name ?? 'Local Supplier' }}
                        @endif
                    </h6>
                    <div class="text-muted small">Branch: <strong>{{ $purchase->branch->name ?? '-' }}</strong></div>
                    <div class="text-muted small">Destination: <strong>{{ $purchase->warehouse->warehouse_name ?? 'Branch Inventory' }}</strong></div>
                </div>
                <div class="col-md-6 text-md-end">
                    <p class="mb-1 text-muted small text-uppercase font-weight-bold">Invoice Details</p>
                    <div class="small">Invoice Date: <strong>{{ $purchase->purchase_date ? \Carbon\Carbon::parse($purchase->purchase_date)->format('d M, Y') : '-' }}</strong></div>
                    <div class="small">Purchase Type: <strong class="text-uppercase">{{ $purchase->purchase_type ?? 'local' }}</strong></div>
                    @if(!empty($purchase->manual_invoice))
                        <div class="small">Manual Bill #: <strong>{{ $purchase->manual_invoice }}</strong></div>
                    @endif
                </div>
            </div>

            <div class="table-responsive">
                <table class="table table-bordered align-middle">
                    <thead class="table-light">
                        <tr>
                            <th class="text-center" style="width: 50px;">#</th>
                            <th>Item Description</th>
                            <th class="text-center">Unit</th>
                            <th class="text-center">Qty</th>
                            <th class="text-end">Unit Rate</th>
                            <th class="text-end">Discount</th>
                            <th class="text-end">Line Total</th>
                        </tr>
                    </thead>
                    <tbody>
                        @if($purchase->items->count() > 0)
                            @foreach($purchase->items as $idx => $item)
                                <tr>
                                    <td class="text-center">{{ $idx + 1 }}</td>
                                    <td>
                                        <div class="font-weight-bold">{{ $item->product->item_name ?? 'N/A' }}</div>
                                        <small class="text-muted">{{ $item->product->model ?? '' }}</small>
                                    </td>
                                    <td class="text-center text-uppercase">{{ $item->unit ?? '-' }}</td>
                                    <td class="text-center font-weight-bold">{{ (float)$item->qty }}</td>
                                    <td class="text-end">Rs. {{ number_format((float)$item->price, 2) }}</td>
                                    <td class="text-end text-danger">Rs. {{ number_format((float)$item->item_discount, 2) }}</td>
                                    <td class="text-end font-weight-bold">Rs. {{ number_format((float)$item->line_total, 2) }}</td>
                                </tr>
                            @endforeach
                        @elseif(isset($fallbackMovements) && $fallbackMovements->count() > 0)
                            @foreach($fallbackMovements as $idx => $mov)
                                <tr>
                                    <td class="text-center">{{ $idx + 1 }}</td>
                                    <td>
                                        <div class="font-weight-bold">{{ $mov->item_name ?? 'N/A' }}</div>
                                        <small class="text-muted">{{ $mov->model ?? '' }}</small>
                                    </td>
                                    <td class="text-center text-muted">-</td>
                                    <td class="text-center font-weight-bold">{{ (float)$mov->qty }}</td>
                                    <td class="text-end text-muted">-</td>
                                    <td class="text-end text-muted">-</td>
                                    <td class="text-end text-muted"><small>From Stock Log</small></td>
                                </tr>
                            @endforeach
                        @else
                            <tr>
                                <td colspan="7" class="text-center text-muted py-3">No line items recorded.</td>
                            </tr>
                        @endif
                    </tbody>
                </table>
            </div>

            <div class="row justify-content-end mt-3">
                <div class="col-md-5">
                    <table class="table table-sm table-borderless">
                        <tr>
                            <td class="text-muted">Subtotal:</td>
                            <td class="text-end font-weight-bold">Rs. {{ number_format((float)$purchase->subtotal, 2) }}</td>
                        </tr>
                        <tr>
                            <td class="text-muted">Discount:</td>
                            <td class="text-end text-danger">- Rs. {{ number_format((float)$purchase->discount, 2) }}</td>
                        </tr>
                        <tr>
                            <td class="text-muted">Extra Cost:</td>
                            <td class="text-end">+ Rs. {{ number_format((float)$purchase->extra_cost, 2) }}</td>
                        </tr>
                        <tr class="border-top">
                            <td class="font-weight-bold text-dark">Original Net Amount:</td>
                            <td class="text-end font-weight-bold text-danger" style="font-size: 15px;">Rs. {{ number_format((float)$purchase->net_amount, 2) }}</td>
                        </tr>
                    </table>
                </div>
            </div>

            @if(!empty($purchase->note))
                <div class="alert alert-light border mt-3 mb-0 small">
                    <strong>Note:</strong> {{ $purchase->note }}
                </div>
            @endif
        </div>
    </div>
</div>
@else
<div class="container py-5 text-center">
    <div class="alert alert-danger shadow">Access Denied: You do not have 'purchase.view' permission.</div>
</div>
@endcan
@endsection
