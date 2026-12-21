@extends('admin_panel.layout.app')
@section('content')
<div class="main-content">
    <div class="main-content-inner">
        <div class="container-fluid py-3">
            <div class="card shadow-sm border-0">
                <div class="card-header bg-dark text-white d-flex justify-content-between align-items-center py-3">
                    <h5 class="mb-0"><i class="fas fa-plus-circle mr-2"></i> New Purchase Requisition Slip ({{ $nextReqNo }})</h5>
                    <a href="{{ route('purchase.requisitions.index') }}" class="btn btn-sm btn-light">Back to List</a>
                </div>
                <div class="card-body">
                    <form action="{{ route('purchase.requisitions.store') }}" method="POST">
                        @csrf
                        <div class="row mb-3">
                            <div class="col-md-3 form-group">
                                <label class="font-weight-bold small">Branch *</label>
                                <select name="branch_id" id="reqBranchSelect" class="form-control" required>
                                    @foreach($branches as $b)
                                        <option value="{{ $b->id }}">{{ $b->name }}</option>
                                    @endforeach
                                </select>
                            </div>
                            <div class="col-md-3 form-group">
                                <label class="font-weight-bold small">Date *</label>
                                <input type="date" name="req_date" class="form-control" value="{{ date('Y-m-d') }}" required>
                            </div>
                            <div class="col-md-6 form-group">
                                <label class="font-weight-bold small">Vendor *</label>
                                <select name="vendor_id" id="reqVendorSelect" class="form-control select2" required>
                                    <option value="">-- Select Vendor --</option>
                                    @foreach($vendors as $v)
                                        <option value="{{ $v->id }}" data-branch-id="{{ $v->branch_id }}">{{ $v->name }}</option>
                                    @endforeach
                                </select>
                            </div>
                        </div>

                        <table class="table table-bordered" id="reqItemsTable">
                            <thead class="thead-light">
                                <tr>
                                    <th style="width:75%;">Product</th>
                                    <th style="width:20%;">Qty</th>
                                    <th style="width:5%;"></th>
                                </tr>
                            </thead>
                            <tbody>
                                <tr>
                                    <td>
                                        <select name="product_id[]" class="form-control select2" required>
                                            <option value="">-- Select Product --</option>
                                            @foreach($products as $p)
                                                <option value="{{ $p->id }}">{{ $p->item_code }} — {{ $p->item_name }}</option>
                                            @endforeach
                                        </select>
                                    </td>
                                    <td><input type="number" step="0.01" min="0.01" name="qty[]" class="form-control req-qty" value="1" required></td>
                                    <td class="text-center"><button type="button" class="btn btn-sm btn-danger remove-row">&times;</button></td>
                                </tr>
                            </tbody>
                        </table>
                        <button type="button" class="btn btn-sm btn-outline-primary mb-3" id="addReqRow">+ Add Item</button>

                        <div class="form-group">
                            <label class="font-weight-bold small">Remarks</label>
                            <textarea name="remarks" class="form-control" rows="2"></textarea>
                        </div>

                        <button type="submit" class="btn btn-primary font-weight-bold"><i class="fas fa-save mr-1"></i> Save Requisition Slip</button>
                    </form>
                </div>
            </div>
        </div>
    </div>
</div>
<script>
    document.addEventListener('DOMContentLoaded', function () {
        const allVendors = @json($vendors->map(fn($v) => ['id' => $v->id, 'name' => $v->name, 'branch_id' => $v->branch_id]));
        const branchEl = document.getElementById('reqBranchSelect');
        const vendorEl = document.getElementById('reqVendorSelect');

        function filterVendorsByBranch() {
            const bid = branchEl ? String(branchEl.value) : '';
            if (window.jQuery && $.fn.select2 && $(vendorEl).hasClass('select2-hidden-accessible')) {
                $(vendorEl).select2('destroy');
            }
            vendorEl.innerHTML = '<option value="">-- Select Vendor --</option>';
            allVendors.forEach(function (v) {
                if (!bid || !v.branch_id || String(v.branch_id) === bid) {
                    const opt = document.createElement('option');
                    opt.value = v.id;
                    opt.textContent = v.name;
                    vendorEl.appendChild(opt);
                }
            });
            if (window.jQuery && $.fn.select2) {
                $(vendorEl).select2({ width: '100%' });
            }
        }

        if (window.jQuery && $.fn.select2) {
            $('.select2').select2({ width: '100%' });
        }
        if (branchEl) {
            branchEl.addEventListener('change', filterVendorsByBranch);
            filterVendorsByBranch();
        }

        document.getElementById('addReqRow').addEventListener('click', function () {
            const tbody = document.querySelector('#reqItemsTable tbody');
            const firstRow = tbody.querySelector('tr');
            if (window.jQuery && $.fn.select2) {
                $(firstRow).find('select.select2').select2('destroy');
            }
            const newRow = firstRow.cloneNode(true);
            newRow.querySelectorAll('input').forEach(i => i.value = '1');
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
    });
</script>
@endsection
