@extends('admin_panel.layout.app')

@section('content')
@can('purchase.view')
<div class="container-fluid px-4 py-3" style="background: #f8fafc; min-height: 100vh;">
    <div class="d-flex justify-content-between align-items-center flex-wrap gap-3 mb-3 p-3 bg-white rounded-3 shadow-sm border">
        <div>
            <div class="d-flex align-items-center gap-2 mb-1">
                <span class="badge bg-danger text-white" style="font-size: 10px; font-weight: 800; letter-spacing: 0.5px;">VOIDED ARCHIVE</span>
                <span class="text-muted small">Reference Only</span>
            </div>
            <h4 class="mb-0 font-weight-bold text-dark">
                <i class="fas fa-ban text-danger me-2"></i> Voided Purchase Invoices
            </h4>
            <small class="text-muted">All voided purchase invoices are preserved here for audit and reference. Their stock, ledger, and payment effects have already been reversed.</small>
        </div>
        <div>
            <a href="{{ route('Purchase.home') }}" class="btn btn-sm btn-primary font-weight-bold px-3 py-2" style="border-radius: 8px;">
                <i class="fas fa-arrow-left me-1"></i> Back to Active Purchases
            </a>
        </div>
    </div>

    <div class="card border-0 shadow-sm" style="border-radius: 12px; overflow: hidden;">
        <div class="card-body p-3">
            <div class="table-responsive">
                <table id="voidedPurchaseTable" class="table table-hover align-middle mb-0" style="width: 100%;">
                    <thead style="background: #0f1f38; color: #fff;">
                        <tr>
                            <th>ID</th>
                            <th>Invoice #</th>
                            <th>Purchase Date</th>
                            <th>Voided At</th>
                            @if($showBranchColumn)
                                <th>Branch</th>
                            @endif
                            <th>Vendor / Supplier</th>
                            <th>Type</th>
                            <th class="text-end">Net Amount</th>
                            <th class="text-center">Action</th>
                        </tr>
                    </thead>
                    <tbody>
                        @forelse($voidedPurchases as $vp)
                            <tr>
                                <td><span class="badge bg-light text-dark border">#{{ $vp->id }}</span></td>
                                <td>
                                    <span class="font-weight-bold text-danger">{{ $vp->formatted_invoice ?? $vp->invoice_no }}</span>
                                    <span class="badge bg-danger text-white ms-1" style="font-size: 9px;">VOIDED</span>
                                </td>
                                <td>{{ $vp->purchase_date ? \Carbon\Carbon::parse($vp->purchase_date)->format('d M, Y') : '-' }}</td>
                                <td class="text-muted">{{ $vp->deleted_at ? \Carbon\Carbon::parse($vp->deleted_at)->format('d M, Y h:i A') : '-' }}</td>
                                @if($showBranchColumn)
                                    <td>{{ $vp->branch->name ?? '-' }}</td>
                                @endif
                                <td>
                                    @if($vp->party_type === 'customer' || $vp->customer_id)
                                        {{ $vp->customer->customer_name ?? $vp->vendor_name ?? 'Customer' }}
                                    @else
                                        {{ $vp->vendor->name ?? $vp->vendor_name ?? 'Local Supplier' }}
                                    @endif
                                </td>
                                <td><span class="badge bg-light text-dark border text-uppercase">{{ $vp->purchase_type ?? 'local' }}</span></td>
                                <td class="text-end font-weight-bold">Rs. {{ number_format((float)$vp->net_amount, 2) }}</td>
                                <td class="text-center">
                                    <a href="{{ route('purchase.voided.show', $vp->id) }}" class="btn btn-sm btn-outline-primary font-weight-bold" style="border-radius: 6px;">
                                        <i class="fas fa-eye me-1"></i> View Reference
                                    </a>
                                </td>
                            </tr>
                        @empty
                            <tr>
                                <td colspan="{{ $showBranchColumn ? 9 : 8 }}" class="text-center py-4 text-muted">
                                    <i class="fas fa-check-circle text-success me-1"></i> No voided purchase invoices found.
                                </td>
                            </tr>
                        @endforelse
                    </tbody>
                </table>
            </div>
        </div>
    </div>
</div>

@if($voidedPurchases->count() > 0)
<script>
$(document).ready(function() {
    if ($.fn.DataTable) {
        $('#voidedPurchaseTable').DataTable({
            order: [[0, 'desc']],
            pageLength: 25
        });
    }
});
</script>
@endif
@else
<div class="container py-5 text-center">
    <div class="alert alert-danger shadow">Access Denied: You do not have 'purchase.view' permission.</div>
</div>
@endcan
@endsection
