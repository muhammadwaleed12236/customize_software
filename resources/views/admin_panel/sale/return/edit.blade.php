@extends('admin_panel.layout.app')

@section('content')
<div class="container-fluid py-4">
    <div class="card shadow-sm border-0 mx-auto" style="max-width: 1100px;">
        <div class="card-header bg-light d-flex justify-content-between align-items-center py-3">
            <div>
                <h5 class="mb-0 fw-bold text-dark">
                    <i class="fa fa-undo-alt text-primary me-2"></i> Edit Sale Return
                    <span class="badge bg-secondary ms-2">#{{ $saleReturn->reference ?? $saleReturn->id }}</span>
                </h5>
                <small class="text-muted">
                    Original Invoice: <strong>{{ $saleReturn->sale?->invoice_no ?? 'N/A' }}</strong>
                </small>
            </div>
            <div>
                <a href="{{ route('sale.returns.index') }}" class="btn btn-secondary btn-sm shadow-sm">
                    <i class="fa fa-arrow-left me-1"></i> Back to Sale Returns
                </a>
            </div>
        </div>

        <div class="card-body p-4">

            {{-- Flash Messages --}}
            @if(session('success'))
                <div class="alert alert-success alert-dismissible fade show border-0 shadow-sm" role="alert">
                    <i class="fa fa-check-circle me-2"></i> {{ session('success') }}
                    <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                </div>
            @endif

            @if(session('error'))
                <div class="alert alert-danger alert-dismissible fade show border-0 shadow-sm" role="alert">
                    <i class="fa fa-exclamation-circle me-2"></i> {{ session('error') }}
                    <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                </div>
            @endif

            @if (isset($errors) && $errors->any())
                <div class="alert alert-danger alert-dismissible fade show border-0 shadow-sm" role="alert">
                    <ul class="mb-0">
                        @foreach ($errors->all() as $error)
                            <li>{{ $error }}</li>
                        @endforeach
                    </ul>
                    <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                </div>
            @endif

            {{-- Information Note --}}
            <div class="alert alert-info border-0 d-flex align-items-center mb-4">
                <i class="fa fa-info-circle fs-4 me-3 text-info"></i>
                <div>
                    <strong>Data Integrity Protection:</strong>
                    @if(!empty($isAdmin))
                        Admins can update the <strong>Return Date</strong> and <strong>Refund Type (Credit Note / Cash Refund)</strong>. Old refund entries are safely reversed before posting new ones. Products, quantities, and prices remain locked.
                    @else
                        Only the <strong>Return Date</strong> can be updated. Products, quantities, prices, and accounting totals are locked.
                    @endif
                </div>
            </div>

            <form action="{{ route('sale.returns.update', $saleReturn->id) }}" method="POST" id="editSaleReturnForm">
                @csrf
                @method('PUT')

                {{-- Header Details --}}
                <div class="row g-3 mb-4">
                    <div class="col-md-3">
                        <label class="form-label text-muted small fw-bold">Return Reference</label>
                        <input type="text" class="form-control bg-light" value="{{ $saleReturn->reference ?? ('RET-' . $saleReturn->id) }}" readonly>
                    </div>

                    <div class="col-md-3">
                        <label class="form-label text-muted small fw-bold">Original Invoice No</label>
                        <input type="text" class="form-control bg-light" value="{{ $saleReturn->sale?->invoice_no ?? 'N/A' }}" readonly>
                    </div>

                    <div class="col-md-3">
                        <label class="form-label text-muted small fw-bold">Customer</label>
                        <input type="text" class="form-control bg-light" value="{{ $saleReturn->sale?->customer?->customer_name ?? $saleReturn->customerRelation?->customer_name ?? $saleReturn->customer ?? 'Walk-in Customer' }}" readonly>
                    </div>

                    <div class="col-md-3">
                        <label class="form-label text-primary small fw-bold">
                            <i class="fa fa-calendar-alt me-1"></i> Return Date (Editable) *
                        </label>
                        <input type="date" 
                               name="return_date" 
                               id="return_date" 
                               class="form-control border-primary fw-bold" 
                               style="background-color: #fff9e6;"
                               value="{{ old('return_date', $saleReturn->created_at ? $saleReturn->created_at->format('Y-m-d') : date('Y-m-d')) }}" 
                               required>
                    </div>
                </div>

                {{-- Return Note --}}
                <div class="mb-4">
                    <label class="form-label text-muted small fw-bold">Return Note / Reason</label>
                    <input type="text" class="form-control bg-light" value="{{ $saleReturn->return_note ?? 'No note provided' }}" readonly>
                </div>

                {{-- Refund Type / Cash Refund Settlement --}}
                <div class="card border rounded-3 mb-4 {{ !empty($isAdmin) ? 'border-primary' : '' }}">
                    <div class="card-header bg-light py-2 d-flex justify-content-between align-items-center">
                        <h6 class="mb-0 fw-bold text-dark small text-uppercase">
                            <i class="fa fa-money-bill-wave text-success me-1"></i> Refund Settlement Mode
                            @if(!empty($isAdmin))
                                <span class="badge bg-primary ms-2" style="font-size: 10px;">Admin Editable</span>
                            @else
                                <span class="badge bg-secondary ms-2" style="font-size: 10px;">Read-Only</span>
                            @endif
                        </h6>
                        <span class="badge {{ ($currentRefundType ?? 'credit') === 'cash' ? 'bg-success' : 'bg-info text-dark' }}">
                            Current: {{ ($currentRefundType ?? 'credit') === 'cash' ? 'Cash Refund' : 'Credit Note (Customer Ledger)' }}
                        </span>
                    </div>
                    <div class="card-body">
                        @if(!empty($isAdmin))
                            <div class="row g-3 align-items-center mb-2">
                                <div class="col-md-5">
                                    <label class="form-label text-primary small fw-bold">Refund Type *</label>
                                    <select name="refund_type" id="refund_type_select" class="form-select border-primary fw-bold" style="background-color: #fff9e6;">
                                        <option value="credit" {{ old('refund_type', $currentRefundType ?? 'credit') === 'credit' ? 'selected' : '' }}>
                                            Credit Note (Adjust Customer Balance Only)
                                        </option>
                                        <option value="cash" {{ old('refund_type', $currentRefundType ?? 'credit') === 'cash' ? 'selected' : '' }}>
                                            Cash / Bank Refund (Pay Customer Cash)
                                        </option>
                                    </select>
                                </div>
                                <div class="col-md-7">
                                    <div class="small text-muted mt-3">
                                        <i class="fa fa-shield-alt text-success me-1"></i>
                                        Changing this will safely delete any old refund entries for this return and recalculate Customer &amp; Account ledgers with <strong>no duplicate entries</strong>.
                                    </div>
                                </div>
                            </div>

                            <div id="cashRefundSection" class="{{ old('refund_type', $currentRefundType ?? 'credit') === 'cash' ? '' : 'd-none' }} mt-3 pt-3 border-top">
                                <div class="d-flex justify-content-between align-items-center mb-2">
                                    <label class="form-label fw-bold small text-dark mb-0">
                                        Cash / Bank Refund Account(s) <span class="text-muted">(Max Total: Rs. {{ number_format((float)$saleReturn->total_net, 2) }})</span>
                                    </label>
                                    <button type="button" class="btn btn-sm btn-outline-primary" id="btnAddRefundRow">
                                        <i class="fa fa-plus me-1"></i> Add Account
                                    </button>
                                </div>
                                <div id="refundRowsContainer">
                                    @php
                                        $prefillRows = ($existingRefunds ?? collect())->count() > 0
                                            ? $existingRefunds
                                            : collect([(object)['account_id' => '', 'amount' => (float)$saleReturn->total_net]]);
                                    @endphp
                                    @foreach($prefillRows as $rIdx => $rRow)
                                        <div class="row g-2 mb-2 refund-account-row align-items-center">
                                            <div class="col-md-7">
                                                <select name="refund_account_id[]" class="form-select form-select-sm refund-acc-select">
                                                    <option value="">-- Select Cash / Bank Account --</option>
                                                    @foreach($accounts ?? [] as $acc)
                                                        <option value="{{ $acc->id }}" {{ (int)($rRow->account_id ?? 0) === (int)$acc->id ? 'selected' : '' }}>
                                                            {{ $acc->title }}
                                                        </option>
                                                    @endforeach
                                                </select>
                                            </div>
                                            <div class="col-md-4">
                                                <input type="number" step="0.01" min="0" name="refund_amount[]" class="form-control form-control-sm refund-amt-input text-end fw-bold" value="{{ number_format((float)($rRow->amount ?? 0), 2, '.', '') }}" placeholder="0.00">
                                            </div>
                                            <div class="col-md-1 text-center">
                                                <button type="button" class="btn btn-sm btn-outline-danger btn-remove-refund-row" title="Remove row">&times;</button>
                                            </div>
                                        </div>
                                    @endforeach
                                </div>
                                <div class="text-end mt-2 small">
                                    <strong>Total Cash Refund: </strong>
                                    <span id="refundTotalDisplay" class="fw-bold text-success">Rs. 0.00</span>
                                </div>
                            </div>
                        @else
                            <p class="mb-0 text-muted small">
                                Current refund mode: <strong>{{ ($currentRefundType ?? 'credit') === 'cash' ? 'Cash Refund' : 'Credit Note' }}</strong>.
                                Only an <strong>Admin / Super Admin</strong> can change the refund mode.
                            </p>
                        @endif
                    </div>
                </div>

                {{-- Returned Items Table --}}
                <div class="card border rounded-3 mb-4">
                    <div class="card-header bg-light py-2">
                        <h6 class="mb-0 fw-bold text-dark small text-uppercase">
                            <i class="fa fa-box me-1"></i> Returned Products (Locked)
                        </h6>
                    </div>
                    <div class="table-responsive">
                        <table class="table table-sm table-bordered table-striped mb-0 align-middle">
                            <thead class="table-light text-center small">
                                <tr>
                                    <th style="width: 40px;">#</th>
                                    <th class="text-start">Product</th>
                                    <th>Code</th>
                                    <th>Brand / UOM</th>
                                    <th>Unit</th>
                                    <th class="text-end">Price</th>
                                    <th class="text-end">Discount</th>
                                    <th class="text-center">Return Qty</th>
                                    <th class="text-end">Net Total</th>
                                </tr>
                            </thead>
                            <tbody class="small">
                                @forelse($items as $idx => $item)
                                    <tr>
                                        <td class="text-center text-muted">{{ $idx + 1 }}</td>
                                        <td class="fw-bold text-dark text-start">{{ $item['name'] }}</td>
                                        <td class="text-center text-muted">{{ $item['code'] ?: '-' }}</td>
                                        <td class="text-center text-muted">{{ $item['brand'] ?: '-' }}</td>
                                        <td class="text-center text-muted">{{ $item['unit'] ?: '-' }}</td>
                                        <td class="text-end">{{ number_format($item['price'], 2) }}</td>
                                        <td class="text-end text-muted">{{ number_format($item['discount'], 2) }}</td>
                                        <td class="text-center">
                                            <span class="badge bg-danger">{{ $item['qty'] }}</span>
                                        </td>
                                        <td class="text-end fw-bold text-dark">{{ number_format($item['total'], 2) }}</td>
                                    </tr>
                                @empty
                                    <tr>
                                        <td colspan="9" class="text-center text-muted py-3">No individual items recorded.</td>
                                    </tr>
                                @endforelse
                            </tbody>
                        </table>
                    </div>
                </div>

                {{-- Financial Totals Summary --}}
                <div class="row justify-content-end mb-4">
                    <div class="col-md-5">
                        <div class="card bg-light border-0 shadow-sm p-3">
                            <div class="d-flex justify-content-between mb-2">
                                <span class="text-muted">Total Items Returned:</span>
                                <span class="fw-bold">{{ $saleReturn->total_items }}</span>
                            </div>
                            <div class="d-flex justify-content-between mb-2">
                                <span class="text-muted">Subtotal:</span>
                                <span>{{ number_format((float)($saleReturn->total_bill_amount ?? $saleReturn->total_net), 2) }}</span>
                            </div>
                            @if(!empty($saleReturn->total_extradiscount) && (float)$saleReturn->total_extradiscount > 0)
                            <div class="d-flex justify-content-between mb-2">
                                <span class="text-muted">Extra Cost / Discount:</span>
                                <span class="text-danger">- {{ number_format((float)$saleReturn->total_extradiscount, 2) }}</span>
                            </div>
                            @endif
                            <hr class="my-2">
                            <div class="d-flex justify-content-between">
                                <span class="fw-bold fs-6">Net Return Total:</span>
                                <span class="fw-bold fs-6 text-success">Rs. {{ number_format((float)$saleReturn->total_net, 2) }}</span>
                            </div>
                        </div>
                    </div>
                </div>

                {{-- Form Actions --}}
                <div class="d-flex justify-content-between align-items-center pt-3 border-top">
                    <a href="{{ route('sale.returns.index') }}" class="btn btn-outline-secondary px-4">
                        <i class="fa fa-times me-1"></i> Cancel
                    </a>
                    <button type="submit" class="btn btn-primary px-4 fw-bold shadow-sm" id="btnSubmitReturn">
                        <i class="fa fa-save me-1"></i> {{ !empty($isAdmin) ? 'Update Sale Return' : 'Update Return Date' }}
                    </button>
                </div>
            </form>

        </div>
    </div>
