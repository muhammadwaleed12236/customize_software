@extends('admin_panel.layout.app')

@section('content')
    @can('product.create')
        @section('css')
        <style>
            @import url('https://fonts.googleapis.com/css2?family=Noto+Naskh+Arabic:wght@500;600;700&family=Noto+Sans+Arabic:wght@500;600;700&display=swap');

            /* Urdu Input Styling - Large Legible Font */
            /* Urdu Input Styling - Compact yet Legible */
            .urdu-input, #item_name_urdu, input[name="item_name_urdu"] {
                direction: rtl !important;
                font-family: 'Noto Naskh Arabic', 'Noto Sans Arabic', 'Segoe UI', 'Tahoma', sans-serif !important;
                font-size: 14.5px !important;
                font-weight: 600 !important;
                height: 34px !important;
                line-height: 1.4 !important;
                padding: 2px 10px !important;
                color: #0f172a !important;
            }
            .urdu-label {
                font-family: 'Noto Naskh Arabic', 'Noto Sans Arabic', sans-serif !important;
                font-size: 12.5px !important;
                font-weight: 700 !important;
            }

            /* Compact Scroll-Free Layout */
            .main-content-inner { background: #fff; padding: 14px 20px; border-radius: 10px; box-shadow: 0 1px 3px rgba(0,0,0,0.05); }
            .form-section { display: flex; flex-wrap: wrap; gap: 16px; align-items: flex-start; }
            .image-col { width: 190px; flex-shrink: 0; }
            .fields-col { flex: 1; min-width: 0; }
            
            /* Field Styling */
            .field-group { margin-bottom: 0px; flex: 1; min-width: 0; }
            .field-label { display: block; font-weight: 600; color: #334155; margin-bottom: 3px; font-size: 11.5px; line-height: 1.2; }
            .field-label i { color: #2563eb; margin-right: 4px; }
            
            .custom-input, .custom-select {
                width: 100%;
                border: 1px solid #cbd5e1 !important;
                border-radius: 6px;
                padding: 4px 10px;
                height: 34px;
                font-size: 12.5px;
                background-color: #fff;
                transition: all 0.2s;
            }
            .custom-input:focus, .custom-select:focus { border-color: #2563eb !important; outline: none; box-shadow: 0 0 0 2px rgba(37, 99, 235, 0.1); }
            
            /* Grouped Currency Input (Seamless Rs. + input) */
            .input-group-currency, .input-group {
                display: flex !important;
                flex-wrap: nowrap !important;
                align-items: stretch !important;
                width: 100% !important;
                position: relative !important;
            }
            .input-group-currency .currency-addon, .input-group > .input-group-text {
                display: inline-flex !important;
                align-items: center !important;
                justify-content: center !important;
                background: #f1f5f9 !important;
                color: #334155 !important;
                font-weight: 700 !important;
                font-size: 12px !important;
                padding: 0 10px !important;
                border: 1px solid #cbd5e1 !important;
                border-right: none !important;
                border-radius: 6px 0 0 6px !important;
                white-space: nowrap !important;
                user-select: none !important;
                height: 34px !important;
                flex-shrink: 0 !important;
                box-sizing: border-box !important;
            }
            .input-group-currency .custom-input, .input-group > .custom-input {
                flex: 1 1 auto !important;
                width: 1% !important;
                min-width: 0 !important;
                border-top-left-radius: 0 !important;
                border-bottom-left-radius: 0 !important;
                height: 34px !important;
                box-sizing: border-box !important;
            }
            .input-group-currency:focus-within .currency-addon, .input-group:focus-within > .input-group-text {
                border-color: #2563eb !important;
                color: #2563eb !important;
                background: #eff6ff !important;
            }
            .input-group-currency:focus-within .custom-input, .input-group:focus-within > .custom-input {
                border-color: #2563eb !important;
            }

            /* Action Buttons (+ and Gen) */
            .btn-plus-sm, .btn-plus-inline { 
                background: #2563eb; color: #fff; border: none; width: 32px; height: 34px; 
                border-radius: 0 6px 6px 0 !important; display: flex; align-items: center; justify-content: center; 
                cursor: pointer; font-size: 14px; font-weight: bold; flex-shrink: 0; transition: 0.2s; margin: 0 !important;
            }
            .btn-plus-sm:hover, .btn-plus-inline:hover { background: #1d4ed8; }
            
            .btn-gen { 
                background: #2563eb; color: #fff; border: none; padding: 0 12px; 
                border-radius: 0 6px 6px 0 !important; height: 34px; cursor: pointer; font-size: 11.5px;
                transition: 0.2s; font-weight: 600; flex-shrink: 0;
            }
            .btn-gen:hover { background: #1d4ed8; }
            
            /* Row Layout */
            .field-row { display: grid; grid-template-columns: repeat(4, 1fr); gap: 10px 14px; margin-bottom: 0; }
            
            /* Image Preview Area */
            .image-box { 
                width: 100%; height: 140px; background: #f8fafc; 
                border: 1px solid #e2e8f0; border-radius: 8px; 
                position: relative; overflow: hidden; display: flex; 
                align-items: center; justify-content: center; margin-bottom: 8px;
                box-shadow: inset 0 1px 2px rgba(0,0,0,0.02);
            }
            #preview { max-width: 90%; max-height: 90%; object-fit: contain; }
            .close-img { 
                position: absolute; top: 6px; right: 6px; background: rgba(15, 23, 42, 0.7); 
                color: #fff; width: 22px; height: 22px; border-radius: 50%; 
                display: flex; align-items: center; justify-content: center; cursor: pointer; border: none;
                transition: 0.2s; font-size: 12px;
            }
            .close-img:hover { background: #ef4444; }

            /* Select2 Customization */
            .select2-container { width: 100% !important; }
            .select2-container--default .select2-selection--multiple { border: 1px solid #cbd5e1 !important; min-height: 34px; border-radius: 6px; padding: 1px 5px; }
            .select2-container--default.select2-container--focus .select2-selection--multiple { border-color: #2563eb !important; }
            .select2-container--default .select2-selection--multiple { position: relative; padding-right: 25px; }
            .select2-container--default .select2-selection--multiple::after {
                content: "\f107"; font-family: "Line Awesome Free"; font-weight: 900;
                position: absolute; top: 50%; right: 8px; transform: translateY(-50%);
                color: #888; pointer-events: none; font-size: 11px;
            }
            .select2-container--default .select2-selection--multiple .select2-selection__choice {
                margin-top: 3px !important;
                padding: 1px 6px !important;
                font-size: 11px !important;
            }

            /* Checkboxes */
            .check-group { display: flex; flex-direction: column; gap: 10px; margin-top: 14px; }
            .check-row { display: flex; align-items: center; gap: 8px; font-size: 13px; color: #555; }
            .check-row input { width: 16px; height: 16px; cursor: pointer; }
            
            .btn-bom { 
                border: 1px solid #2563eb; color: #2563eb; background: #fff; 
                padding: 4px 16px; border-radius: 4px; font-size: 13px;
                transition: 0.2s; cursor: pointer; margin-left: 12px;
            }
            .btn-bom:hover:not(:disabled) { background: #2563eb; color: #fff; }
            .btn-bom:disabled { border-color: #ccc; color: #ccc; cursor: not-allowed; }
            
            .btn-save-main {
                background: #2563eb; color: #fff; border: none;
                border-radius: 6px; font-weight: 700; font-size: 13px; 
                cursor: pointer; transition: 0.2s; box-shadow: 0 2px 4px rgba(37, 99, 235, 0.2);
                display: flex; align-items: center; justify-content: center;
            }
            .btn-save-main:hover { background: #1d4ed8; }

            /* Mobile Responsiveness */
            @media (max-width: 1200px) {
                .field-row { grid-template-columns: repeat(2, 1fr); gap: 10px; }
            }

            @media (max-width: 768px) {
                .main-content-inner { padding: 12px; }
                .form-section { flex-direction: column; gap: 14px; }
                .image-col { width: 100%; flex-shrink: 1; }
                .image-box { height: 160px; }
                .fields-col { width: 100%; min-width: 100%; }
                .field-row { grid-template-columns: 1fr; gap: 10px; }
                .custom-packing-grid { grid-template-columns: 1fr !important; }
                .btn-save-main { width: 100%; height: 38px !important; }
                .check-row { flex-wrap: wrap; gap: 8px; }
                .btn-bom { margin-left: 0; width: 100%; margin-top: 5px; }
            }

            @media (max-width: 480px) {
                .main-content-inner { padding: 10px; }
                .field-label { font-size: 11.5px; margin-bottom: 2px; }
                .custom-input, .custom-select { font-size: 12px; height: 32px; }
                .btn-plus-inline, .btn-gen { height: 32px; width: 30px; }
            }
        </style>
        @endsection

        <div class="main-content">
            <div class="main-content-inner">
                <div class="d-flex justify-content-between align-items-center mb-2 border-bottom pb-2">
                    <h6 class="m-0 font-weight-bold" style="color: #1e293b; font-size: 15px;">Add New Product</h6>
                    <a href="{{ route('product') }}" class="btn btn-sm btn-outline-primary px-3 py-1" style="font-size: 12px;">
                        <i class="las la-arrow-left"></i> Back
                    </a>
                </div>

                @if (session('swal_error'))
                    <script>Swal.fire({ icon: 'error', title: 'Error', text: "{{ session('swal_error') }}" });</script>
                @endif

                <form id="productForm" action="{{ route('store-product') }}" method="POST" enctype="multipart/form-data" novalidate>
                    @csrf
                    <input type="hidden" name="phase" value="phase1">

                    <div class="form-section">
                        <!-- Left: Image Area -->
                        @php
                            $placeholderSvg = 'data:image/svg+xml;utf8,' . rawurlencode('<svg xmlns="http://www.w3.org/2000/svg" width="160" height="120" viewBox="0 0 160 120"><rect width="160" height="120" rx="8" fill="#f8fafc"/><g fill="none" stroke="#cbd5e1" stroke-width="2"><rect x="48" y="32" width="64" height="48" rx="6"/><circle cx="66" cy="48" r="5"/><path d="M52 74l18-16 14 12 10-8 14 12"/></g><text x="80" y="98" text-anchor="middle" font-family="sans-serif" font-size="11" fill="#94a3b8">No Image</text></svg>');
                        @endphp
                        <div class="image-col">
                            <div class="image-box">
                                <img id="preview" src="{{ $placeholderSvg }}" data-placeholder="{{ $placeholderSvg }}" alt="Product Image">
                                <button type="button" class="close-img" id="clearImageBtn" title="Remove Image">&times;</button>
                            </div>
                            <label class="field-label">Product Image</label>
                            <input type="file" id="imageInput" name="image" class="custom-input mb-2" accept="image/*">
                            <p class="small text-muted mb-2">📌 Drag and drop or click to upload</p>

                            <!-- Product Type (Side Option) -->
                            <div class="p-2 rounded mt-2" style="background: #f8fafc; border: 1px solid #e2e8f0;">
                                <label class="field-label mb-1 font-weight-bold" style="font-size: 11px; color: #1e293b;">
                                    <i class="fas fa-layer-group text-primary me-1"></i> Product Type
                                </label>
                                <div class="form-check mb-1">
                                    <input class="form-check-input product-type-radio" type="radio" name="has_variants" id="type_standard" value="0" checked style="cursor: pointer;">
                                    <label class="form-check-label text-secondary" for="type_standard" style="cursor: pointer; font-size: 11.5px; font-weight: 500;">
                                        Standard
                                    </label>
                                </div>
                                <div class="form-check mb-0">
                                    <input class="form-check-input product-type-radio" type="radio" name="has_variants" id="type_variant" value="1" style="cursor: pointer;">
                                    <label class="form-check-label text-primary" for="type_variant" style="cursor: pointer; font-size: 11.5px; font-weight: 600;">
                                        Variant
                                    </label>
                                </div>
                                <span id="product_type_hint" style="display: none;"></span>
                            </div>
                        </div>

                        <!-- Right: Fields Area -->
                        <div class="fields-col">
                            @php
                                $productSettings = $productSettings ?? \App\Models\ProductSetting::getSettings();
                                $row1_cols = 3 + ($productSettings->show_type ? 1 : 0);
                                $row2_cols = 3 + ($productSettings->show_brand ? 1 : 0);
                                $row3_cols = 1 + ($productSettings->show_item_name_urdu ? 1 : 0) + ($productSettings->show_model ? 1 : 0) + ($productSettings->show_hs_code ? 1 : 0);
                                $row4_cols = max(1, ($productSettings->show_tracking_type ? 1 : 0) + ($productSettings->show_color ? 1 : 0) + ($productSettings->show_packaging_type ? 1 : 0));
                            @endphp

                            <!-- Row 1: Branch, Category, SubCategory, Type -->
                            <div class="field-row" style="grid-template-columns: repeat({{ $row1_cols }}, 1fr);">
                                <div class="field-group">
                                    <label class="field-label">🏢 Branch</label>
                                    @if($isSuperAdmin)
                                        <select name="branch_id" class="custom-select" required>
                                            <option value="">-- Select Branch --</option>
                                            @foreach($branches as $branch)
                                                <option value="{{ $branch->id }}">{{ $branch->name }}</option>
                                            @endforeach
                                        </select>
                                    @else
                                        <input type="text" class="custom-input bg-light" value="{{ $branches->first()?->name ?? 'Default Branch' }}" readonly>
                                        <input type="hidden" name="branch_id" value="{{ $user->branch_id ?? 1 }}">
                                    @endif
                                    <p class="text-danger mt-1 mb-0" style="font-size: 10.5px; line-height: 1.2;">📌 Select the branch this product belongs to</p>
                                </div>

                                <div class="field-group">
                                    <label class="field-label">Category</label>
                                    <div class="d-flex align-items-center">
                                        <select id="category-dropdown" name="category_id" class="custom-select" style="border-radius: 4px 0 0 4px !important;" required>
                                            <option value="">Select Category</option>
                                            @foreach ($categories as $cat)
                                                <option value="{{ $cat->id }}">{{ $cat->name }}</option>
                                            @endforeach
                                        </select>
                                        <button type="button" class="btn-plus-inline" data-toggle="modal" data-target="#categoryModal" title="Add Category">+</button>
                                    </div>
                                </div>

                                <div class="field-group">
                                    <label class="field-label">Sub Category</label>
                                    <div class="d-flex align-items-center">
                                        <select id="subcategory-dropdown" name="sub_category_id" class="custom-select" style="border-radius: 4px 0 0 4px !important;" required>
                                            <option value="">Select Sub category</option>
                                        </select>
                                        <button type="button" class="btn-plus-inline" data-toggle="modal" data-target="#subcategoryModal" title="Add Sub Category">+</button>
                                    </div>
                                </div>

                                @if($productSettings->show_type)
                                <div class="field-group">
                                    <label class="field-label">Type</label>
                                    <div class="d-flex align-items-center">
                                        <select name="type_id" class="custom-select" style="border-radius: 4px 0 0 4px !important;">
                                            <option value="">Select Type</option>
                                            @foreach ($types as $type)
                                                <option value="{{ $type->id }}">{{ $type->name }}</option>
                                            @endforeach
                                        </select>
                                        <button type="button" class="btn-plus-inline" data-toggle="modal" data-target="#typeModal" title="Add Type">+</button>
                                    </div>
                                </div>
                                @endif
                            </div>

                            <!-- Row 2: Brand, Item Code, Unit, Product Tracking Nature -->
                            <!-- Row 2: Brand, Item Code, Barcode / SKU, Product Tracking Nature -->
                            <div class="field-row mt-2" style="grid-template-columns: repeat(auto-fit, minmax(180px, 1fr));">
                                @if($productSettings->show_brand)
                                <div class="field-group">
                                    <label class="field-label">Brand</label>
                                    <div class="d-flex align-items-center">
                                        <select name="brand_id" class="custom-select" style="border-radius: 4px 0 0 4px !important;">
                                            <option value="">Select One</option>
                                            @foreach ($brands as $brand)
                                                <option value="{{ $brand->id }}">{{ $brand->name }}</option>
                                            @endforeach
                                        </select>
                                        <button type="button" class="btn-plus-inline" data-toggle="modal" data-target="#brandcategoryModal" title="Add Brand">+</button>
                                    </div>
                                </div>
                                @endif

                                <div class="field-group">
                                    <label class="field-label">🏷️ Item Code</label>
                                    <input type="text" id="item_code" name="item_code" class="custom-input fw-bold text-primary" value="{{ $nextItemCode ?? '' }}" placeholder="Item Code (e.g. ITEM-0001)">
                                </div>

                                <div class="field-group" id="top_barcode_group">
                                    <label class="field-label">Barcode / SKU</label>
                                    <div class="d-flex align-items-center">
                                        <input type="text" id="barcodeInput" name="barcode_path" class="custom-input" value="{{ $nextBarcode ?? '' }}" placeholder="Barcode / SKU" style="border-radius: 4px 0 0 4px !important;">
                                        <button class="btn-gen" type="button" id="generateBarcodeBtn" title="Generate Custom SKU">Gen</button>
                                    </div>
                                </div>

                                @if($productSettings->show_tracking_type)
                                <div class="field-group" id="tracking_type_group">
                                    <label class="field-label">Product Tracking Nature</label>
                                    <select name="tracking_type" id="tracking_type" class="custom-select">
                                        <option value="standard" {{ old('tracking_type', 'standard') == 'standard' ? 'selected' : '' }}>Standard</option>
                                        <option value="serial" {{ old('tracking_type', 'serial') == 'serial' ? 'selected' : '' }}>Serial</option>
                                    </select>
                                </div>
                                @else
                                <input type="hidden" name="tracking_type" id="tracking_type" value="standard">
                                @endif
                            </div>

                            <!-- Row 3: Item Description, Item Name (Urdu), Model, HS Code -->
                            <div class="field-row mt-2" style="grid-template-columns: repeat({{ $row3_cols }}, 1fr);">
                                <div class="field-group">
                                    <label class="field-label">Item Description (English)</label>
                                    <input type="text" id="product_name" name="product_name" class="custom-input" placeholder="Product Name" required>
                                </div>

                                @if($productSettings->show_item_name_urdu)
                                <div class="field-group">
                                    <label class="field-label">Item Name (Urdu) / <span class="urdu-label">اردو نام</span></label>
                                    <input type="text" id="item_name_urdu" name="item_name_urdu" class="custom-input urdu-input" placeholder="مثلاً: سولر سسٹم 2 کلو واٹ">
                                </div>
                                @endif

                                @if($productSettings->show_model)
                                <div class="field-group">
                                    <label class="field-label">Model</label>
                                    <input type="text" id="model" name="model" class="custom-input" placeholder="Model No.">
                                </div>
                                @endif

                                @if($productSettings->show_hs_code)
                                <div class="field-group">
                                    <label class="field-label">HS Code <span class="text-muted fw-normal" style="font-size: 11px;">(Optional)</span></label>
                                    <input type="text" id="hs_code" name="hs_code" class="custom-input" placeholder="HS Code (Optional)">
                                </div>
                                @endif
                            </div>

                            <!-- Row 4: Color, Packaging Type & Unit -->
                            <div class="field-row mt-2 align-items-end" id="single_color_row" style="grid-template-columns: repeat(auto-fit, minmax(180px, 1fr));">
                                @if($productSettings->show_color)
                                <div class="field-group mb-0" id="single_color_group">
                                    <label class="field-label">Color</label>
                                    <select name="color[]" id="color-select" class="custom-select" multiple="multiple">
                                        <option value="Black">Black</option>
                                        <option value="White">White</option>
                                        <option value="Red">Red</option>
                                        <option value="Blue">Blue</option>
                                        <option value="Silver">Silver</option>
                                        <option value="Golden">Golden</option>
                                    </select>
                                </div>
                                @endif

                                <div class="field-group mb-0">
                                    <label class="field-label">Packaging Type</label>
                                    <select name="packing_type" id="packing_type" class="custom-select">
                                        <option value="Standard" {{ old('packing_type', 'Standard') == 'Standard' ? 'selected' : '' }}>Standard</option>
                                        <option value="Customize" {{ old('packing_type') == 'Customize' ? 'selected' : '' }}>Customize</option>
                                    </select>
                                </div>

                                @php
                                    $pieceUnit = $units->first(function($u) {
                                        $n = strtolower(trim($u->name));
                                        return in_array($n, ['piece', 'pieces', 'pcs', 'pc']);
                                    }) ?? $units->first();
                                @endphp
                                <div class="field-group mb-0">
                                    <label class="field-label">Unit</label>
                                    <div id="unit_standard_wrap">
                                        <input type="text" id="unit_standard_display" class="custom-input bg-light" value="{{ $pieceUnit->name ?? 'Piece' }}" readonly>
                                        <input type="hidden" name="unit" id="unit_hidden_standard" value="{{ $pieceUnit->id ?? '' }}">
                                    </div>
                                    <div id="unit_customize_wrap" class="d-flex align-items-center" style="display: none !important;">
                                        <select id="unit_select" name="unit" class="custom-select" style="border-radius: 4px 0 0 4px !important;" disabled>
                                            <option value="">Select Unit</option>
                                            @foreach ($units as $u)
                                                <option value="{{ $u->id }}" {{ old('unit') == $u->id ? 'selected' : '' }}>{{ $u->name }}</option>
                                            @endforeach
                                        </select>
                                        <button type="button" class="btn-plus-inline" data-toggle="modal" data-target="#unitModal" title="Add Unit">+</button>
                                    </div>
                                </div>
                            </div>

                            <!-- Customize Packing Row (Shown when Packaging Type = Customize) -->
                            <div id="customize_packing_row" class="field-row mt-2" style="display: none; grid-template-columns: repeat(3, 1fr);">
                                <div class="field-group mb-0">
                                    <label class="field-label">Pack Qty</label>
                                    <input type="number" step="0.01" min="0" id="pack_qty" name="packing_qty" class="custom-input" placeholder="" value="{{ old('packing_qty') }}">
                                </div>
                                <div class="field-group mb-0">
                                    <label class="field-label">Unit/Pack</label>
                                    <input type="number" step="0.01" min="0" id="piece_per_pack" name="piece_per_pack" class="custom-input" placeholder="" value="{{ old('piece_per_pack') }}">
                                </div>
                                <div class="field-group mb-0">
                                    <label class="field-label">Loose Pcs</label>
                                    <input type="number" step="0.01" min="0" id="loose_piece" name="loose_piece" class="custom-input" placeholder="" value="{{ old('loose_piece') }}">
                                </div>
                            </div>

                            <!-- Row 5: Pricing (Admin Only) -->
                            <div class="field-row mt-2 align-items-end" style="grid-template-columns: repeat(2, 1fr);">
                                <div class="field-group mb-0">
                                    <label class="field-label">
                                        Wholesale Price (PKR)
                                        @if(!($canManagePrices ?? false))
                                            <span class="badge bg-warning text-dark ms-1" style="font-size: 10px;">Admin Only</span>
                                        @endif
                                    </label>
                                    <input type="number" step="0.01" min="0" name="wholesale_price" id="wholesale_price"
                                        class="custom-input {{ !($canManagePrices ?? false) ? 'bg-light' : '' }}"
                                        value="{{ old('wholesale_price', 0) }}"
                                        placeholder="0.00"
                                        {{ !($canManagePrices ?? false) ? 'readonly' : '' }}>
                                </div>
                                <div class="field-group mb-0">
                                    <label class="field-label">
                                        Retail Price (PKR)
                                        @if(!($canManagePrices ?? false))
                                            <span class="badge bg-warning text-dark ms-1" style="font-size: 10px;">Admin Only</span>
                                        @endif
                                    </label>
                                    <input type="number" step="0.01" min="0" name="price" id="retail_price"
                                        class="custom-input {{ !($canManagePrices ?? false) ? 'bg-light' : '' }}"
                                        value="{{ old('price', 0) }}"
                                        placeholder="0.00"
                                        {{ !($canManagePrices ?? false) ? 'readonly' : '' }}>
                                </div>
                            </div>

                            <!-- Variants Configuration Section (Shown when Variant Product is chosen - ON TOP) -->
                            <div id="variants_section" class="mt-2 mb-2 p-3 rounded" style="display: none; background: #ffffff; border: 1px solid #cbd5e1; box-shadow: 0 1px 4px rgba(0,0,0,0.04);">
                                <div class="d-flex justify-content-between align-items-center mb-2 pb-2 border-bottom">
                                    <div>
                                        <h6 class="m-0 fw-bold text-dark" style="font-size: 13px;">
                                            <i class="fas fa-palette text-primary me-1"></i> Product Color Variants
                                        </h6>
                                        <small class="text-muted" style="font-size: 11px;">Select colors directly in the table below. Each color has its own SKU and Barcode.</small>
                                    </div>
                                    <button type="button" class="btn btn-sm btn-outline-primary" id="btn_add_variant_row" style="font-size: 11px; padding: 3px 12px; font-weight: 600;">
                                        <i class="fas fa-plus"></i> Add Color
                                    </button>
                                </div>

                                <div class="table-responsive">
                                    <table class="table table-bordered table-sm mb-0" id="variants_table" style="font-size: 12px;">
                                        <thead class="bg-light text-secondary">
                                            <tr>
                                                <th style="width: 35px;" class="text-center">#</th>
                                                <th>VARIANT NAME</th>
                                                <th style="width: 170px;">COLOR</th>
                                                <th style="width: 170px;">BARCODE</th>
                                                <th style="width: 120px;">WHOLESALE</th>
                                                <th style="width: 120px;">RETAIL</th>
                                                <th style="width: 45px;" class="text-center">DEL</th>
                                            </tr>
                                        </thead>
                                        <tbody id="variants_tbody">
                                            <!-- Dynamically populated -->
                                        </tbody>
                                    </table>
                                </div>
                            </div>

                            <!-- Save Button Row (Always at the very BOTTOM) -->
                            <div class="mt-3" id="save_btn_wrapper">
                                <button type="submit" class="btn-save-main w-100" style="height: 42px; padding: 0; line-height: 42px; font-size: 14px;">
                                    <i class="fas fa-save me-2"></i> SAVE PRODUCT
                                </button>
                            </div>

                            {{-- Commented out Part / Assembly checkboxes as requested --}}
                            {{-- 
                            <div class="check-group mt-4">
                                <div class="check-row">
                                    <input type="checkbox" id="isPart" name="is_part" value="1">
                                    <label for="isPart" class="m-0">This is a Part (not a full product)</label>
                                </div>
                                <div class="check-row">
                                    <input type="checkbox" id="isAssembled" name="is_assembled" value="1">
                                    <label for="isAssembled" class="m-0">This product is assembled from parts?</label>
                                </div>
                            </div>
                            --}}
                            <input type="hidden" name="is_part" value="0">
                            <input type="hidden" name="is_assembled" value="0">
                        </div>
                    </div>
                </form>
            </div>
        </div>

        <!-- Modals (Inline as per original structure) -->
        <div id="categoryModal" class="modal fade" tabindex="-1" role="dialog">
            <div class="modal-dialog" role="document">
                <div class="modal-content">
                    <div class="modal-header">
                        <h5 class="modal-title">Add Category</h5>
                        <button type="button" class="close" data-dismiss="modal">&times;</button>
                    </div>
                    <form action="{{ route('store.category') }}" method="POST">
                        @csrf
                        <div class="modal-body">
                            <input type="hidden" name="page" value="product_page">
                            <div class="form-group"><label>Name</label><input type="text" name="name" class="form-control" required></div>
                        </div>
                        <div class="modal-footer"><button type="submit" class="btn btn-primary w-100">Submit</button></div>
                    </form>
                </div>
            </div>
        </div>

        <div id="subcategoryModal" class="modal fade" tabindex="-1" role="dialog">
            <div class="modal-dialog" role="document">
                <div class="modal-content">
                    <div class="modal-header">
                        <h5 class="modal-title">Add Subcategory</h5>
                        <button type="button" class="close" data-dismiss="modal">&times;</button>
                    </div>
                    <form action="{{ route('store.subcategory') }}" method="POST">
                        @csrf
                        <div class="modal-body">
                            <input type="hidden" name="page" value="product_page">
                            <div class="form-group">
                                <label>Category</label>
                                <select name="category_id" class="form-control">
                                    @foreach ($categories as $item) <option value="{{ $item->id }}">{{ $item->name }}</option> @endforeach
                                </select>
                            </div>
                            <div class="form-group"><label>Sub-Category Name</label><input type="text" name="name" class="form-control" required></div>
                        </div>
                        <div class="modal-footer"><button type="submit" class="btn btn-primary w-100">Submit</button></div>
                    </form>
                </div>
            </div>
        </div>

        <div id="typeModal" class="modal fade" tabindex="-1" role="dialog">
            <div class="modal-dialog" role="document">
                <div class="modal-content">
                    <div class="modal-header">
                        <h5 class="modal-title">Add Type</h5>
                        <button type="button" class="close" data-dismiss="modal">&times;</button>
                    </div>
                    <form action="{{ route('store.type') }}" method="POST">
                        @csrf
                        <div class="modal-body">
                            <input type="hidden" name="page" value="product_page">
                            <div class="form-group"><label>Type Name</label><input type="text" name="name" class="form-control" required></div>
                        </div>
                        <div class="modal-footer"><button type="submit" class="btn btn-primary w-100">Submit</button></div>
                    </form>
                </div>
            </div>
        </div>

        <div id="brandcategoryModal" class="modal fade" tabindex="-1" role="dialog">
            <div class="modal-dialog" role="document">
                <div class="modal-content">
                    <div class="modal-header">
                        <h5 class="modal-title">Add Brand</h5>
                        <button type="button" class="close" data-dismiss="modal">&times;</button>
                    </div>
                    <form action="{{ route('store.Brand') }}" method="POST">
                        @csrf
                        <div class="modal-body">
                            <input type="hidden" name="page" value="product_page">
                            <div class="form-group"><label>Name</label><input type="text" name="name" class="form-control" required></div>
                        </div>
                        <div class="modal-footer"><button type="submit" class="btn btn-primary w-100">Submit</button></div>
                    </form>
                </div>
            </div>
        </div>

        <div id="unitModal" class="modal fade" tabindex="-1">
            <div class="modal-dialog">
                <div class="modal-content">
                    <div class="modal-header">
                        <h5 class="modal-title">Add Unit</h5>
                        <button type="button" class="close" data-dismiss="modal">&times;</button>
                    </div>
                    <form action="{{ route('store.Unit') }}" method="POST">
                        @csrf
                        <div class="modal-body">
                            <input type="hidden" name="page" value="product_page">
                            <div class="form-group"><label>Unit Name</label><input type="text" name="name" class="form-control" required></div>
                        </div>
                        <div class="modal-footer"><button type="submit" class="btn btn-primary w-100">Submit</button></div>
                    </form>
                </div>
            </div>
        </div>

        <!-- BOM Modal -->
        <div class="modal fade" id="partsModal" tabindex="-1" role="dialog">
            <div class="modal-dialog modal-xl" role="document">
                <div class="modal-content">
                    <div class="modal-header">
                        <h5 class="modal-title"><i class="las la-cubes"></i> Define Parts (BOM)</h5>
                        <button type="button" class="close" data-dismiss="modal">&times;</button>
                    </div>
                    <div class="modal-body">
                        <div class="table-responsive">
                            <table class="table table-bordered table-sm">
                                <thead class="table-light">
                                    <tr>
                                        <th>Part</th>
                                        <th>Required / Unit</th>
                                        <th>Available</th>
                                        <th>Needed</th>
                                        <th>Shortage</th>
                                        <th>Action</th>
                                    </tr>
                                </thead>
                                <tbody id="bomRows"></tbody>
                            </table>
                        </div>
                        <button type="button" class="btn btn-outline-primary btn-sm" id="addBomRow">Add Part</button>
                    </div>
                    <div class="modal-footer">
                        <button class="btn btn-secondary" data-dismiss="modal">Cancel</button>
                        <button class="btn btn-primary" id="saveBom">Save Parts</button>
                    </div>
                </div>
            </div>
        </div>

        @section('js')
        <script>
            // 1. Image Preview
            const imageInput = document.getElementById('imageInput');
            const preview = document.getElementById('preview');
            const clearBtn = document.getElementById('clearImageBtn');
            const placeholder = preview ? preview.dataset.placeholder : '';

            if(imageInput) {
                imageInput.onchange = function() {
                    const [file] = imageInput.files;
                    if (file) {
                        if (file.size > 5 * 1024 * 1024) {
                            Swal.fire({ icon: 'warning', title: 'File Too Large', text: 'Please select an image smaller than 5MB.' });
                            imageInput.value = '';
                            return;
                        }
                        const reader = new FileReader();
                        reader.onload = e => { preview.src = e.target.result; };
                        reader.readAsDataURL(file);
                    }
                };
            }
            if(clearBtn) {
                clearBtn.onclick = function() {
                    imageInput.value = '';
                    preview.src = placeholder;
                };
            }

            // 2. SKU / Barcode Gen
            $('#generateBarcodeBtn').on('click', function() {
                const nextBarcode = "{{ $nextBarcode ?? '' }}";
                if(nextBarcode) {
                    $('#barcodeInput').val(nextBarcode);
                } else {
                    const rand = Math.floor(1000000 + Math.random() * 9000000);
                    $('#barcodeInput').val(`100${rand}`);
                }
            });

            // 3. Category Sync
            $('#category-dropdown').on('change', function () {
                const categoryId = $(this).val();
                const $sub = $('#subcategory-dropdown');
                if (categoryId) {
                    $.ajax({
                        url: "/get-subcategories/" + categoryId,
                        type: 'GET',
                        success: function (data) {
                            $sub.empty().append('<option selected disabled>Select Sub category</option>');
                            $.each(data, function (_, v) { $sub.append(`<option value="${v.id}">${v.name}</option>`); });
                        }
                    });
                } else {
                    $sub.empty().append('<option value="">Select Sub category</option>');
                }
            });

            // 3b. Packaging Type Toggle (Standard vs Customize)
            function handlePackagingTypeChange() {
                var pType = $('#packing_type').val();
                if (pType === 'Customize') {
                    $('#unit_standard_wrap').hide();
                    $('#unit_hidden_standard').prop('disabled', true);
                    $('#unit_customize_wrap').attr('style', 'display: flex !important;');
                    $('#unit_select').prop('disabled', false);
                    $('#customize_packing_row').slideDown(200);
                } else {
                    $('#unit_customize_wrap').attr('style', 'display: none !important;');
                    $('#unit_select').prop('disabled', true);
                    $('#unit_standard_wrap').show();
                    $('#unit_hidden_standard').prop('disabled', false);
                    $('#customize_packing_row').slideUp(150);
                }
            }

            $('#packing_type').on('change', handlePackagingTypeChange);
            handlePackagingTypeChange();

            // 4. Initialize Select2 & Variant Engine
            $(document).ready(function () {
                $('#color-select').select2({
                    tags: true,
                    placeholder: "Select or type color(s)",
                    allowClear: true,
                    width: '100%'
                });
                $('[data-toggle="tooltip"]').tooltip();

                // Toggle Variant Structure
                function handleProductTypeToggle(isInitial) {
                    const isVariant = $('#type_variant').is(':checked');
                    if (isVariant) {
                        $('#single_color_group').hide();
                        $('#top_barcode_group').hide();
                        $('#variants_section').find('input, select').prop('disabled', false);
                        if (isInitial) {
                            $('#variants_section').show();
                        } else {
                            $('#variants_section').slideDown(200);
                        }
                        $('#product_type_hint').text('Variant Product: Each color has its own Barcode & Stock');
                        if ($('#variants_tbody tr').length === 0) {
                            addVariantRow('', '', '', '');
                        }
                    } else {
                        $('#single_color_group').show();
                        $('#top_barcode_group').show();
                        $('#variants_section').find('input, select').prop('disabled', true);
                        if (isInitial) {
                            $('#variants_section').hide();
                        } else {
                            $('#variants_section').slideUp(200);
                        }
                        $('#product_type_hint').text('Standard simple item without individual color stocks');
                    }
                }

                // Remember Product Type (Default Standard, but persist user change until changed again)
                const serverOld = "{{ old('has_variants', '') }}";
                if (serverOld === '1') {
                    $('#type_variant').prop('checked', true);
                } else if (serverOld === '0') {
                    $('#type_standard').prop('checked', true);
                } else {
                    const savedType = localStorage.getItem('last_product_structure_type');
                    if (savedType === 'variant') {
                        $('#type_variant').prop('checked', true);
                    } else if (savedType === 'standard') {
                        $('#type_standard').prop('checked', true);
                    } else {
                        // By default: Standard
                        $('#type_standard').prop('checked', true);
                    }
                }

                $('.product-type-radio').on('change', function() {
                    const isVar = $('#type_variant').is(':checked');
                    localStorage.setItem('last_product_structure_type', isVar ? 'variant' : 'standard');
                    handleProductTypeToggle(false);
                });
                handleProductTypeToggle(true);

                // Sync Item Description (English) -> Variant Name (unless user manually customized that row)
                $('#product_name').on('input change', function() {
                    const currentProductName = $(this).val().trim();
                    $('#variants_tbody tr').each(function() {
                        const $nameInput = $(this).find('.variant-name-input');
                        if (!$nameInput.data('custom-edited')) {
                            $nameInput.val(currentProductName);
                        }
                    });
                });

                // Sync when item code or barcode changes
                $('#item_code, #barcodeInput').on('input change', function() {
                    if ($('#type_variant').is(':checked')) {
                        updateVariantCodesAndBarcodes();
                    }
                });

                // Add manual variant row
                $('#btn_add_variant_row').on('click', function() {
                    addVariantRow('', '', '', '');
                });

                // Delete variant row
                $(document).on('click', '.btn-del-variant', function() {
                    if ($('#variants_tbody tr').length > 1) {
                        $(this).closest('tr').remove();
                        reindexVariantRows();
                    } else {
                        // Clear the only remaining row
                        const tr = $(this).closest('tr');
                        const baseProductName = $('#product_name').val() ? $('#product_name').val().trim() : '';
                        tr.find('.variant-name-input').val(baseProductName).removeData('custom-edited');
                        tr.find('.variant-color-input').val('');
                        tr.find('.variant-code-input').val($('#item_code').val() || 'ITEM-0001');
                    }
                });
            });

            const PREDEFINED_COLORS = [
                'Black', 'White', 'Red', 'Blue', 'Silver', 'Golden',
                'Grey', 'Brown', 'Green', 'Yellow', 'Orange', 'Purple',
                'Maroon', 'Pink'
            ];

            function generateColorCode(color) {
                if (!color) return 'VAR';
                const clean = color.replace(/[^a-zA-Z0-9]/g, '').toUpperCase();
                return clean.length >= 3 ? clean.substring(0, 3) : clean.padEnd(3, 'X');
            }

            function updateVariantCodesAndBarcodes() {
                const baseItemCode = $('#item_code').val() || 'ITEM';
                const baseBarcode = $('#barcodeInput').val() || '1000';

                $('#variants_tbody tr').each(function(idx) {
                    const col = $(this).find('.variant-color-input').val();
                    const $codeInput = $(this).find('.variant-code-input');
                    const $barInput = $(this).find('.variant-barcode-input');

                    if (!$codeInput.data('custom-edited') && col) {
                        $codeInput.val(baseItemCode + '-' + generateColorCode(col));
                    }
                    if (!$barInput.data('custom-edited')) {
                        $barInput.val(baseBarcode + '-' + (idx + 1));
                    }
                });
            }

            function addVariantRow(color, code, barcode, variantName) {
                const rowIdx = $('#variants_tbody tr').length;
                const baseItemCode = $('#item_code').val() || 'ITEM';
                const baseBarcode = $('#barcodeInput').val() || '1000';
                const baseProductName = $('#product_name').val() ? $('#product_name').val().trim() : '';

                const finalCode = code || (color ? (baseItemCode + '-' + generateColorCode(color)) : (baseItemCode + '-VAR' + (rowIdx + 1)));
                const finalBarcode = barcode || (baseBarcode + '-' + (rowIdx + 1));
                const finalVariantName = (typeof variantName !== 'undefined' && variantName !== '') ? variantName : baseProductName;

                const canManagePrices = {{ ($canManagePrices ?? false) ? 'true' : 'false' }};
                const priceReadonly = canManagePrices ? '' : 'readonly';
                const defWholesale = $('#wholesale_price').val() || 0;
                const defRetail = $('#retail_price').val() || 0;

                const tr = $(`
                    <tr class="variant-row" data-idx="${rowIdx}">
                        <td class="text-center align-middle font-weight-bold text-muted variant-row-num" style="font-size: 11px;">${rowIdx + 1}</td>
                        <td style="vertical-align: middle;">
                            <input type="text" name="variants[${rowIdx}][variant_name]" class="custom-input variant-name-input fw-bold text-dark" value="${finalVariantName}" placeholder="e.g. ${baseProductName || 'Variant Name'}" style="height: 33px; font-size: 12.5px;">
                            <input type="hidden" name="variants[${rowIdx}][variant_code]" class="variant-code-input" value="${finalCode}">
                        </td>
                        <td style="vertical-align: middle;">
                            <input type="text" name="variants[${rowIdx}][color]" class="custom-input variant-color-input fw-bold text-dark" value="${color || ''}" placeholder="Type color (e.g. Black, Red)..." style="height: 33px; font-size: 12.5px;">
                        </td>
                        <td style="vertical-align: middle;">
                            <input type="text" name="variants[${rowIdx}][barcode]" class="custom-input variant-barcode-input" value="${finalBarcode}" placeholder="Barcode" style="height: 33px; font-size: 12.5px;">
                        </td>
                        <td style="vertical-align: middle;">
                            <input type="number" step="0.01" min="0" name="variants[${rowIdx}][wholesale_price]" class="custom-input variant-wholesale-input" value="${defWholesale}" placeholder="0.00" style="height: 33px; font-size: 12.5px;" ${priceReadonly}>
                        </td>
                        <td style="vertical-align: middle;">
                            <input type="number" step="0.01" min="0" name="variants[${rowIdx}][retail_price]" class="custom-input variant-retail-input" value="${defRetail}" placeholder="0.00" style="height: 33px; font-size: 12.5px;" ${priceReadonly}>
                        </td>
                        <td class="text-center align-middle" style="vertical-align: middle;">
                            <button type="button" class="btn btn-sm btn-outline-danger btn-del-variant p-0" style="width: 26px; height: 26px; line-height: 24px; border-radius: 4px;" title="Remove variant">&times;</button>
                        </td>
                    </tr>
                `);

                // Mark customized if user manually edits variant name
                tr.find('.variant-name-input').on('input change', function() {
                    $(this).data('custom-edited', true);
                });

                // Update variant code on color typing
                tr.find('.variant-color-input').on('input change', function() {
                    const colVal = $(this).val().trim();
                    const $codeInput = tr.find('.variant-code-input');
                    if (!$codeInput.data('custom-edited') && colVal) {
                        const curBase = $('#item_code').val() || 'ITEM';
                        $codeInput.val(curBase + '-' + generateColorCode(colVal));
                    }
                });

                tr.find('.variant-code-input, .variant-barcode-input').on('change', function() {
                    $(this).data('custom-edited', true);
                });

                $('#variants_tbody').append(tr);
            }

            function reindexVariantRows() {
                const baseBarcode = $('#barcodeInput').val() || '1000';
                $('#variants_tbody tr').each(function(idx) {
                    $(this).attr('data-idx', idx);
                    $(this).find('.variant-row-num').text(idx + 1);
                    $(this).find('input').each(function() {
                        const name = $(this).attr('name');
                        if (name) {
                            $(this).attr('name', name.replace(/variants\[\d+\]/, `variants[${idx}]`));
                        }
                    });
                    const $barInput = $(this).find('.variant-barcode-input');
                    if (!$barInput.data('custom-edited') && !$barInput.val()) {
                        $barInput.val(baseBarcode + '-' + (idx + 1));
                    }
                });
            }

            // 5. BOM (Bill of Materials) Logic
            let bomItems = [];
            const num = n => isNaN(parseFloat(n)) ? 0 : parseFloat(n);

            $('#isAssembled').on('change', function() {
                $('#openPartsModal').prop('disabled', !this.checked);
                if(!this.checked) { bomItems = []; $('#bom_json').val('[]'); $('#bomBadge').addClass('d-none'); }
            });

            $('#openPartsModal').on('click', function () {
                renderBomTable();
                $('#partsModal').modal('show');
            });

            function renderBomTable() {
                const $tb = $('#bomRows');
                $tb.empty();
                if (!bomItems.length) {
                    bomItems.push({part_id: null, code: '', name: '', unit: '', required_per_unit: 1, available_qty: 0, needed_for_row: 0, shortage: 0});
                }
                bomItems.forEach((it, idx) => {
                    const tr = $(`
                        <tr data-index="${idx}">
                          <td><select class="form-control form-control-sm part-select" style="width:100%"></select></td>
                          <td><input type="number" step="0.01" class="form-control form-control-sm req-per-unit" value="${num(it.required_per_unit)}" min="0"></td>
                          <td><input type="number" class="form-control form-control-sm available" value="${num(it.available_qty)}" readonly></td>
                          <td><input type="number" class="form-control form-control-sm needed" value="${num(it.needed_for_row)}" readonly></td>
                          <td><input type="number" class="form-control form-control-sm shortage" value="${num(it.shortage)}" readonly></td>
                          <td><button type="button" class="btn btn-sm btn-outline-danger del-bom-row">X</button></td>
                        </tr>`);
                    $tb.append(tr);
                    initPartSelect2(tr.find('.part-select'), it.part_id ? {id: it.part_id, text: it.name + ' - ' + it.code} : null);
                    recalcRow(tr);
                });
            }

            $('#addBomRow').on('click', function() {
                bomItems.push({part_id: null, code: '', name: '', unit: '', required_per_unit: 1, available_qty: 0, needed_for_row: 0, shortage: 0});
                renderBomTable();
            });

            $(document).on('click', '.del-bom-row', function() {
                const idx = $(this).closest('tr').data('index');
                bomItems.splice(idx, 1);
                renderBomTable();
            });

            function initPartSelect2($el, presetOption = null) {
                $el.select2({
                    placeholder: 'Search part...', width: '100%', dropdownParent: $('#partsModal'),
                    ajax: {
                        delay: 200, url: "{{ route('search-part-name') }}", dataType: 'json',
                        data: params => ({ q: params.term || '' }),
                        processResults: data => ({
                            results: (data || []).map(p => ({
                                id: p.id, text: p.item_name + ' - ' + p.item_code, code: p.item_code, name: p.item_name, unit: p.unit ?? '', available_qty: Number(p.available_qty || 0)
                            }))
                        }), cache: true
                    }
                });
                if (presetOption) $el.append(new Option(presetOption.text, presetOption.id, true, true)).trigger('change');
                $el.on('select2:select', function (e) {
                    const d = e.params.data;
                    const $tr = $(this).closest('tr');
                    const idx = $tr.data('index');
                    bomItems[idx] = { ...bomItems[idx], part_id: d.id, code: d.code, name: d.name, unit: d.unit, available_qty: Number(d.available_qty || 0) };
                    $tr.find('.available').val(bomItems[idx].available_qty);
                    recalcRow($tr);
                });
            }

            $(document).on('input', '.req-per-unit', function () {
                const $tr = $(this).closest('tr');
                const idx = $tr.data('index');
                bomItems[idx].required_per_unit = num($(this).val());
                recalcRow($tr);
            });

            function recalcRow($tr) {
                const idx = $tr.data('index');
                const rpu = num($tr.find('.req-per-unit').val());
                const avail = num($tr.find('.available').val());
                const needed = Math.max(0, rpu);
                const shortage = Math.max(0, needed - avail);
                $tr.find('.needed').val(needed);
                $tr.find('.shortage').val(shortage);
                bomItems[idx].needed_for_row = needed;
                bomItems[idx].shortage = shortage;
            }

            $('#saveBom').on('click', function () {
                const cleaned = bomItems.filter(x => x.part_id);
                $('#bom_json').val(JSON.stringify(cleaned));
                if (cleaned.length) $('#bomBadge').removeClass('d-none').text(cleaned.length + ' parts');
                else $('#bomBadge').addClass('d-none').text('0 parts');
                $('#partsModal').modal('hide');
            });

            // 6. Form Submission Validation
            $('#productForm').on('submit', function (e) {
                e.preventDefault();
                const name = $('#product_name').val() ? $('#product_name').val().trim() : '';
                const cat = $('#category-dropdown').val();
                const model = $('#model').val() ? $('#model').val().trim() : '';
                const hsCode = $('#hs_code').val() ? $('#hs_code').val().trim() : '';
                const isCustomizePack = $('#packing_type').val() === 'Customize';
                const unit = isCustomizePack ? $('#unit_select').val() : $('#unit_hidden_standard').val();
                if (!name || !cat) {
                    Swal.fire({ icon: 'warning', title: 'Missing Info', text: 'Product name and category are required.' });
                    return false;
                }
                if (!model) {
                    Swal.fire({ icon: 'warning', title: 'Missing Model', text: 'Product cannot be stored without Model.' });
                    return false;
                }
                if (!unit) {
                    Swal.fire({ icon: 'warning', title: 'Missing Unit', text: 'Please select product unit.' });
                    return false;
                }

                if ($('#type_variant').is(':checked')) {
                    $('#variants_section').find('input, select').prop('disabled', false);
                    const rows = $('#variants_tbody tr.variant-row');
                    if (rows.length === 0) {
                        Swal.fire({ icon: 'warning', title: 'Missing Variants', text: 'Please add at least one color variant.' });
                        return false;
                    }
                    let hasEmptyColor = false;
                    rows.each(function() {
                        const col = $(this).find('.variant-color-input').val().trim();
                        if (!col) {
                            hasEmptyColor = true;
                        }
                    });
                    if (hasEmptyColor) {
                        Swal.fire({ icon: 'warning', title: 'Color Required', text: 'Please select or enter a color for every variant row.' });
                        return false;
                    }
                } else {
                    $('#variants_section').find('input, select').prop('disabled', true);
                }

                $('#save_btn_wrapper button').prop('disabled', true).html('<i class="fas fa-spinner fa-spin me-2"></i> SAVING...');
                this.submit();
            });
        </script>
        @endsection
    @else
        <div class="container py-5 text-center">
            <div class="alert alert-danger">Access Denied: Product Creation is restricted.</div>
        </div>
    @endcan
@endsection

