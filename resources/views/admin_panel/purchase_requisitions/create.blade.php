@extends('admin_panel.layout.app')
@section('content')
<div class="main-content">
    <div class="main-content-inner">
        <div class="container-fluid py-3">
            <div class="card shadow-sm border-0">
                <div class="card-header bg-dark text-white d-flex justify-content-between align-items-center">
                    <h5 class="mb-0"><i class="fas fa-plus-circle me-2"></i> New Purchase Requisition Slip ({{ $nextReqNo }})</h5>
                    <a href="{{ route('purchase.requisitions.index') }}" class="btn btn-sm btn-light">Back to List</a>
                </div>
                <div class="card-body">
                    <form action="{{ route('purchase.requisitions.store') }}" method="POST">
                        @csrf
                        <div class="row g-3 mb-3">
                            <div class="col-md-3">
                                <label class="form-label fw-bold">Branch</label>
                                <select name="branch_id" class="form-select">
                                    @foreach($branches as $b)
                                        <option value="{{ $b->id }}">{{ $b->name }}</option>
                                    @endforeach
                                </select>
                            </div>
                            <div class="col-md-3">
                                <label class="form-label fw-bold">Date</label>
                                <input type="date" name="req_date" class="form-control" value="{{ date('Y-m-d') }}" required>
                            </div>
                            <div class="col-md-6">
                                <label class="form-label fw-bold">Vendor</label>
                                <select name="vendor_id" class="form-select select2" required>
                                    <option value="">-- Select Vendor --</option>
                                    @foreach($vendors as $v)
                                        <option value="{{ $v->id }}">{{ $v->name }}</option>
                                    @endforeach
                                </select>
                            </div>
                        </div>

                        <table class="table table-bordered" id="reqItemsTable">
                            <thead class="table-light">
                                <tr>
                                    <th style="width:40%;">Product</th>
                                    <th style="width:15%;">Qty</th>
                                    <th style="width:20%;">Est. Rate</th>
                                    <th style="width:20%;">Total</th>
                                    <th style="width:5%;"></th>
                                </tr>
                            </thead>
                            <tbody>
                                <tr>
                                    <td>
                                        <select name="product_id[]" class="form-select select2" required>
                                            <option value="">-- Select Product --</option>
                                            @foreach($products as $p)
                                                <option value="{{ $p->id }}">{{ $p->item_code }} — {{ $p->item_name }}</option>
                                            @endforeach
                                        </select>
                                    </td>
                                    <td><input type="number" step="0.01" min="0.01" name="qty[]" class="form-control req-qty" value="1" required></td>
                                    <td><input type="number" step="0.01" min="0" name="rate[]" class="form-control req-rate" value="0"></td>
                                    <td><input type="text" class="form-control req-total" value="0.00" readonly></td>
                                    <td><button type="button" class="btn btn-sm btn-danger remove-row">&times;</button></td>
                                </tr>
                            </tbody>
                        </table>
                        <button type="button" class="btn btn-sm btn-outline-primary mb-3" id="addReqRow">+ Add Item</button>

                        <div class="mb-3">
                            <label class="form-label fw-bold">Remarks</label>
                            <textarea name="remarks" class="form-control" rows="2"></textarea>
                        </div>

                        <button type="submit" class="btn btn-primary fw-bold"><i class="fas fa-save me-1"></i> Save Requisition Slip</button>
                    </form>
                </div>
            </div>
        </div>
    </div>
</div>
<script>
    document.addEventListener('DOMContentLoaded', function () {
        if (window.jQuery && $.fn.select2) { $('.select2').select2({ width: '100%' }); }
        document.getElementById('addReqRow').addEventListener('click', function () {
            const tbody = document.querySelector('#reqItemsTable tbody');
            const firstRow = tbody.querySelector('tr');
            if (window.jQuery && $.fn.select2) {
                $(firstRow).find('select.select2').select2('destroy');
            }
            const newRow = firstRow.cloneNode(true);
            newRow.querySelectorAll('input').forEach(i => i.value = i.classList.contains('req-qty') ? '1' : '0');
            newRow.querySelectorAll('select').forEach(s => s.selectedIndex = 0);
            tbody.appendChild(newRow);
            if (window.jQuery && $.fn.select2) {
                $(firstRow).find('select.select2').select2({ width: '100%' });
                $(newRow).find('select.select2').select2({ width: '100%' });
            }
        });
        document.addEventListener('click', function (e) {
            if (e.target.classList.contains('remove-row')) {
                const rows = document.querySelectorAll('#reqItemsTable tbody tr');
                if (rows.length > 1) e.target.closest('tr').remove();
            }
        });
        document.addEventListener('input', function (e) {
            if (e.target.classList.contains('req-qty') || e.target.classList.contains('req-rate')) {
                const tr = e.target.closest('tr');
                const q = parseFloat(tr.querySelector('.req-qty').value || 0);
                const r = parseFloat(tr.querySelector('.req-rate').value || 0);
                tr.querySelector('.req-total').value = (q * r).toFixed(2);
            }
        });
    });
</script>
@endsection
