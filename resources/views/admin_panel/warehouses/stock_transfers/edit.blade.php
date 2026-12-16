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
                    <form action="{{ route('stock_transfers.update', $stockTransfer->id) }}" method="POST">
                        @csrf
                        @method('PUT')
                        <div class="row g-3">
                            <div class="col-md-4">
                                <label class="form-label fw-bold">Product</label>
                                <input type="text" class="form-control" value="{{ $stockTransfer->product->item_name ?? 'N/A' }}" readonly>
                            </div>
                            <div class="col-md-4">
                                <label class="form-label fw-bold">Color / Variant</label>
                                <select name="variant_id" class="form-select">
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
@endsection
