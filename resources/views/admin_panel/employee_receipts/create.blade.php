@extends('admin_panel.layout.app')
@section('content')
<div class="main-content">
    <div class="main-content-inner">
        <div class="container-fluid py-3">
            <div class="card shadow-sm border-0 mx-auto" style="max-width: 900px;">
                <div class="card-header bg-dark text-white d-flex justify-content-between align-items-center py-3">
                    <h5 class="mb-0"><i class="fas fa-plus-circle mr-2"></i> New Salesman Recovery Voucher ({{ $nextVoucherNo }})</h5>
                    <a href="{{ route('employee.receipts.index') }}" class="btn btn-sm btn-light">Back to List</a>
                </div>
                <div class="card-body">
                    @if(session('error'))
                        <div class="alert alert-danger">{{ session('error') }}</div>
                    @endif
                    @if(isset($errors) && $errors->any())
                        <div class="alert alert-danger">
                            <ul class="mb-0">
                                @foreach($errors->all() as $error)
                                    <li>{{ $error }}</li>
                                @endforeach
                            </ul>
                        </div>
                    @endif

                    <div class="alert alert-info border-0 small mb-3">
                        <i class="fas fa-lock mr-1"></i>
                        <strong>Note:</strong> Once submitted, this recovery voucher is <strong>locked</strong> and cannot be edited or deleted by the employee. It records in the <strong>Employee Recovery Ledger</strong> only — Customer &amp; Shop Cash update when Accounts clicks <strong>Receive &amp; Post</strong>.
                    </div>

                    <form action="{{ route('employee.receipts.store') }}" method="POST">
                        @csrf
                        <div class="row">
                            @if($isSuper)
                                <div class="col-md-4 form-group">
                                    <label class="font-weight-bold small">Branch</label>
                                    <select name="branch_id" class="form-control">
                                        @foreach($branches as $b)
                                            <option value="{{ $b->id }}">{{ $b->name }}</option>
                                        @endforeach
                                    </select>
                                </div>
                            @endif

                            <div class="col-md-4 form-group">
                                <label class="font-weight-bold small">Salesman (Recovery By) *</label>
                                @if($canViewAll)
                                    <select name="employee_id" id="ervSalesmanSelect" class="form-control select2" required>
                                        @foreach($employees as $emp)
                                            <option value="{{ $emp->id }}" {{ old('employee_id') == $emp->id ? 'selected' : '' }}>
                                                {{ $emp->name }}
                                            </option>
                                        @endforeach
                                    </select>
                                @else
                                    <input type="text" class="form-control bg-light font-weight-bold" value="{{ $matchedSalesman?->name ?? Auth::user()->name }}" readonly>
                                    <input type="hidden" name="employee_id" id="ervSalesmanHidden" value="{{ $matchedSalesman?->id ?? Auth::id() }}">
                                @endif
                            </div>

                            <div class="col-md-4 form-group">
                                <label class="font-weight-bold small">Collection Date *</label>
                                <input type="date" name="collection_date" class="form-control" value="{{ old('collection_date', date('Y-m-d')) }}" required>
                            </div>

                            <div class="col-md-6 form-group">
                                <label class="font-weight-bold small">Customer *</label>
                                <select name="customer_id" id="ervCustomerSelect" class="form-control select2" required>
                                    <option value="">-- Select Customer --</option>
                                    @foreach($customers as $c)
                                        <option value="{{ $c->id }}" data-sales-officer-id="{{ $c->sales_officer_id }}" {{ old('customer_id') == $c->id ? 'selected' : '' }}>
                                            {{ $c->customer_id }} — {{ $c->customer_name }} {{ $c->mobile ? '(' . $c->mobile . ')' : '' }}
                                        </option>
                                    @endforeach
                                </select>
                            </div>

                            <div class="col-md-3 form-group">
                                <label class="font-weight-bold small">Payment Mode *</label>
                                <select name="payment_mode" id="ervPaymentMode" class="form-control" required>
                                    <option value="cash" {{ old('payment_mode') === 'cash' ? 'selected' : '' }}>Cash</option>
                                    <option value="cheque" {{ old('payment_mode') === 'cheque' ? 'selected' : '' }}>Cheque</option>
                                    <option value="pdc" {{ old('payment_mode') === 'pdc' ? 'selected' : '' }}>Post-Dated Cheque (PDC)</option>
                                    <option value="online" {{ old('payment_mode') === 'online' ? 'selected' : '' }}>Online Slip / Transfer</option>
                                </select>
                            </div>

                            <div class="col-md-3 form-group">
                                <label class="font-weight-bold small">Amount (Rs.) *</label>
                                <input type="number" step="0.01" min="0.01" name="amount" class="form-control font-weight-bold text-success" value="{{ old('amount') }}" placeholder="0.00" required>
                            </div>

                            <div class="col-md-6 form-group erv-instrument-field d-none">
                                <label class="font-weight-bold small">Cheque / Online Slip No.</label>
                                <input type="text" name="instrument_no" class="form-control" value="{{ old('instrument_no') }}" placeholder="e.g. CHQ-123456 / TRX-7890">
                            </div>

                            <div class="col-md-6 form-group erv-instrument-field d-none">
                                <label class="font-weight-bold small">Cheque / PDC Date</label>
                                <input type="date" name="instrument_date" class="form-control" value="{{ old('instrument_date') }}">
                            </div>

                            <div class="col-md-12 form-group">
                                <label class="font-weight-bold small">Remarks / Notes</label>
                                <textarea name="remarks" class="form-control" rows="2" placeholder="Optional note about this recovery...">{{ old('remarks') }}</textarea>
                            </div>
                        </div>

                        <div class="text-right pt-2 border-top">
                            <button type="submit" class="btn btn-success font-weight-bold px-4" onclick="return confirm('Submit recovery voucher? After submission it cannot be edited or deleted.');">
                                <i class="fas fa-check-circle mr-1"></i> Submit Recovery Voucher
                            </button>
                        </div>
                    </form>
                </div>
            </div>
        </div>
    </div>
