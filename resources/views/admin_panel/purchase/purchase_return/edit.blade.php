@extends('admin_panel.layout.app')

@section('content')
<div class="container-fluid py-4">
    <div class="card shadow-sm border-0 mx-auto" style="max-width: 1100px;">
        <div class="card-header bg-light d-flex justify-content-between align-items-center py-3">
            <div>
                <h5 class="mb-0 fw-bold text-dark">
                    <i class="fa fa-edit text-warning me-2"></i> Edit Purchase Return Rate
                    <span class="badge bg-primary ms-2">#{{ $return->return_invoice }}</span>
                </h5>
                <small class="text-muted">
                    Vendor: <strong>{{ $return->vendor->name ?? 'N/A' }}</strong>
                    @if($return->purchase)
                        &nbsp;|&nbsp; Original Invoice: <strong>{{ $return->purchase->invoice_no }}</strong>
                    @endif
                </small>
            </div>
            <div>
                <a href="{{ route('purchase.return.index') }}" class="btn btn-secondary btn-sm shadow-sm">
                    <i class="fa fa-arrow-left me-1"></i> Back to Purchase Returns
                </a>
            </div>
        </div>

        <div class="card-body p-4">
            @if(session('error'))
                <div class="alert alert-danger border-0 shadow-sm">{{ session('error') }}</div>
            @endif
            @if(isset($errors) && $errors->any())
                <div class="alert alert-danger border-0 shadow-sm">
                    <ul class="mb-0">
                        @foreach($errors->all() as $error)
                            <li>{{ $error }}</li>
                        @endforeach
                    </ul>
                </div>
            @endif

            <div class="alert alert-info border-0 d-flex align-items-center mb-4">
                <i class="fa fa-shield-alt fs-4 me-3 text-info"></i>
                <div>
                    <strong>Admin-Only Safe Rate Update:</strong>
                    Product quantities &amp; stock movements remain locked. Updating rates will update the existing Vendor Ledger credit note <strong>in-place (zero duplicate entries)</strong> and recalculate running balances.
                </div>
            </div>

            <form action="{{ route('purchase.return.update', $return->id) }}" method="POST" id="editPurchaseReturnForm">
                @csrf
                @method('PUT')

                <div class="row g-3 mb-4">
                    <div class="col-md-3">
                        <label class="form-label text-muted small fw-bold">Return Invoice #</label>
                        <input type="text" class="form-control bg-light" value="{{ $return->return_invoice }}" readonly>
                    </div>
                    <div class="col-md-3">
                        <label class="form-label text-muted small fw-bold">Vendor</label>
                        <input type="text" class="form-control bg-light" value="{{ $return->vendor->name ?? 'N/A' }}" readonly>
                    </div>
                    <div class="col-md-3">
                        <label class="form-label text-muted small fw-bold">Warehouse / Location</label>
                        <input type="text" class="form-control bg-light" value="{{ $return->warehouse->warehouse_name ?? 'Shop' }}" readonly>
                    </div>
                    <div class="col-md-3">
                        <label class="form-label text-muted small fw-bold">Return Date</label>
                        <input type="text" class="form-control bg-light" value="{{ $return->return_date ? \Carbon\Carbon::parse($return->return_date)->format('d-m-Y') : 'N/A' }}" readonly>
                    </div>
                </div>

                <div class="card border rounded-3 mb-4">
                    <div class="card-header bg-light py-2">
                        <h6 class="mb-0 fw-bold text-dark small text-uppercase">
                            <i class="fa fa-box me-1"></i> Returned Items (Edit Rate &amp; Discount)
                        </h6>
                    </div>
                    <div class="table-responsive">
                        <table class="table table-sm table-bordered mb-0 align-middle">
                            <thead class="table-light text-center small">
                                <tr>
                                    <th style="width: 45px;">#</th>
                                    <th class="text-start">Product</th>
                                    <th style="width: 100px;">Unit</th>
                                    <th style="width: 100px;">Return Qty</th>
                                    <th style="width: 150px;">Rate (Rs.) *</th>
                                    <th style="width: 140px;">Item Disc (Rs.)</th>
                                    <th class="text-end" style="width: 150px;">Line Total (Rs.)</th>
                                </tr>
                            </thead>
                            <tbody>
                                @forelse($return->items as $idx => $item)
                                    <tr class="pr-item-row">
                                        <td class="text-center text-muted">{{ $idx + 1 }}</td>
                                        <td class="fw-bold text-dark">
                                            {{ $item->product->item_name ?? ('Product #' . $item->product_id) }}
                                            @if($item->product?->item_code)
                                                <div class="small text-muted fw-normal">{{ $item->product->item_code }}</div>
                                            @endif
                                        </td>
                                        <td class="text-center text-muted">{{ $item->unit ?: '-' }}</td>
                                        <td class="text-center">
                                            <span class="badge bg-secondary pr-qty" data-qty="{{ (float)$item->qty }}">{{ (float)$item->qty }}</span>
                                        </td>
                                        <td>
                                            <input type="number" step="0.01" min="0"
                                                   name="items[{{ $item->id }}][price]"
                                                   class="form-control form-control-sm text-end fw-bold border-primary pr-rate"
                                                   style="background-color: #fff9e6;"
                                                   value="{{ old('items.' . $item->id . '.price', number_format((float)$item->price, 2, '.', '')) }}"
                                                   required>
                                        </td>
                                        <td>
                                            <input type="number" step="0.01" min="0"
                                                   name="items[{{ $item->id }}][disc]"
                                                   class="form-control form-control-sm text-end pr-disc"
                                                   value="{{ old('items.' . $item->id . '.disc', number_format((float)$item->item_discount, 2, '.', '')) }}">
                                        </td>
                                        <td class="text-end fw-bold text-dark pr-line-total">
                                            {{ number_format((float)$item->line_total, 2) }}
                                        </td>
                                    </tr>
                                @empty
                                    <tr>
                                        <td colspan="7" class="text-center text-muted py-3">No items found for this purchase return.</td>
                                    </tr>
                                @endforelse
                            </tbody>
                        </table>
                    </div>
                </div>

                <div class="row g-3 align-items-start mb-4">
                    <div class="col-md-7">
                        <label class="form-label text-muted small fw-bold">Remarks</label>
                        <textarea name="remarks" class="form-control" rows="3">{{ old('remarks', $return->remarks) }}</textarea>
                    </div>
                    <div class="col-md-5">
                        <div class="card bg-light border-0 shadow-sm p-3">
                            <div class="d-flex justify-content-between mb-2">
                                <span class="text-muted">Bill Amount (Subtotal):</span>
                                <span class="fw-bold" id="prSubtotalDisplay">Rs. {{ number_format((float)$return->bill_amount, 2) }}</span>
                            </div>
                            <div class="d-flex justify-content-between mb-2">
                                <span class="text-muted">Total Item Discount:</span>
                                <span class="text-danger" id="prItemDiscDisplay">- Rs. {{ number_format((float)$return->item_discount, 2) }}</span>
                            </div>
                            <div class="d-flex justify-content-between align-items-center mb-2">
                                <span class="text-muted">Extra Discount:</span>
                                <input type="number" step="0.01" min="0" name="extra_discount" id="prExtraDisc"
                                       class="form-control form-control-sm text-end" style="width: 140px;"
                                       value="{{ old('extra_discount', number_format((float)$return->extra_discount, 2, '.', '')) }}">
                            </div>
                            <hr class="my-2">
                            <div class="d-flex justify-content-between">
                                <span class="fw-bold fs-6">Net Return Total:</span>
                                <span class="fw-bold fs-6 text-success" id="prNetTotalDisplay">Rs. {{ number_format((float)$return->net_amount, 2) }}</span>
                            </div>
                        </div>
                    </div>
                </div>

                <div class="d-flex justify-content-between align-items-center pt-3 border-top">
                    <a href="{{ route('purchase.return.index') }}" class="btn btn-outline-secondary px-4">
                        <i class="fa fa-times me-1"></i> Cancel
                    </a>
                    <button type="submit" class="btn btn-primary px-4 fw-bold shadow-sm">
                        <i class="fa fa-save me-1"></i> Update Rate &amp; Vendor Ledger
                    </button>
                </div>
            </form>
        </div>
    </div>