</div>

<script>
document.addEventListener('DOMContentLoaded', function () {
    const returnDateInput = document.getElementById('return_date');
    const form = document.getElementById('editSaleReturnForm');
    const btnSubmit = document.getElementById('btnSubmitReturn');
    const saleDateStr = "{{ $saleDate ?? '' }}";
    const saleDateFormatted = "{{ $saleDateFormatted ?? '' }}";

    function checkReturnDate(e) {
        if (!saleDateStr || !returnDateInput) return true;

        const selectedDate = returnDateInput.value;
        if (selectedDate && selectedDate < saleDateStr) {
            if (e) {
                e.preventDefault();
                e.stopPropagation();
            }

            const alertMessage = 'Return date cannot be earlier than the original sale date (' + saleDateFormatted + ').';

            if (typeof Swal !== 'undefined') {
                Swal.fire({
                    icon: 'warning',
                    title: 'Invalid Return Date',
                    text: alertMessage,
                    confirmButtonColor: '#3085d6',
                    confirmButtonText: 'OK'
                });
            } else {
                alert(alertMessage);
            }

            returnDateInput.classList.add('is-invalid');
            returnDateInput.focus();
            return false;
        }

        returnDateInput.classList.remove('is-invalid');
        return true;
    }

    if (btnSubmit) {
        btnSubmit.addEventListener('click', function (e) {
            if (!checkReturnDate(e)) {
                return false;
            }
        });
    }

    if (form) {
        form.addEventListener('submit', function (e) {
            if (!checkReturnDate(e)) {
                return false;
            }
        });
    }

    if (returnDateInput) {
        returnDateInput.addEventListener('input', function () {
            this.classList.remove('is-invalid');
        });
    }

    // Admin Refund Type toggle & validation
    const refundTypeSelect = document.getElementById('refund_type_select');
    const cashRefundSection = document.getElementById('cashRefundSection');
    const refundRowsContainer = document.getElementById('refundRowsContainer');
    const btnAddRefundRow = document.getElementById('btnAddRefundRow');
    const refundTotalDisplay = document.getElementById('refundTotalDisplay');
    const maxReturnTotal = {{ (float)$saleReturn->total_net }};

    function updateRefundTotal() {
        if (!refundRowsContainer || !refundTotalDisplay) return 0;
        let sum = 0;
        refundRowsContainer.querySelectorAll('.refund-amt-input').forEach(function (inp) {
            sum += parseFloat(inp.value || 0);
        });
        refundTotalDisplay.textContent = 'Rs. ' + sum.toFixed(2);
        if (sum > maxReturnTotal + 0.01) {
            refundTotalDisplay.classList.remove('text-success');
            refundTotalDisplay.classList.add('text-danger');
        } else {
            refundTotalDisplay.classList.remove('text-danger');
            refundTotalDisplay.classList.add('text-success');
        }
        return sum;
    }

    if (refundTypeSelect && cashRefundSection) {
        refundTypeSelect.addEventListener('change', function () {
            if (this.value === 'cash') {
                cashRefundSection.classList.remove('d-none');
                updateRefundTotal();
            } else {
                cashRefundSection.classList.add('d-none');
            }
        });
    }

    if (btnAddRefundRow && refundRowsContainer) {
        btnAddRefundRow.addEventListener('click', function () {
            const firstRow = refundRowsContainer.querySelector('.refund-account-row');
            if (!firstRow) return;
            const clone = firstRow.cloneNode(true);
            clone.querySelector('.refund-acc-select').value = '';
            clone.querySelector('.refund-amt-input').value = '0.00';
            refundRowsContainer.appendChild(clone);
            updateRefundTotal();
        });
    }

    if (refundRowsContainer) {
        refundRowsContainer.addEventListener('input', function (e) {
            if (e.target.classList.contains('refund-amt-input')) {
                updateRefundTotal();
            }
        });
        refundRowsContainer.addEventListener('click', function (e) {
            if (e.target.classList.contains('btn-remove-refund-row')) {
                const rows = refundRowsContainer.querySelectorAll('.refund-account-row');
                if (rows.length > 1) {
                    e.target.closest('.refund-account-row').remove();
                    updateRefundTotal();
                }
            }
        });
        updateRefundTotal();
    }

    if (form && refundTypeSelect) {
        form.addEventListener('submit', function (e) {
            if (refundTypeSelect.value === 'cash') {
                let validLines = 0;
                let total = 0;
                refundRowsContainer.querySelectorAll('.refund-account-row').forEach(function (row) {
                    const acc = row.querySelector('.refund-acc-select').value;
                    const amt = parseFloat(row.querySelector('.refund-amt-input').value || 0);
                    if (acc && amt > 0) {
                        validLines++;
                        total += amt;
                    }
                });
                if (validLines === 0 || total <= 0) {
                    e.preventDefault();
                    alert('Please select at least one Cash/Bank account and enter a refund amount greater than 0.');
                    return false;
                }
                if (total > maxReturnTotal + 0.01) {
                    e.preventDefault();
                    alert('Total cash refund cannot exceed the Net Return Total (Rs. ' + maxReturnTotal.toFixed(2) + ').');
                    return false;
                }
            }
        });
    }
});
</script>
@endsection