</div>
<script>
    document.addEventListener('DOMContentLoaded', function () {
        const allCustomers = @json($customers->map(fn($c) => ['id' => $c->id, 'label' => $c->customer_id . ' — ' . $c->customer_name . ($c->mobile ? ' (' . $c->mobile . ')' : ''), 'so_id' => $c->sales_officer_id]));
        const custEl = document.getElementById('ervCustomerSelect');
        const smSelect = document.getElementById('ervSalesmanSelect');
        const smHidden = document.getElementById('ervSalesmanHidden');

        function filterCustomersBySalesman() {
            const soId = smSelect ? String(smSelect.value) : (smHidden ? String(smHidden.value) : '');
            const assigned = allCustomers.filter(c => soId && String(c.so_id) === soId);
            const list = assigned.length > 0 ? assigned : allCustomers;
            if (window.jQuery && $.fn.select2 && $(custEl).hasClass('select2-hidden-accessible')) {
                $(custEl).select2('destroy');
            }
            custEl.innerHTML = '<option value="">-- Select Customer --</option>';
            list.forEach(function (c) {
                const opt = document.createElement('option');
                opt.value = c.id;
                opt.textContent = c.label;
                custEl.appendChild(opt);
            });
            if (window.jQuery && $.fn.select2) {
                $(custEl).select2({ width: '100%' });
            }
        }

        if (window.jQuery && $.fn.select2) {
            $('.select2').select2({ width: '100%' });
        }
        if (smSelect && window.jQuery) {
            $(smSelect).on('change', filterCustomersBySalesman);
        }
        filterCustomersBySalesman();
        const modeEl = document.getElementById('ervPaymentMode');
        function toggleInstrumentFields() {
            const show = modeEl && modeEl.value !== 'cash';
            document.querySelectorAll('.erv-instrument-field').forEach(function (el) {
                el.classList.toggle('d-none', !show);
            });
        }
        if (modeEl) {
            modeEl.addEventListener('change', toggleInstrumentFields);
            toggleInstrumentFields();
        }
    });
</script>
@endsection
