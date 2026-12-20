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

                <div class="card border border-primary rounded-3 mb-4">
                    <div class="card-header bg-light py-2 d-flex justify-content-between align-items-center">
                        <h6 class="mb-0 fw-bold text-dark small text-uppercase">
                            <i class="fa fa-money-bill-wave text-success me-1"></i> Refund Settlement Mode (Account Ledger Sync)
                        </h6>
                        <span class="badge {{ ($currentRefundType ?? 'credit') === 'cash' ? 'bg-success' : 'bg-info text-dark' }}">
                            Current: {{ ($currentRefundType ?? 'credit') === 'cash' ? 'Cash Refund' : 'Credit Note (Vendor Ledger)' }}
                        </span>
                    </div>
                    <div class="card-body">
                        <div class="row g-3 align-items-center">
                            <div class="col-md-5">
                                <label class="form-label text-primary small fw-bold">Refund Type *</label>
                                <select name="refund_type" id="pr_refund_type" class="form-select border-primary fw-bold" style="background-color: #fff9e6;">
                                    <option value="credit" {{ old('refund_type', $currentRefundType ?? 'credit') === 'credit' ? 'selected' : '' }}>
                                        Credit Note (Adjust Vendor Payable Only)
                                    </option>
                                    <option value="cash" {{ old('refund_type', $currentRefundType ?? 'credit') === 'cash' ? 'selected' : '' }}>
                                        Cash / Bank Refund (Received from Vendor)
                                    </option>
                                </select>
                            </div>
                            <div class="col-md-7 small text-muted mt-3">
                                <i class="fa fa-shield-alt text-success me-1"></i>
                                Switching refund type cleanly deletes old Account Ledger &amp; Vendor offset entries before posting new ones — <strong>no duplicate entries</strong> and <strong>no auto-sync re-insertion</strong>.
                            </div>
                        </div>

                        <div id="prCashRefundSection" class="{{ old('refund_type', $currentRefundType ?? 'credit') === 'cash' ? '' : 'd-none' }} mt-3 pt-3 border-top">
                            <div class="d-flex justify-content-between align-items-center mb-2">
                                <label class="form-label fw-bold small mb-0">Cash / Bank Account(s)</label>
                                <button type="button" class="btn btn-sm btn-outline-primary" id="btnAddPrRefundRow">
                                    <i class="fa fa-plus me-1"></i> Add Account
                                </button>
                            </div>
                            <div id="prRefundRowsContainer">
                                @php
                                    $prPrefillRows = ($existingRefunds ?? collect())->count() > 0
                                        ? $existingRefunds
                                        : collect([(object)['account_id' => '', 'amount' => (float)$return->net_amount]]);
                                @endphp
                                @foreach($prPrefillRows as $rRow)
                                    <div class="row g-2 mb-2 pr-refund-row align-items-center">
                                        <div class="col-md-7">
                                            <select name="refund_account_id[]" class="form-select form-select-sm pr-refund-acc">
                                                <option value="">-- Select Cash / Bank Account --</option>
                                                @foreach($accounts ?? [] as $acc)
                                                    <option value="{{ $acc->id }}" {{ (int)($rRow->account_id ?? 0) === (int)$acc->id ? 'selected' : '' }}>
                                                        {{ $acc->title }}
                                                    </option>
                                                @endforeach
                                            </select>
                                        </div>
                                        <div class="col-md-4">
                                            <input type="number" step="0.01" min="0" name="refund_amount[]" class="form-control form-control-sm text-end fw-bold pr-refund-amt" value="{{ number_format((float)($rRow->amount ?? 0), 2, '.', '') }}" placeholder="0.00">
                                        </div>
                                        <div class="col-md-1 text-center">
                                            <button type="button" class="btn btn-sm btn-outline-danger btn-remove-pr-refund">&times;</button>
                                        </div>
                                    </div>
                                @endforeach
                            </div>
                            <div class="text-end mt-2 small">
                                <strong>Total Cash Refund: </strong>
                                <span id="prRefundTotalDisplay" class="fw-bold text-success">Rs. 0.00</span>
                            </div>
                        </div>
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

    const prRefundType = document.getElementById('pr_refund_type');
    const prCashSection = document.getElementById('prCashRefundSection');
    const prRefundContainer = document.getElementById('prRefundRowsContainer');
    const btnAddPrRefund = document.getElementById('btnAddPrRefundRow');
    const prRefundTotalEl = document.getElementById('prRefundTotalDisplay');

    function updatePrRefundTotal() {
        if (!prRefundContainer || !prRefundTotalEl) return;
        let sum = 0;
        prRefundContainer.querySelectorAll('.pr-refund-amt').forEach(inp => sum += parseFloat(inp.value || 0));
        prRefundTotalEl.textContent = fmt(sum);
    }

    if (prRefundType && prCashSection) {
        prRefundType.addEventListener('change', function () {
            prCashSection.classList.toggle('d-none', this.value !== 'cash');
            updatePrRefundTotal();
        });
    }
    if (btnAddPrRefund && prRefundContainer) {
        btnAddPrRefund.addEventListener('click', function () {
            const first = prRefundContainer.querySelector('.pr-refund-row');
            if (!first) return;
            const clone = first.cloneNode(true);
            clone.querySelector('.pr-refund-acc').value = '';
            clone.querySelector('.pr-refund-amt').value = '0.00';
            prRefundContainer.appendChild(clone);
            updatePrRefundTotal();
        });
    }
    if (prRefundContainer) {
        prRefundContainer.addEventListener('input', e => { if (e.target.classList.contains('pr-refund-amt')) updatePrRefundTotal(); });
        prRefundContainer.addEventListener('click', e => {
            if (e.target.classList.contains('btn-remove-pr-refund')) {
                if (prRefundContainer.querySelectorAll('.pr-refund-row').length > 1) {
                    e.target.closest('.pr-refund-row').remove();
                    updatePrRefundTotal();
                }
            }
        });
        updatePrRefundTotal();
    }
});
</script>
@endsection