</div>

<script>
document.addEventListener('DOMContentLoaded', function () {
    const form = document.getElementById('editPurchaseReturnForm');
    const extraDiscInput = document.getElementById('prExtraDisc');
    const subtotalEl = document.getElementById('prSubtotalDisplay');
    const itemDiscEl = document.getElementById('prItemDiscDisplay');
    const netTotalEl = document.getElementById('prNetTotalDisplay');

    function fmt(n) {
        return 'Rs. ' + n.toLocaleString('en-US', { minimumFractionDigits: 2, maximumFractionDigits: 2 });
    }

    function recalc() {
        let subtotal = 0;
        let totalDisc = 0;
        document.querySelectorAll('.pr-item-row').forEach(function (row) {
            const qty = parseFloat(row.querySelector('.pr-qty')?.dataset.qty || 0);
            const rate = Math.max(0, parseFloat(row.querySelector('.pr-rate')?.value || 0));
            const disc = Math.max(0, parseFloat(row.querySelector('.pr-disc')?.value || 0));
            const line = Math.max(0, (qty * rate) - disc);
            subtotal += qty * rate;
            totalDisc += disc;
            const lineEl = row.querySelector('.pr-line-total');
            if (lineEl) lineEl.textContent = line.toLocaleString('en-US', { minimumFractionDigits: 2, maximumFractionDigits: 2 });
        });
        const extra = Math.max(0, parseFloat(extraDiscInput?.value || 0));
        const net = Math.max(0, (subtotal - totalDisc) - extra);
        if (subtotalEl) subtotalEl.textContent = fmt(subtotal);
        if (itemDiscEl) itemDiscEl.textContent = '- ' + fmt(totalDisc);
        if (netTotalEl) netTotalEl.textContent = fmt(net);
    }

    if (form) {
        form.addEventListener('input', function (e) {
            if (e.target.classList.contains('pr-rate') || e.target.classList.contains('pr-disc') || e.target.id === 'prExtraDisc') {
                recalc();
            }
        });
        recalc();
    }
});
</script>
@endsection
