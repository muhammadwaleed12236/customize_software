@extends('admin_panel.layout.app')
@section('content')
<div class="main-content">
    <div class="main-content-inner">
        <div class="container-fluid py-3">
            <div class="card shadow-sm border-0">
                <div class="card-header bg-dark text-white d-flex justify-content-between align-items-center">
                    <h5 class="mb-0"><i class="fas fa-edit mr-2"></i> Edit Stock Transfer #{{ $stockTransfer->id }}</h5>
                    <a href="{{ route('stock_transfers.index') }}" class="btn btn-sm btn-light">Back to List</a>
                </div>
                <div class="card-body">
                    @if(session('error'))
                        <div class="alert alert-danger">{{ session('error') }}</div>
                    @endif
                    @php
                        $currentFrom = $stockTransfer->from_warehouse_id ? ('warehouse_' . $stockTransfer->from_warehouse_id) : ('branch_' . $stockTransfer->from_branch_id);
                        $currentTo   = $stockTransfer->to_shop ? ('branch_' . $stockTransfer->to_branch_id) : ('warehouse_' . $stockTransfer->to_warehouse_id);
                    @endphp
                    <form action="{{ route('stock_transfers.update', $stockTransfer->id) }}" method="POST">
                        @csrf
                        @method('PUT')
                        <div class="row g-3">
                            <div class="col-md-4">
                                <label class="form-label fw-bold">Product</label>
                                <select name="product_id" id="edit_product_id" class="form-select select2" required>
                                    @foreach($products as $p)
                                        <option value="{{ $p->id }}" data-variants='@json($p->variants)' {{ $stockTransfer->product_id == $p->id ? 'selected' : '' }}>
                                            {{ $p->item_code }} — {{ $p->item_name }}
                                        </option>
                                    @endforeach
                                </select>
                            </div>
                            <div class="col-md-4">
                                <label class="form-label fw-bold">Color / Variant</label>
                                <select name="variant_id" id="edit_variant_id" class="form-select">
                                    <option value="">-- No Variant (Standard) --</option>
                                    @foreach($stockTransfer->product->variants ?? [] as $v)
                                        <option value="{{ $v->id }}" {{ $stockTransfer->variant_id == $v->id ? 'selected' : '' }}>
                                            {{ $v->color ?: $v->variant_name }}
                                        </option>
                                    @endforeach
                                </select>
                            </div>
                            <div class="col-md-4">
                                <label class="form-label fw-bold">Quantity</label>
                                <input type="number" step="0.01" min="0.01" name="quantity" class="form-control" value="{{ old('quantity', $stockTransfer->quantity) }}" required>
                            </div>
                            <div class="col-md-6">
                                <label class="form-label fw-bold">From Location (Source)</label>
                                <select name="from_location" class="form-select select2" required>
                                    <optgroup label="Branches (Shop Stock)">
                                        @foreach($branches as $b)
                                            <option value="branch_{{ $b->id }}" {{ $currentFrom === 'branch_' . $b->id ? 'selected' : '' }}>
                                                {{ $b->name }} (Shop)
                                            </option>
                                        @endforeach
                                    </optgroup>
                                    <optgroup label="Warehouses">
                                        @foreach($warehouses as $w)
                                            <option value="warehouse_{{ $w->id }}" {{ $currentFrom === 'warehouse_' . $w->id ? 'selected' : '' }}>
                                                {{ $w->warehouse_name }}
                                            </option>
                                        @endforeach
                                    </optgroup>
                                </select>
                            </div>
                            <div class="col-md-6">
                                <label class="form-label fw-bold">To Location (Destination)</label>
                                <select name="to_location" class="form-select select2" required>
                                    <optgroup label="Branches (Shop Stock)">
                                        @foreach($branches as $b)
                                            <option value="branch_{{ $b->id }}" {{ $currentTo === 'branch_' . $b->id ? 'selected' : '' }}>
                                                {{ $b->name }} (Shop)
                                            </option>
                                        @endforeach
                                    </optgroup>
                                    <optgroup label="Warehouses">
                                        @foreach($warehouses as $w)
                                            <option value="warehouse_{{ $w->id }}" {{ $currentTo === 'warehouse_' . $w->id ? 'selected' : '' }}>
                                                {{ $w->warehouse_name }}
                                            </option>
                                        @endforeach
                                    </optgroup>
                                </select>
                            </div>
                            <div class="col-md-12">
                                <label class="form-label fw-bold">Remarks</label>
                                <input type="text" name="remarks" class="form-control" value="{{ old('remarks', $stockTransfer->remarks) }}">
                            </div>
                        </div>
                        <div class="mt-4">
                            <button type="submit" class="btn btn-primary"><i class="fas fa-save mr-1"></i> Update Transfer</button>
                        </div>
                    </form>
                </div>
            </div>
        </div>
    </div>
</div>
<script>
    document.addEventListener('DOMContentLoaded', function () {
        const productVariantsMap = @json($products->mapWithKeys(fn($p) => [$p->id => $p->variants->map(fn($v) => ['id' => $v->id, 'label' => $v->color ?: ($v->variant_name ?: ('Variant #' . $v->id))])]));
        if (window.jQuery && $.fn.select2) {
            $('.select2').select2({ width: '100%' });
        }
        const prodEl = document.getElementById('edit_product_id');
        const varEl  = document.getElementById('edit_variant_id');
        function loadVariants(pid) {
            const variants = productVariantsMap[pid] || [];
            varEl.innerHTML = '<option value="">-- No Variant (Standard) --</option>';
            variants.forEach(function (v) {
                const opt = document.createElement('option');
                opt.value = v.id;
                opt.textContent = v.label;
                varEl.appendChild(opt);
            });
        }
        if (window.jQuery) {
            $('#edit_product_id').on('change', function () { loadVariants($(this).val()); });
        } else if (prodEl) {
            prodEl.addEventListener('change', function () { loadVariants(this.value); });
        }
    });
</script>
@endsection
