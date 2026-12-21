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
                            <div class="col-md-2 form-group">
                                <label class="font-weight-bold small">Branch *</label>
                                <select name="branch_id" id="reqBranchSelect" class="form-control" required>
                                    @foreach($branches as $b)
                                        <option value="{{ $b->id }}">{{ $b->name }}</option>
                                    @endforeach
                                </select>
                            </div>
                            <div class="col-md-2 form-group">
                                <label class="font-weight-bold small">Date *</label>
                                <input type="date" name="req_date" class="form-control" value="{{ date('Y-m-d') }}" required>
                            </div>
                            <div class="col-md-2 form-group">
                                <label class="font-weight-bold small">Request From *</label>
                                <select name="req_source_type" id="reqSourceType" class="form-control">
                                    <option value="vendor" selected>Vendor</option>
                                    <option value="branch">Branch</option>
                                </select>
                            </div>
                            <div class="col-md-6 form-group" id="reqVendorWrapper">
                                <label class="font-weight-bold small">Vendor *</label>
                                <select name="vendor_id" id="reqVendorSelect" class="form-control select2">
                                    <option value="">-- Select Vendor --</option>
                                    @foreach($vendors as $v)
                                        <option value="{{ $v->id }}" data-branch-id="{{ $v->branch_id }}">{{ $v->name }}</option>
                                    @endforeach
                                </select>
                            </div>
                            <div class="col-md-3 form-group d-none" id="reqBranchWrapper">
                                <label class="font-weight-bold small">Target Branch *</label>
                                <select name="target_branch_id" id="reqTargetBranch" class="form-control">
                                    <option value="">-- Select Branch --</option>
                                    @foreach($allBranches ?? [] as $tb)
                                        <option value="{{ $tb->id }}">{{ $tb->name }}</option>
                                    @endforeach
                                </select>
                            </div>
                            <div class="col-md-3 form-group d-none" id="reqWarehouseWrapper">
                                <label class="font-weight-bold small">Warehouse / Shop</label>
                                <select name="target_warehouse_id" id="reqTargetWarehouse" class="form-control">
                                    <option value="shop">Shop / Branch Stock</option>
                                    @foreach($warehouses ?? [] as $wh)
                                        <option value="{{ $wh->id }}">{{ $wh->warehouse_name }}</option>
                                    @endforeach
                                </select>
                            </div>
                        </div>

                        <table class="table table-bordered" id="reqItemsTable">
                            <thead class="thead-light">
                                <tr>
                                    <th style="width:65%;">Product</th>
                                    <th style="width:15%;" class="text-center">Available Stock</th>
                                    <th style="width:15%;">Qty</th>
                                    <th style="width:5%;"></th>
                                </tr>
                            </thead>
                            <tbody>
                                <tr>
                                    <td>
                                        <select name="product_id[]" class="form-control select2 req-product-select" required>
                                            <option value="">-- Select Product --</option>
                                            @foreach($products as $p)
                                                <option value="{{ $p->id }}">{{ $p->item_code }} — {{ $p->item_name }}</option>
                                            @endforeach
                                        </select>
                                    </td>
                                    <td class="text-center align-middle">
                                        <span class="badge badge-secondary req-avail-badge" style="font-size:12px;">—</span>
                                    </td>
                                    <td><input type="number" step="0.01" min="0.01" name="qty[]" class="form-control req-qty" value="1" required></td>
                                    <td class="text-center"><button type="button" class="btn btn-sm btn-danger remove-row">&times;</button></td>
                                </tr>
                            </tbody>
                        </table>
                        <button type="button" class="btn btn-sm btn-outline-primary mb-3" id="addReqRow">+ Add Item</button>

                        <div class="row">
                            <div class="col-md-4 form-group">
                                <label class="font-weight-bold small">Gaadi / Vehicle No. (Optional)</label>
                                <input type="text" name="vehicle_no" class="form-control" placeholder="e.g. KHI-1234">
                            </div>
                            <div class="col-md-8 form-group">
                                <label class="font-weight-bold small">Remarks</label>
                                <input type="text" name="remarks" class="form-control" placeholder="Optional note...">
                            </div>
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
        const allWarehouses = @json($warehouses->map(fn($w) => ['id' => $w->id, 'name' => $w->warehouse_name]));
        const branchWarehousesMap = @json($branchWarehousesMap ?? []);
        const stockMap   = @json($stockMap ?? []);
        const branchEl   = document.getElementById('reqBranchSelect');
        const vendorEl   = document.getElementById('reqVendorSelect');
        const srcTypeEl  = document.getElementById('reqSourceType');
        const vWrap      = document.getElementById('reqVendorWrapper');
        const bWrap      = document.getElementById('reqBranchWrapper');
        const wWrap      = document.getElementById('reqWarehouseWrapper');
        const tBranchEl  = document.getElementById('reqTargetBranch');
        const tWhEl      = document.getElementById('reqTargetWarehouse');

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

        function refreshAllStockBadges() {
            const isBranch = srcTypeEl && srcTypeEl.value === 'branch';
            const bId = isBranch ? (tBranchEl ? tBranchEl.value : '') : (branchEl ? branchEl.value : '');
            const wId = isBranch ? (tWhEl ? tWhEl.value : 'shop') : 'shop';
            document.querySelectorAll('#reqItemsTable tbody tr').forEach(function (tr) {
                const pid = tr.querySelector('.req-product-select')?.value;
                const badge = tr.querySelector('.req-avail-badge');
                if (!badge) return;
                if (!pid || !bId) {
                    badge.textContent = '—';
                    badge.className = 'badge badge-secondary req-avail-badge';
                    return;
                }
                const key = bId + '_' + (wId || 'shop') + '_' + pid;
                const qty = parseFloat(stockMap[key] ?? 0);
                badge.textContent = qty.toFixed(2);
                badge.className = 'badge ' + (qty > 0 ? 'badge-success' : 'badge-danger') + ' req-avail-badge';
            });
        }

        if (window.jQuery && $.fn.select2) {
            $('.select2').select2({ width: '100%' });
        }
        if (branchEl) {
            branchEl.addEventListener('change', function () { filterVendorsByBranch(); refreshAllStockBadges(); });
            filterVendorsByBranch();
        }
        if (srcTypeEl) {
            srcTypeEl.addEventListener('change', function () {
                const isBranch = this.value === 'branch';
                vWrap.classList.toggle('d-none', isBranch);
                bWrap.classList.toggle('d-none', !isBranch);
                wWrap.classList.toggle('d-none', !isBranch);
                refreshAllStockBadges();
            });
        }
        if (tBranchEl) tBranchEl.addEventListener('change', function () {
            const bid = String(this.value || '');
            const allowedIds = (branchWarehousesMap[bid] || []).map(String);
            tWhEl.innerHTML = '<option value="shop">Shop / Branch Stock</option>';
            allWarehouses.forEach(function (w) {
                if (!bid || allowedIds.includes(String(w.id))) {
                    const opt = document.createElement('option');
                    opt.value = w.id;
                    opt.textContent = w.name;
                    tWhEl.appendChild(opt);
                }
            });
            refreshAllStockBadges();
        });
        if (tWhEl) tWhEl.addEventListener('change', refreshAllStockBadges);
        if (window.jQuery) {
            $(document).on('change', '.req-product-select', refreshAllStockBadges);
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
            const b = newRow.querySelector('.req-avail-badge');
            if (b) { b.textContent = '—'; b.className = 'badge badge-secondary req-avail-badge'; }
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
