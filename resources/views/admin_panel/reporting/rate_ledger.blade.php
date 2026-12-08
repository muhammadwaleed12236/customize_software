@extends('admin_panel.layout.app')

@section('content')
<style>
    .rl-wrapper { background: #f4f6f9; min-height: 100vh; padding: 20px 0 40px; }
    .rl-header {
        background: #ffffff;
        border-radius: 12px;
        padding: 18px 24px;
        margin-bottom: 18px;
        border: 1px solid #e2e8f0;
        box-shadow: 0 2px 6px rgba(15, 23, 42, 0.04);
        display: flex;
        justify-content: space-between;
        align-items: center;
        flex-wrap: wrap;
        gap: 12px;
    }
    .rl-kpi-grid {
        display: grid;
        grid-template-columns: repeat(4, 1fr);
        gap: 14px;
        margin-bottom: 18px;
    }
    @media (max-width: 991px) {
        .rl-kpi-grid { grid-template-columns: repeat(2, 1fr); }
    }
    @media (max-width: 575px) {
        .rl-kpi-grid { grid-template-columns: 1fr; }
    }
    .rl-kpi-card {
        background: #ffffff;
        border-radius: 12px;
        padding: 16px 18px;
        border: 1px solid #e2e8f0;
        box-shadow: 0 2px 6px rgba(15, 23, 42, 0.04);
    }
    .rl-kpi-label {
        font-size: 11px;
        font-weight: 700;
        text-transform: uppercase;
        letter-spacing: 0.5px;
        color: #64748b;
        margin-bottom: 4px;
    }
    .rl-kpi-value {
        font-size: 20px;
        font-weight: 800;
        color: #0f1f38;
    }
    .rl-filter-card {
        background: #ffffff;
        border-radius: 12px;
        padding: 18px 22px;
        margin-bottom: 18px;
        border: 1px solid #e2e8f0;
        box-shadow: 0 2px 6px rgba(15, 23, 42, 0.04);
    }
    .rl-filter-card label {
        font-size: 11.5px;
        font-weight: 700;
        color: #475569;
        text-transform: uppercase;
        letter-spacing: 0.4px;
        margin-bottom: 5px;
        display: block;
    }
    .rl-table-card {
        background: #ffffff;
        border-radius: 12px;
        border: 1px solid #e2e8f0;
        box-shadow: 0 2px 8px rgba(15, 23, 42, 0.05);
        overflow: hidden;
    }
    .rl-table thead th {
        background: #0f1f38 !important;
        color: #ffffff !important;
        font-size: 12px !important;
        font-weight: 700 !important;
        text-transform: uppercase;
        letter-spacing: 0.45px;
        padding: 13px 14px !important;
        border: none !important;
        white-space: nowrap;
    }
    .rl-table tbody td {
        padding: 12px 14px !important;
        vertical-align: middle !important;
        font-size: 13.5px;
        border-bottom: 1px solid #f1f5f9 !important;
    }
    .rl-table tbody tr:hover td {
        background: #f8faff !important;
    }
    .rate-pill {
        font-weight: 800;
        font-size: 13.5px;
        color: #0f1f38;
        font-family: monospace;
    }
    .delta-up {
        font-size: 11px;
        font-weight: 700;
        color: #dc2626;
        background: rgba(220, 38, 38, 0.09);
        padding: 2px 6px;
        border-radius: 4px;
        display: inline-block;
        margin-top: 2px;
    }
    .delta-down {
        font-size: 11px;
        font-weight: 700;
        color: #0d9f6e;
        background: rgba(13, 159, 110, 0.1);
        padding: 2px 6px;
        border-radius: 4px;
        display: inline-block;
        margin-top: 2px;
    }
    .source-badge {
        font-size: 11px;
        font-weight: 700;
        padding: 3px 8px;
        border-radius: 6px;
        display: inline-block;
    }
    @media print {
        .no-print, .rt_nav_header, footer { display: none !important; }
        .rl-wrapper { padding: 0 !important; background: #fff !important; }
        .rl-table-card { border: 1px solid #000 !important; box-shadow: none !important; }
    }
</style>

<div class="rl-wrapper">
    <div class="container-fluid px-4">
        {{-- Header --}}
        <div class="rl-header">
            <div>
                <div class="d-flex align-items-center gap-2 mb-1">
                    <span class="badge bg-primary text-white" style="font-size: 10px; font-weight: 800;">ERP RATE AUDIT</span>
                    <span class="text-muted small">Wholesale &amp; Purchase Rate History</span>
                </div>
                <h4 class="mb-0 font-weight-bold text-dark">
                    <i class="fas fa-tags text-primary me-2"></i> Product Rate Ledger
                </h4>
                <small class="text-muted">Complete chronological log of product wholesale and purchase rate changes with date, product, and rate filters.</small>
            </div>
            <div class="d-flex align-items-center gap-2 no-print">
                <button type="button" id="btnExportCsv" class="btn btn-sm btn-outline-success font-weight-bold px-3 py-2" style="border-radius: 8px;">
                    <i class="fas fa-file-csv me-1"></i> Export CSV
                </button>
                <button type="button" onclick="window.print()" class="btn btn-sm btn-dark font-weight-bold px-3 py-2" style="border-radius: 8px;">
                    <i class="fas fa-print me-1"></i> Print
                </button>
            </div>
        </div>

        {{-- KPI Cards --}}
        <div class="rl-kpi-grid">
            <div class="rl-kpi-card">
                <div class="rl-kpi-label">Total Rate Entries</div>
                <div class="rl-kpi-value" id="kpiTotalEntries">0</div>
            </div>
            <div class="rl-kpi-card">
                <div class="rl-kpi-label">Products Tracked</div>
                <div class="rl-kpi-value text-primary" id="kpiProductsCount">0</div>
            </div>
            <div class="rl-kpi-card">
                <div class="rl-kpi-label">Avg Wholesale Rate</div>
                <div class="rl-kpi-value text-success" id="kpiAvgWholesale">Rs. 0.00</div>
            </div>
            <div class="rl-kpi-card">
                <div class="rl-kpi-label">Avg Purchase Rate</div>
                <div class="rl-kpi-value text-info" id="kpiAvgPurchase">Rs. 0.00</div>
            </div>
        </div>

        {{-- Filters --}}
        <div class="rl-filter-card no-print">
            <form id="rateLedgerFilterForm" class="row g-3 align-items-end">
                <div class="col-md-3">
                    <label for="filterProduct">Product</label>
                    <select id="filterProduct" name="product_id" class="form-control select2">
                        <option value="">All Products</option>
                        @foreach($products as $p)
                            <option value="{{ $p->id }}">{{ $p->item_code }} - {{ $p->item_name }} {{ $p->model ? '(' . $p->model . ')' : '' }}</option>
                        @endforeach
                    </select>
                </div>
                <div class="col-md-2">
                    <label for="filterFromDate">From Date</label>
                    <input type="date" id="filterFromDate" name="from_date" class="form-control">
                </div>
                <div class="col-md-2">
                    <label for="filterToDate">To Date</label>
                    <input type="date" id="filterToDate" name="to_date" class="form-control">
                </div>
                <div class="col-md-2">
                    <label for="filterRateType">Rate Type</label>
                    <select id="filterRateType" name="rate_type" class="form-control">
                        <option value="all">All Rates</option>
                        <option value="wholesale">Wholesale Rate</option>
                        <option value="purchase">Purchase Rate</option>
                    </select>
                </div>
                <div class="col-md-1">
                    <label for="filterMinRate">Min Rate</label>
                    <input type="number" step="0.01" id="filterMinRate" name="min_rate" class="form-control" placeholder="0">
                </div>
                <div class="col-md-1">
                    <label for="filterMaxRate">Max Rate</label>
                    <input type="number" step="0.01" id="filterMaxRate" name="max_rate" class="form-control" placeholder="Max">
                </div>
                <div class="col-md-1 d-flex gap-1">
                    <button type="submit" class="btn btn-primary w-100 font-weight-bold" title="Apply Filters">
                        <i class="fas fa-search"></i>
                    </button>
                </div>

                @if($isSuperAdmin)
                <div class="col-md-3">
                    <label for="filterBranch">Branch</label>
                    <select id="filterBranch" name="branch_id" class="form-control">
                        <option value="">All Branches</option>
                        @foreach($branches as $b)
                            <option value="{{ $b->id }}">{{ $b->name }}</option>
                        @endforeach
                    </select>
                </div>
                @endif
                <div class="col-md-4">
                    <label for="filterSearch">Keyword / Reference #</label>
                    <input type="text" id="filterSearch" name="search" class="form-control" placeholder="Search product name, code, model, or invoice #...">
                </div>
                <div class="col-md-2">
                    <button type="button" id="btnResetFilters" class="btn btn-outline-secondary w-100 font-weight-bold">
                        <i class="fas fa-undo me-1"></i> Reset Filters
                    </button>
                </div>
            </form>
        </div>

        {{-- Ledger Table --}}
        <div class="rl-table-card">
            <div class="table-responsive">
                <table class="table rl-table mb-0" id="rateLedgerTable">
                    <thead>
                        <tr>
                            <th style="width: 55px;" class="text-center">#</th>
                            <th>Product Name</th>
                            <th class="text-end">Wholesale Rate</th>
                            <th class="text-end">Purchase Rate</th>
                            <th>Date</th>
                            <th>Source / Reference</th>
                        </tr>
                    </thead>
                    <tbody id="rateLedgerBody">
                        <tr>
                            <td colspan="6" class="text-center py-4 text-muted">
                                <i class="fas fa-spinner fa-spin me-2"></i> Loading rate ledger...
                            </td>
                        </tr>
                    </tbody>
                </table>
            </div>
        </div>
    </div>
</div>

@section('js')
<script>
$(document).ready(function() {
    if ($.fn.select2) {
        $('#filterProduct').select2({
            placeholder: 'All Products',
            allowClear: true,
            width: '100%'
        });
    }

    var currentRows = [];

    function formatMoney(val) {
        return 'Rs. ' + parseFloat(val || 0).toLocaleString('en-PK', {
            minimumFractionDigits: 2,
            maximumFractionDigits: 2
        });
    }

    function renderDiffBadge(oldVal, diff) {
        if (oldVal === null || diff === null || Math.abs(diff) < 0.01) {
            return '';
        }
        var arrow = diff > 0 ? '&uarr;' : '&darr;';
        var cls = diff > 0 ? 'delta-up' : 'delta-down';
        var sign = diff > 0 ? '+' : '';
        return '<div class="' + cls + '">Old: ' + formatMoney(oldVal) + ' (' + arrow + ' ' + sign + parseFloat(diff).toLocaleString('en-PK', {minimumFractionDigits: 2, maximumFractionDigits: 2}) + ')</div>';
    }

    function renderSourceBadge(sourceType) {
        var map = {
            'purchase_invoice': { label: 'Purchase Invoice', cls: 'bg-info text-white' },
            'purchase_edit':    { label: 'Purchase Edit',    cls: 'bg-warning text-dark' },
            'product_edit':     { label: 'Product Edit',     cls: 'bg-primary text-white' },
            'product_create':   { label: 'Initial Rate',     cls: 'bg-secondary text-white' },
            'opening_stock':    { label: 'Opening Stock',    cls: 'bg-success text-white' }
        };
        var item = map[sourceType] || { label: sourceType || 'Update', cls: 'bg-light text-dark border' };
        return '<span class="source-badge ' + item.cls + '">' + item.label + '</span>';
    }

    function loadRateLedger() {
        var params = $('#rateLedgerFilterForm').serialize();
        $('#rateLedgerBody').html('<tr><td colspan="6" class="text-center py-4 text-muted"><i class="fas fa-spinner fa-spin me-2"></i> Loading rate ledger...</td></tr>');

        $.ajax({
            url: '{{ route("report.rate_ledger.fetch") }}',
            type: 'GET',
            data: params,
            success: function(res) {
                currentRows = res.rows || [];
                var s = res.summary || {};

                $('#kpiTotalEntries').text(s.total_entries || 0);
                $('#kpiProductsCount').text(s.distinct_products || 0);
                $('#kpiAvgWholesale').text(formatMoney(s.avg_wholesale || 0));
                $('#kpiAvgPurchase').text(formatMoney(s.avg_purchase || 0));

                if (!currentRows.length) {
                    $('#rateLedgerBody').html('<tr><td colspan="6" class="text-center py-4 text-muted">No rate history entries matched your filters.</td></tr>');
                    return;
                }

                var html = '';
                currentRows.forEach(function(r, idx) {
                    html += '<tr>' +
                        '<td class="text-center text-muted font-weight-bold">' + (idx + 1) + '</td>' +
                        '<td>' +
                            '<div class="font-weight-bold text-dark">' + $('<div>').text(r.product_name).html() + '</div>' +
                            '<small class="text-muted">' + $('<div>').text(r.item_code).html() + (r.model ? ' &bull; ' + $('<div>').text(r.model).html() : '') + '</small>' +
                        '</td>' +
                        '<td class="text-end">' +
                            '<div class="rate-pill text-success">' + formatMoney(r.wholesale_rate) + '</div>' +
                            renderDiffBadge(r.old_wholesale_rate, r.wholesale_diff) +
                        '</td>' +
                        '<td class="text-end">' +
                            '<div class="rate-pill text-primary">' + formatMoney(r.purchase_rate) + '</div>' +
                            renderDiffBadge(r.old_purchase_rate, r.purchase_diff) +
                        '</td>' +
                        '<td>' +
                            '<div class="font-weight-bold text-dark">' + $('<div>').text(r.changed_date).html() + '</div>' +
                            '<small class="text-muted">' + $('<div>').text(r.changed_time).html() + '</small>' +
                        '</td>' +
                        '<td>' +
                            renderSourceBadge(r.source_type) +
                            '<div class="small text-muted mt-1">' +
                                (r.reference_no && r.reference_no !== '-' ? 'Ref: <strong>' + $('<div>').text(r.reference_no).html() + '</strong> &bull; ' : '') +
                                $('<div>').text(r.changed_by).html() +
                            '</div>' +
                        '</td>' +
                    '</tr>';
                });
                $('#rateLedgerBody').html(html);
            },
            error: function() {
                $('#rateLedgerBody').html('<tr><td colspan="6" class="text-center py-4 text-danger">Failed to load rate ledger. Please try again.</td></tr>');
            }
        });
    }

    $('#rateLedgerFilterForm').on('submit', function(e) {
        e.preventDefault();
        loadRateLedger();
    });

    $('#filterProduct, #filterFromDate, #filterToDate, #filterRateType, #filterBranch').on('change', function() {
        loadRateLedger();
    });

    $('#btnResetFilters').on('click', function() {
        $('#rateLedgerFilterForm')[0].reset();
        if ($.fn.select2) {
            $('#filterProduct').val('').trigger('change');
        }
        loadRateLedger();
    });

    $('#btnExportCsv').on('click', function() {
        if (!currentRows.length) return;
        var headers = ['#', 'Item Code', 'Product Name', 'Model', 'Wholesale Rate', 'Old Wholesale', 'Purchase Rate', 'Old Purchase', 'Date', 'Source', 'Reference', 'Changed By'];
        var lines = [headers.join(',')];
        currentRows.forEach(function(r, idx) {
            var row = [
                idx + 1,
                '"' + String(r.item_code || '').replace(/"/g, '""') + '"',
                '"' + String(r.product_name || '').replace(/"/g, '""') + '"',
                '"' + String(r.model || '').replace(/"/g, '""') + '"',
                r.wholesale_rate,
                r.old_wholesale_rate !== null ? r.old_wholesale_rate : '',
                r.purchase_rate,
                r.old_purchase_rate !== null ? r.old_purchase_rate : '',
                '"' + String(r.changed_date || '') + ' ' + String(r.changed_time || '') + '"',
                '"' + String(r.source_type || '') + '"',
                '"' + String(r.reference_no || '').replace(/"/g, '""') + '"',
                '"' + String(r.changed_by || '').replace(/"/g, '""') + '"'
            ];
            lines.push(row.join(','));
        });
        var blob = new Blob(["\uFEFF" + lines.join("\r\n")], { type: 'text/csv;charset=utf-8;' });
        var url = URL.createObjectURL(blob);
        var a = document.createElement('a');
        a.href = url;
        a.download = 'Product_Rate_Ledger_' + new Date().toISOString().slice(0, 10) + '.csv';
        document.body.appendChild(a);
        a.click();
        document.body.removeChild(a);
    });

    loadRateLedger();
});
</script>
@endsection
@endsection
