@extends('admin_panel.layout.app')

@section('content')
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/select2@4.1.0-rc.0/dist/css/select2.min.css" rel="stylesheet" />
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <style>
        body {
            background-color: #f4f6f9;
            font-family: 'Inter', -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif;
            font-size: 0.85rem;
        }
        .main-container { max-width: 100%; margin: 0 auto; padding: 0 5px; }
        .card-panel {
            background: #ffffff;
            border: 1px solid #e2e8f0;
            border-radius: 6px;
            box-shadow: 0 1px 2px rgba(0, 0, 0, 0.04);
            padding: 8px;
        }
        .section-title { font-weight: 700; color: #1e293b; text-transform: uppercase; letter-spacing: 0.3px; }
        .form-control, .form-select { font-size: 0.8rem; border-color: #cbd5e1; }
        .input-readonly { background-color: #f8fafc !important; cursor: not-allowed; }
        .sales-table { border-collapse: collapse !important; width: 100%; }
        .sales-table thead th {
            background-color: #1e293b !important;
            color: #ffffff !important;
            font-size: 0.7rem !important;
            font-weight: 700 !important;
            text-transform: uppercase;
            padding: 5px 4px !important;
            border: 1px solid #334155 !important;
            text-align: center;
            white-space: nowrap;
        }
        .sales-table thead th.col-product { text-align: left !important; padding-left: 6px !important; }
        .sales-table tbody td {
            border: 1px solid #cbd5e1 !important;
            padding: 0 !important;
            vertical-align: middle !important;
            background-color: #ffffff;
            height: 26px !important;
        }
        .sales-table tbody .form-control, .sales-table tbody .form-select {
            border: none !important;
            border-radius: 0 !important;
            box-shadow: none !important;
            height: 26px !important;
            margin: 0 !important;
            padding: 1px 4px !important;
            width: 100% !important;
            background-color: transparent !important;
            text-align: center;
            color: #1e293b !important;
            font-weight: 500 !important;
            font-size: 0.76rem !important;
        }
        .sales-table tbody .select2-container--default .select2-selection--single {
            height: 26px !important;
            padding: 0 !important;
            border: none !important;
            border-radius: 0 !important;
            background-color: transparent !important;
            display: flex;
            align-items: center;
        }
        .sales-table tbody .select2-container--default .select2-selection--single .select2-selection__rendered {
            line-height: 26px !important;
            padding-left: 4px !important;
            font-size: 0.76rem !important;
            color: #1e293b !important;
            font-weight: 500 !important;
        }
        .sales-table tbody .select2-container--default .select2-selection--single .select2-selection__arrow {
            height: 26px !important;
            right: 4px !important;
        }
        .sales-table tfoot td {
            background-color: #e2e8f0 !important;
            border: 1px solid #94a3b8 !important;
            border-top: 2px solid #64748b !important;
            padding: 2px 4px !important;
            font-weight: 700 !important;
            color: #0f172a !important;
            font-size: 0.78rem !important;
        }
        .col-idx { width: 25px !important; }
        .col-product { width: auto !important; min-width: 160px !important; }
        .col-warehouse { width: 145px !important; }
        .col-stock { width: 60px !important; }
        .col-qty { width: 95px !important; }
        .col-pieces { width: 55px !important; }
        .col-price-p { width: 85px !important; }
        .col-disc { width: 80px !important; }
        .col-amount { width: 95px !important; }
        .col-action { width: 32px !important; text-align: center; }
        .summary-row {
            display: flex;
            justify-content: space-between;
            align-items: center;
            padding: 2px 0;
            border-bottom: 1px dashed #e2e8f0;
            font-size: 0.78rem;
        }
        .summary-val-net { font-size: 1.1rem !important; font-weight: 800 !important; color: #2563eb !important; }
        .btn-save-complete {
            background: linear-gradient(135deg, #10b981 0%, #059669 100%) !important;
            border: none !important;
            color: #ffffff !important;
            font-weight: 700 !important;
            box-shadow: 0 2px 4px rgba(16, 185, 129, 0.3) !important;
        }
        .top-info-fields-row {
            display: grid;
            grid-template-columns: 180px 200px 130px 180px 1fr;
            gap: 6px;
            align-items: flex-end;
            margin-bottom: 4px;
        }
        @media (max-width: 992px) {
            .top-info-fields-row { grid-template-columns: 1fr 1fr; }
        }
    </style>

    <div class="container-fluid px-2 py-1">
        <div class="main-container">
            <form id="directPurchaseReturnForm" autocomplete="off">
                @csrf
                <input type="hidden" id="vendor_id" name="vendor_id" value="">
                <input type="hidden" id="previousBalance" name="previousBalance" value="0">

                {{-- TOP HEADER BAR --}}
                <div class="d-flex justify-content-between align-items-center mb-1 px-1">
                    <div class="d-flex align-items-center gap-2">
                        <a href="{{ route('purchase.return.index') }}" class="btn btn-sm btn-light border rounded-circle" title="Back"><i class="fas fa-arrow-left text-secondary"></i></a>
                        <div>
                            <h5 class="mb-0 fw-bold text-dark d-flex align-items-center gap-2" style="font-size: 1.05rem;">
                                <i class="fas fa-undo text-primary"></i> Direct Purchase Return
                                <span class="badge font-monospace px-2 py-1 rounded-pill" style="font-size: 0.78rem; background: #e6fcf5; color: #059669; border: 1px solid #a7f3d0;">
                                    <i class="fas fa-file-invoice me-1"></i><span id="headerReturnRef">{{ $nextReturnNumber }}</span>
                                </span>
                            </h5>
                            <small class="text-muted" style="font-size: 0.7rem;">Return items to supplier directly without purchase invoice reference</small>
                        </div>
                    </div>
                    <div class="d-flex align-items-center gap-2">
                        <a href="{{ route('purchase.return.index') }}" class="btn btn-sm btn-light border rounded-3 text-secondary fw-bold" style="font-size:0.75rem;">
                            <i class="fas fa-list text-primary me-1"></i>Purchase Returns
                        </a>
                    </div>
                </div>

                {{-- TOP INFORMATION PANEL --}}
                <div class="card-panel mb-1 bg-white border rounded-3 shadow-xs" style="padding: 4px 6px !important;">
                    <div class="top-info-fields-row">
                        <div>
                            <label class="form-label fw-bold text-uppercase text-primary mb-0 d-flex align-items-center" style="font-size:0.67rem; margin-bottom: 2px !important;">
                                <i class="fas fa-building me-1"></i>Branch
                            </label>
                            @if (Auth::user() && Auth::user()->hasRole('super admin'))
                                <select class="form-select fw-bold border-primary shadow-xs" name="branch_id" id="branch_id" style="font-size:0.78rem; height: 34px; padding-top: 4px; padding-bottom: 4px; line-height: 1.4;">
                                    @foreach($branches as $b)
                                        <option value="{{ $b->id }}" {{ (isset($defaultBranchId) && $defaultBranchId == $b->id) ? 'selected' : '' }}>
                                            {{ $b->name }}
                                        </option>
                                    @endforeach
                                </select>
                            @else
                                <div class="form-control form-control-sm bg-light fw-bold text-primary text-truncate" style="font-size:0.78rem; height: 34px; padding-top: 4px; padding-bottom: 4px; line-height: 24px;">
                                    <i class="fas fa-store me-1"></i>{{ Auth::user()->branch->name ?? 'Default Branch' }}
                                </div>
                                <input type="hidden" name="branch_id" id="branch_id" value="{{ Auth::user()->branch_id ?? 1 }}">
                            @endif
                        </div>

                        <div>
                            <label class="form-label fw-bold text-uppercase text-secondary mb-0 d-flex align-items-center" style="font-size:0.67rem; margin-bottom: 2px !important;">
                                <i class="fas fa-map-marker-alt text-info me-1"></i>Location (Default)
                            </label>
                            @php
                                $activeBranch = (isset($branches) && count($branches) > 0) ? ($branches->firstWhere('id', $defaultBranchId ?? null) ?? $branches->first()) : null;
                                $assignedWhs = ($activeBranch && $activeBranch->warehouses) ? $activeBranch->warehouses : collect();
                            @endphp
                            <select class="form-select fw-bold shadow-xs" name="warehouse_id" id="globalWarehouseSelect" style="font-size:0.78rem; height: 34px; padding-top: 4px; padding-bottom: 4px; line-height: 1.4;">
                                @if($activeBranch)
                                    <optgroup label="Shops / Branches (Shop Stock)">
                                        <option value="branch_{{ $activeBranch->id }}" selected>
                                            {{ $activeBranch->name }} (Shop)
                                        </option>
                                    </optgroup>
                                @endif
                                @if(isset($assignedWhs) && count($assignedWhs) > 0)
                                    <optgroup label="Warehouses (Godown Stock)">
                                        @foreach($assignedWhs as $w)
                                            <option value="warehouse_{{ $w->id }}">
                                                {{ $w->warehouse_name ?? $w->name }}
                                            </option>
                                        @endforeach
                                    </optgroup>
                                @endif
                            </select>
                        </div>

                        <div>
                            <label class="form-label fw-bold text-uppercase text-secondary mb-0 d-flex align-items-center" style="font-size:0.67rem; margin-bottom: 2px !important;">
                                <i class="far fa-calendar-alt text-success me-1"></i>Date
                            </label>
                            <input type="date" name="return_date" class="form-control text-center fw-bold shadow-xs" id="returnDateInput" value="{{ date('Y-m-d') }}" style="font-size:0.78rem; height: 34px; padding-top: 4px; padding-bottom: 4px; line-height: 1.4;">
                        </div>

                        <div>
                            <label class="form-label fw-bold text-uppercase text-primary mb-0 d-flex align-items-center" style="font-size:0.67rem; margin-bottom: 2px !important;">
                                <i class="fas fa-barcode text-primary me-1"></i>Return Reference:
                            </label>
                            <input type="text" class="form-control fw-bold shadow-xs text-dark" name="reference" id="referenceInput" value="{{ $nextReturnNumber }}" style="font-size:0.78rem; height: 34px; padding-top: 4px; padding-bottom: 4px; line-height: 1.4;">
                        </div>

                        <div>
                            <label class="form-label fw-bold text-uppercase text-secondary mb-0 d-flex align-items-center" style="font-size:0.67rem; margin-bottom: 2px !important;">
                                <i class="fas fa-sticky-note text-warning me-1"></i>Return Note:
                            </label>
                            <input type="text" class="form-control shadow-xs" name="return_note" id="returnNote" placeholder="Reason for return..." style="font-size:0.78rem; height: 34px; padding-top: 4px; padding-bottom: 4px; line-height: 1.4;">
                        </div>
                    </div>

                    {{-- VENDOR SELECTION --}}
                    <div style="margin-top: 3px;">
                        <div class="d-flex justify-content-between align-items-center" style="margin-bottom: 2px !important;">
                            <label class="form-label fw-bold text-uppercase text-primary mb-0 d-flex align-items-center" style="font-size:0.67rem;">
                                <i class="fas fa-truck text-primary me-1"></i>Vendor / Supplier Selection <span class="text-danger ms-1">*</span>
                            </label>
                            <div class="d-flex align-items-center gap-1" style="font-size:0.75rem;">
                                <span class="text-muted fw-semibold">Prev. Payable:</span>
                                <span id="badgeVendorPrevBal" class="badge bg-danger-subtle text-danger border border-danger-subtle fw-bold font-monospace px-2 py-0" style="font-size:0.78rem;">Rs 0.00</span>
                            </div>
                        </div>
                        <select class="form-select" id="vendorSelect" style="width:100%">
                            <option value="">Select or search vendor...</option>
                            @foreach($vendors as $v)
                                <option value="{{ $v->id }}"
                                    data-name="{{ $v->name }}"
                                    data-prev-balance="{{ $v->closing_balance ?? $v->opening_balance ?? 0 }}">
                                    {{ $v->name }}
                                </option>
                            @endforeach
                        </select>
                    </div>
                </div>

                <!-- 2-COLUMN RESPONSIVE LAYOUT -->
                <div class="row align-items-stretch">
                    <!-- LEFT MAIN AREA: Items Grid Table -->
                    <div class="col-12 col-lg-8 col-xl-9">
                        <div class="card-panel d-flex flex-column h-100 bg-white" style="border-radius:4px; padding: 6px 8px !important;">
                            <div class="d-flex justify-content-between align-items-center mb-1 flex-wrap gap-1">
                                <div class="section-title mb-0" style="font-size:0.8rem;">Return Items (<span id="itemsRowCount">0</span>)</div>
                                <button type="button" class="btn btn-primary btn-sm py-1 px-3 rounded-pill fw-bold" id="btnAddRow" style="font-size:0.75rem;">
                                    <i class="fas fa-plus me-1"></i>Add Row
                                </button>
                            </div>

                            <div class="table-responsive flex-grow-1" style="overflow-x: auto; overflow-y: visible;">
                                <table class="table table-bordered sales-table mb-0" id="returnTable" style="width: 100%;">
                                    <thead>
                                        <tr>
                                            <th class="col-idx text-center">#</th>
                                            <th class="col-product text-start">PRODUCT / MODEL</th>
                                            <th class="col-warehouse">WAREHOUSE</th>
                                            <th class="col-stock">STOCK</th>
                                            <th class="col-qty">QTY</th>
                                            <th class="col-pieces">PCS</th>
                                            <th class="col-price-p">PRICE</th>
                                            <th class="col-disc">DISCOUNT</th>
                                            <th class="col-amount">AMOUNT</th>
                                            <th class="col-action">×</th>
                                        </tr>
                                    </thead>
                                    <tbody id="returnTableBody"></tbody>
                                    <tfoot>
                                        <tr>
                                            <td colspan="4" class="text-end fw-bold">GRID TOTAL:</td>
                                            <td class="text-center fw-bold" id="footerTotalQty">0</td>
                                            <td class="text-center fw-bold" id="footerTotalPieces">0</td>
                                            <td></td>
                                            <td class="text-end fw-bold" id="footerTotalDisc">0.00</td>
                                            <td class="text-end fw-bold text-dark" id="footerTotalAmount">0.00</td>
                                            <td></td>
                                        </tr>
                                    </tfoot>
                                </table>
                            </div>
                        </div>
                    </div>

                    <!-- RIGHT SIDEBAR: Summary & Refund Settlement -->
                    <div class="col-12 col-lg-4 col-xl-3 mt-2 mt-lg-0">
                        <div class="d-flex flex-column gap-1 h-100">
                            <div class="card-panel bg-white" style="border-radius:4px; padding: 6px 8px !important;">
                                <div class="d-flex align-items-center justify-content-between mb-1 pb-1 border-bottom">
                                    <span class="fw-bold text-dark" style="font-size:0.8rem;"><i class="fas fa-calculator text-primary me-1"></i>Summary</span>
                                    <span class="badge bg-primary text-white px-2 py-0.5 fw-bold" style="font-size: 0.65rem;">Live</span>
                                </div>
                                <div class="summary-row">
                                    <span class="text-muted">Total Amount</span>
                                    <span class="fw-bold" id="sumGross">0.00</span>
                                </div>
                                <div class="summary-row">
                                    <span class="text-muted">Line Discount</span>
                                    <span class="fw-bold text-danger" id="sumDisc">0.00</span>
                                </div>
                                <div class="summary-row">
                                    <span class="fw-bold text-dark">Current Net</span>
                                    <span class="summary-val-net" id="sumNet">0.00</span>
                                </div>
                                <div class="summary-row">
                                    <span class="text-muted">Prev. Payable</span>
                                    <span class="fw-bold text-danger" id="sumPrevBalance">0.00</span>
                                </div>
                                <div class="summary-row" id="rowRefundPaid" style="display: none;">
                                    <span class="text-muted">Cash Refund Recv</span>
                                    <span class="fw-bold text-success" id="sumRefundPaid">0.00</span>
                                </div>
                                <div class="summary-row">
                                    <span class="fw-bold text-danger" id="lblBalanceDue">Balance Payable</span>
                                    <span class="fw-bold text-danger" id="sumAfterBalance">0.00</span>
                                </div>

                                <div class="mt-2 pt-2 border-top">
                                    <label class="form-label fw-bold text-primary mb-1 d-block" style="font-size: 0.72rem;">REFUND METHOD</label>
                                    <div class="d-flex align-items-center gap-2">
                                        <div class="form-check form-check-inline mb-0 d-flex align-items-center gap-1">
                                            <input class="form-check-input" type="radio" name="refund_type" id="refundCredit" value="credit" checked style="cursor: pointer;">
                                            <label class="form-check-label badge border border-danger text-danger px-2 py-1 fw-bold" for="refundCredit" style="cursor: pointer; font-size: 0.75rem; background:#fff;">
                                                <i class="fas fa-file-invoice text-danger me-1"></i>Credit Note
                                            </label>
                                        </div>
                                        <div class="form-check form-check-inline mb-0 d-flex align-items-center gap-1">
                                            <input class="form-check-input" type="radio" name="refund_type" id="refundCash" value="cash" style="cursor: pointer;">
                                            <label class="form-check-label badge bg-success text-white px-2 py-1 fw-bold" for="refundCash" style="cursor: pointer; font-size: 0.75rem;">
                                                <i class="fas fa-money-bill-wave text-white me-1"></i>Cash Refund
                                            </label>
                                        </div>
                                    </div>
                                </div>
                            </div>

                            <div class="card-panel bg-white flex-grow-1 flex-column" id="paymentMethodsSection" style="display: none !important; border-radius:4px; padding: 6px 8px !important;">
                                <div class="d-flex align-items-center justify-content-between mb-1 pb-1 border-bottom">
                                    <span class="fw-bold text-dark" style="font-size:0.8rem;"><i class="fas fa-wallet text-success me-1"></i>Refund Account</span>
                                    <button type="button" class="btn btn-sm btn-outline-primary py-0 px-2 fw-bold" id="btnAddRefundAccount" style="font-size:0.7rem;">
                                        <i class="fas fa-plus me-1"></i>Add Account
                                    </button>
                                </div>
                                <div id="refundAccountsWrapper" class="mb-1">
                                    <div class="refund-acc-item mb-2">
                                        <div class="d-flex gap-1 align-items-center refund-acc-row">
                                            <select class="form-select form-select-sm refund-account bg-light fw-bold" name="refund_account_id[]" style="font-size:0.75rem;">
                                                @foreach ($accounts as $acc)
                                                    <option value="{{ $acc->id }}" data-balance="{{ (float)($acc->current_balance ?? 0) }}" {{ str_contains(strtolower($acc->title ?? ''), 'cash in hand') ? 'selected' : '' }}>
                                                        {{ $acc->title }}
                                                    </option>
                                                @endforeach
                                            </select>
                                            <input type="number" step="0.01" class="form-control form-control-sm text-end refund-amount fw-bold" name="refund_amount[]" placeholder="0.00" style="width: 100px; font-size:0.75rem;">
                                        </div>
                                        <div class="refund-acc-balance text-muted" style="font-size: 0.68rem; margin-top: 2px; padding-left: 2px;">
                                            Balance: <span class="acc-bal-val fw-bold text-success">Rs 0.00</span>
                                        </div>
                                    </div>
                                </div>
                            </div>

                            <button type="button" class="btn btn-save-complete w-100 mt-auto py-2" id="btnSaveReturn" style="font-size: 0.85rem !important;">
                                <i class="fas fa-save me-2"></i>Save &amp; Complete (F9)
                            </button>
                        </div>
                    </div>
                </div>

                <input type="hidden" name="total_subtotal" id="inputTotalSubtotal" value="0">
                <input type="hidden" name="total_extra_discount" id="inputTotalExtraDiscount" value="0">
                <input type="hidden" name="total_net" id="inputTotalNet" value="0">
                <input type="hidden" name="cash_refund_amount" id="inputCashRefundAmount" value="0">
            </form>
        </div>
    </div>
@endsection

@section('js')
    <script>
        $(document).ready(function() {
            const branchWarehouseMap = @json($branchWarehouseMap ?? []);
            const allBranches = @json($branches ?? []);
            const allAccounts = @json($accounts ?? []);
            const canManagePrices = {{ ($canManagePrices ?? false) ? 'true' : 'false' }};

            function toNum(val) {
                const n = parseFloat(val);
                return isNaN(n) ? 0 : n;
            }

            $('#vendorSelect').select2({
                placeholder: 'Select or search vendor...',
                allowClear: true,
                width: '100%'
            }).on('change', function() {
                const $opt = $(this).find(':selected');
                const prevBal = toNum($opt.data('prev-balance'));
                const vId = $(this).val();
                $('#vendor_id').val(vId || '');
                $('#previousBalance').val(vId ? prevBal : 0);
                const formatted = (vId ? prevBal : 0).toLocaleString('en-US', { minimumFractionDigits: 2 });
                $('#badgeVendorPrevBal').text('Rs ' + formatted);
                $('#sumPrevBalance').text(formatted);
                updateTotals();
            });

            function buildWarehouseOptionsHtml(selectedVal) {
                const branchId = $('#branch_id').val();
                let html = '';
                const branchObj = allBranches.find(b => b.id == branchId);
                if (branchObj) {
                    html += '<optgroup label="Shops / Branches">';
                    const isShopSel = (selectedVal === 'branch_' + branchObj.id) ? 'selected' : '';
                    html += `<option value="branch_${branchObj.id}" ${isShopSel}>${branchObj.name} (Shop)</option>`;
                    html += '</optgroup>';
                }
                const whList = branchWarehouseMap[branchId] || [];
                if (whList.length > 0) {
                    html += '<optgroup label="Warehouses">';
                    whList.forEach(w => {
                        const val = 'warehouse_' + w.id;
                        const isSel = (selectedVal === val) ? 'selected' : '';
                        html += `<option value="${val}" ${isSel}>${w.warehouse_name || w.name}</option>`;
                    });
                    html += '</optgroup>';
                }
                return html;
            }

            function initProductSelect2($select) {
                $select.select2({
                    placeholder: 'Select Product / Model...',
                    allowClear: true,
                    width: '100%',
                    ajax: {
                        transport: function(params, success, failure) {
                            let term = (params.data && (params.data.term || params.data.q)) || '';
                            let page = (params.data && (params.data.page || 1)) || 1;
                            let branchId = $('#branch_id').val() || $('[name="branch_id"]').val() || '';
                            let ajaxUrl = term && term.length > 0 ? '/search_products' : '/search-products-sale';
                            $.ajax({
                                url: ajaxUrl,
                                data: { q: term, page: page, branch_id: branchId },
                                dataType: 'json',
                                success: function(data) { success(data); },
                                error: failure
                            });
                        },
                        delay: 250,
                        processResults: function(data, params) {
                            params.page = params.page || 1;
                            const mapProduct = function(p) {
                                let stockVal = (p.stock !== undefined && p.stock !== null) ? p.stock : (p.overall_stock || 0);
                                let selectId = p.select2_id || (p.variant_id ? (p.product_id + '_var_' + p.variant_id) : p.id);
                                let codeStr = p.base_item_code || p.item_code;
                                let nameStr = p.display_title || p.item_name || p.name || '';
                                let displayText = p.text || ((codeStr ? codeStr + ' — ' : '') + nameStr + ' [Stock: ' + stockVal + ']');
                                return { id: selectId, text: displayText, product: p };
                            };
                            if (Array.isArray(data)) {
                                return { results: data.map(mapProduct), pagination: { more: false } };
                            }
                            return { results: (data.products || []).map(mapProduct), pagination: { more: !!data.has_more } };
                        },
                        cache: false
                    }
                });
            }

            $(document).on('change', '.product-select', function() {
                const $row = $(this).closest('tr');
                const rawVal = $(this).val();
                if (!rawVal) return;

                const data = $(this).select2('data')[0];
                const prod = data ? data.product : null;

                if (prod) {
                    const actualProductId = prod.product_id || (typeof rawVal === 'string' && rawVal.includes('_var_') ? rawVal.split('_var_')[0] : rawVal);
                    $row.find('.product-id-hidden').val(actualProductId);
                    $row.find('.unit-hidden').val(prod.unit_name || prod.unit || 'pcs');
                    $row.data('piece-per-pack', parseFloat(prod.piece_per_pack) || 1);

                    // Auto-fetch wholesale price from Product Profile
                    let rate = parseFloat(prod.wholesale_price || 0);
                    $row.find('.return-price').val(rate.toFixed(2));

                    fetchRowStock($row, actualProductId);
                    recalcRow($row);
                }
            });

            function fetchRowStock($row, prodId) {
                const branchId = $('#branch_id').val();
                const locVal = $row.find('.row-warehouse').val() || $('#globalWarehouseSelect').val();
                let whId = (locVal && locVal.startsWith('warehouse_')) ? locVal.replace('warehouse_', '') : null;

                $.ajax({
                    url: '{{ route("sale.check.stock") }}',
                    data: { product_id: prodId, branch_id: branchId, warehouse_id: whId, location_id: locVal },
                    success: function(res) {
                        const stockVal = (res && typeof res.location_stock !== 'undefined')
                            ? res.location_stock
                            : ((res && typeof res.branch_stock !== 'undefined') ? res.branch_stock : 0);
                        $row.find('.row-stock').val(stockVal);
                    },
                    error: function() { $row.find('.row-stock').val(0); }
                });
            }

            function addNewRow() {
                const rowCount = $('#returnTableBody tr').length + 1;
                const currentLoc = $('#globalWarehouseSelect').val() || '';
                const readonlyAttr = canManagePrices ? '' : 'readonly';
                const readonlyClass = canManagePrices ? '' : 'input-readonly';

                const rowHtml = `
                    <tr>
                        <td class="text-center fw-bold text-muted row-index col-idx" style="vertical-align:middle; font-size:0.75rem;">${rowCount}</td>
                        <td class="col-product">
                            <select class="form-select product-select" name="product_id[]" style="width:100%"><option value=""></option></select>
                            <input type="hidden" class="product-id-hidden" name="product_id_hidden[]">
                            <input type="hidden" class="unit-hidden" name="unit[]" value="pcs">
                        </td>
                        <td class="col-warehouse">
                            <select class="form-select row-warehouse" name="row_warehouse[]" style="width: 100%; height: 26px; font-size: 0.78rem; padding: 2px 4px; font-weight: 600;">
                                ${buildWarehouseOptionsHtml(currentLoc)}
                            </select>
                        </td>
                        <td class="col-stock">
                            <input type="text" class="form-control row-stock text-center input-readonly" readonly tabindex="-1" value="0">
                        </td>
                        <td class="col-qty">
                            <input type="number" step="any" class="form-control return-qty text-center fw-bold" name="qty[]" placeholder="0" min="0" value="1" style="height: 26px; font-size: 0.85rem;">
                        </td>
                        <td class="col-pieces">
                            <input type="text" class="form-control total-pieces text-center input-readonly" readonly tabindex="-1" value="1">
                        </td>
                        <td class="col-price-p">
                            <input type="number" step="any" class="form-control return-price text-end fw-bold ${readonlyClass}" name="price[]" placeholder="0.00" min="0" value="0.00" style="height: 26px;" ${readonlyAttr}>
                        </td>
                        <td class="col-disc">
                            <input type="number" step="any" class="form-control item-disc text-end" name="item_disc[]" placeholder="0.00" min="0" value="0.00" style="height: 26px;">
                        </td>
                        <td class="col-amount">
                            <input type="text" class="form-control row-total text-end input-readonly text-dark fw-bold" name="total[]" value="0.00" readonly tabindex="-1">
                        </td>
                        <td class="col-action text-center">
                            <button type="button" class="btn btn-sm btn-outline-danger del-row py-0 px-1" tabindex="-1">&times;</button>
                        </td>
                    </tr>
                `;

                $('#returnTableBody').append(rowHtml);
                const $addedRow = $('#returnTableBody tr').last();
                initProductSelect2($addedRow.find('.product-select'));
                updateRowIndexNumbers();
                recalcRow($addedRow);
            }

            function updateRowIndexNumbers() {
                $('#returnTableBody tr').each(function(idx) {
                    $(this).find('.row-index').text(idx + 1);
                });
                $('#itemsRowCount').text($('#returnTableBody tr').length);
            }

            function recalcRow($row) {
                const qty = toNum($row.find('.return-qty').val());
                const price = toNum($row.find('.return-price').val());
                const disc = toNum($row.find('.item-disc').val());
                const ppp = toNum($row.data('piece-per-pack')) || 1;
                $row.find('.total-pieces').val(qty * ppp);
                $row.find('.row-total').val(Math.max(0, (qty * price) - disc).toFixed(2));
                updateTotals();
            }

            function updateTotals() {
                let grandQty = 0, grandPieces = 0, grandDisc = 0, grandGross = 0;
                $('#returnTableBody tr').each(function() {
                    const q = toNum($(this).find('.return-qty').val());
                    const pr = toNum($(this).find('.return-price').val());
                    const d = toNum($(this).find('.item-disc').val());
                    const pcs = toNum($(this).find('.total-pieces').val());
                    grandQty += q;
                    grandPieces += pcs;
                    grandDisc += d;
                    grandGross += (q * pr);
                });

                const grandNet = Math.max(0, grandGross - grandDisc);
                $('#footerTotalQty').text(grandQty);
                $('#footerTotalPieces').text(grandPieces);
                $('#footerTotalDisc').text(grandDisc.toFixed(2));
                $('#footerTotalAmount').text(grandNet.toFixed(2));
                $('#sumGross').text(grandGross.toFixed(2));
                $('#sumDisc').text(grandDisc.toFixed(2));
                $('#sumNet').text(grandNet.toFixed(2));

                $('#inputTotalSubtotal').val(grandGross.toFixed(2));
                $('#inputTotalExtraDiscount').val('0.00');
                $('#inputTotalNet').val(grandNet.toFixed(2));

                let totalRefundPaid = 0;
                if ($('#refundCash').is(':checked')) {
                    const $firstAmt = $('.refund-acc-row').first().find('.refund-amount');
                    if ($firstAmt.length && toNum($firstAmt.val()) === 0 && grandNet > 0) {
                        $firstAmt.val(grandNet.toFixed(2));
                    }
                    totalRefundPaid = calcCashRefund();
                } else {
                    $('#inputCashRefundAmount').val('0.00');
                    $('#sumRefundPaid').text('0.00');
                }

                const prevBal = toNum($('#previousBalance').val());
                const netBalance = prevBal - (grandNet - totalRefundPaid);
                if (netBalance >= 0) {
                    $('#lblBalanceDue').text('Balance Payable').removeClass('text-success').addClass('text-danger');
                    $('#sumAfterBalance').text(netBalance.toFixed(2)).removeClass('text-success').addClass('text-danger');
                } else {
                    $('#lblBalanceDue').text('Vendor Advance').removeClass('text-danger').addClass('text-success');
                    $('#sumAfterBalance').text(Math.abs(netBalance).toFixed(2)).removeClass('text-danger').addClass('text-success');
                }
            }

            function calcCashRefund() {
                let totalCash = 0;
                if ($('#refundCash').is(':checked')) {
                    $('.refund-acc-row').each(function() {
                        totalCash += toNum($(this).find('.refund-amount').val());
                    });
                }
                $('#inputCashRefundAmount').val(totalCash.toFixed(2));
                $('#sumRefundPaid').text(totalCash.toFixed(2));
                return totalCash;
            }

            $('#btnAddRow').on('click', addNewRow);
            $(document).on('input', '.return-qty, .return-price, .item-disc', function() { recalcRow($(this).closest('tr')); });
            $(document).on('change', '.row-warehouse', function() {
                const $row = $(this).closest('tr');
                const pid = $row.find('.product-id-hidden').val();
                if (pid) fetchRowStock($row, pid);
            });
            $(document).on('click', '.del-row', function() {
                $(this).closest('tr').remove();
                updateRowIndexNumbers();
                updateTotals();
            });

            function updateRefundMethodUI() {
                if ($('#refundCash').is(':checked')) {
                    $('#paymentMethodsSection').attr('style', 'display: flex !important; border-radius:4px; padding: 6px 8px !important;').removeClass('d-none');
                    $('#rowRefundPaid').show();
                    const net = toNum($('#inputTotalNet').val());
                    const $firstAmt = $('.refund-acc-row').first().find('.refund-amount');
                    if ($firstAmt.length && toNum($firstAmt.val()) === 0) {
                        $firstAmt.val(net.toFixed(2));
                    }
                } else {
                    $('#paymentMethodsSection').attr('style', 'display: none !important; border-radius:4px; padding: 6px 8px !important;').addClass('d-none');
                    $('#rowRefundPaid').hide();
                    $('.refund-acc-row .refund-amount').val('0.00');
                }
                updateTotals();
            }

            $('input[name="refund_type"]').on('change', updateRefundMethodUI);
            updateRefundMethodUI();

            function updateRefundAccountBalance($select) {
                const bal = toNum($select.find(':selected').data('balance'));
                const formatted = bal.toLocaleString('en-US', { minimumFractionDigits: 2, maximumFractionDigits: 2 });
                const $balSpan = $select.closest('.refund-acc-item').find('.acc-bal-val');
                $balSpan.text('Rs ' + formatted)
                    .toggleClass('text-danger', bal < 0)
                    .toggleClass('text-success', bal >= 0);
            }

            $(document).on('change', '.refund-account', function() {
                updateRefundAccountBalance($(this));
            });
            $('.refund-account').each(function() {
                updateRefundAccountBalance($(this));
            });

            $('#btnAddRefundAccount').on('click', function() {
                let optionsHtml = '';
                allAccounts.forEach(acc => {
                    const bal = toNum(acc.current_balance !== undefined ? acc.current_balance : acc.opening_balance);
                    optionsHtml += `<option value="${acc.id}" data-balance="${bal}">${acc.title}</option>`;
                });
                const $newItem = $(`
                    <div class="refund-acc-item mb-2">
                        <div class="d-flex gap-1 align-items-center refund-acc-row">
                            <select class="form-select form-select-sm refund-account bg-light fw-bold" name="refund_account_id[]" style="font-size:0.75rem;">${optionsHtml}</select>
                            <input type="number" step="0.01" class="form-control form-control-sm text-end refund-amount fw-bold" name="refund_amount[]" placeholder="0.00" style="width: 100px; font-size:0.75rem;">
                            <button type="button" class="btn btn-xs btn-outline-danger del-refund-row py-0 px-1">&times;</button>
                        </div>
                        <div class="refund-acc-balance text-muted" style="font-size: 0.68rem; margin-top: 2px; padding-left: 2px;">
                            Balance: <span class="acc-bal-val fw-bold text-success">Rs 0.00</span>
                        </div>
                    </div>
                `);
                $('#refundAccountsWrapper').append($newItem);
                updateRefundAccountBalance($newItem.find('.refund-account'));
                updateTotals();
            });

            $(document).on('input', '.refund-amount', updateTotals);
            $(document).on('click', '.del-refund-row', function() {
                $(this).closest('.refund-acc-item').remove();
                updateTotals();
            });

            $('#branch_id').on('change', function() {
                const newWhOptions = buildWarehouseOptionsHtml('');
                $('#globalWarehouseSelect').html(newWhOptions);
                $('.row-warehouse').html(newWhOptions);
            });

            $('#globalWarehouseSelect').on('change', function() {
                $('.row-warehouse').val($(this).val()).trigger('change');
            });

            function submitDirectReturn() {
                if (!$('#vendor_id').val()) {
                    Swal.fire({ icon: 'warning', title: 'Vendor Required', text: 'Please select a Vendor / Supplier!' });
                    return;
                }
                if (toNum($('#footerTotalQty').text()) <= 0) {
                    Swal.fire({ icon: 'warning', title: 'No Items', text: 'Please add at least one product with quantity to return!' });
                    return;
                }
                if ($('#refundCash').is(':checked') && toNum($('#inputCashRefundAmount').val()) <= 0) {
                    Swal.fire({ icon: 'warning', title: 'Refund Amount Missing', text: 'Please specify the cash refund amount!' });
                    return;
                }

                Swal.fire({
                    title: 'Confirm Direct Purchase Return?',
                    text: 'This will deduct stock and update the vendor ledger!',
                    icon: 'question',
                    showCancelButton: true,
                    confirmButtonColor: '#10b981',
                    cancelButtonColor: '#6c757d',
                    confirmButtonText: 'Yes, Save Return'
                }).then((result) => {
                    if (result.isConfirmed) {
                        $('#btnSaveReturn').prop('disabled', true);
                        $.ajax({
                            url: '{{ route("purchase.direct_return.store") }}',
                            method: 'POST',
                            data: $('#directPurchaseReturnForm').serialize(),
                            success: function(res) {
                                Swal.fire({
                                    icon: 'success',
                                    title: 'Return Saved!',
                                    text: res.message || 'Direct Purchase Return successfully recorded!',
                                    timer: 1800,
                                    showConfirmButton: false
                                }).then(() => {
                                    window.location.href = res.redirect || '{{ route("purchase.return.index") }}';
                                });
                            },
                            error: function(xhr) {
                                $('#btnSaveReturn').prop('disabled', false);
                                let errorMsg = 'Failed to save return.';
                                if (xhr.responseJSON && xhr.responseJSON.message) errorMsg = xhr.responseJSON.message;
                                Swal.fire({ icon: 'error', title: 'Error', text: errorMsg });
                            }
                        });
                    }
                });
            }

            $('#btnSaveReturn').on('click', submitDirectReturn);
            $(document).on('keydown', function(e) {
                if (e.key === 'F9') {
                    e.preventDefault();
                    submitDirectReturn();
                }
            });

            addNewRow();
        });
    </script>
@endsection
