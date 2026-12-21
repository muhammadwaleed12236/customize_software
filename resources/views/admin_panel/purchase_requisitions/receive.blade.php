@extends('admin_panel.layout.app')
@section('content')
<div class="main-content">
    <div class="main-content-inner">
        <div class="container-fluid py-3">
            <div class="card shadow-sm border-0">
                <div class="card-header bg-success text-white d-flex justify-content-between align-items-center">
                    <h5 class="mb-0"><i class="fas fa-check-circle me-2"></i> Confirm & Receive Stock — {{ $requisition->req_no }}</h5>
                    <a href="{{ route('purchase.requisitions.index') }}" class="btn btn-sm btn-light">Back to List</a>
                </div>
                <div class="card-body">
                    <form action="{{ route('purchase.requisitions.receive', $requisition->id) }}" method="POST">
                        @csrf
                        <div class="row g-3 mb-3">
                            <div class="col-md-3">
                                <label class="form-label fw-bold">Vendor</label>
                                <input type="text" class="form-control" value="{{ $requisition->vendor?->name ?? 'Local Market' }}" readonly>
                            </div>
                            <div class="col-md-3">
                                <label class="form-label fw-bold">Destination Location</label>
                                <select name="warehouse_id" class="form-control">
                                    <option value="">Shop / Branch Stock</option>
                                    @foreach($warehouses as $w)
                                        <option value="{{ $w->id }}">{{ $w->warehouse_name }}</option>
                                    @endforeach
                                </select>
                            </div>
                            <div class="col-md-3">
                                <label class="form-label fw-bold">Paid Amount (Cash/Spot)</label>
                                <input type="number" step="0.01" min="0" name="paid_amount" class="form-control" value="0">
                            </div>
                            <div class="col-md-3">
                                <label class="form-label fw-bold">Payment Account</label>
                                <select name="account_id" class="form-control">
                                    <option value="">-- Credit / None --</option>
                                    @foreach($accounts as $acc)
                                        <option value="{{ $acc->id }}">{{ $acc->title }} (Bal: Rs. {{ number_format((float)($acc->opening_balance ?? 0), 2) }})</option>
                                    @endforeach
                                </select>
                            </div>
                        </div>

                        <table class="table table-bordered">
                            <thead class="table-light">
                                <tr>
                                    <th>#</th>
                                    <th>Product</th>
                                    <th style="width:15%;">Received Qty</th>
                                    <th style="width:18%;">Actual Rate (Rs.)</th>
                                    <th style="width:18%;">Total (Rs.)</th>
                                </tr>
                            </thead>
                            <tbody>
                                @foreach($requisition->items as $idx => $item)
                                    <tr>
                                        <td>{{ $idx + 1 }}</td>
                                        <td><strong>{{ $item->product?->item_code }}</strong> — {{ $item->product?->item_name }}</td>
                                        <td><input type="number" step="0.01" min="0" name="qty[{{ $item->id }}]" class="form-control rec-qty" value="{{ $item->qty }}" required></td>
                                        <td><input type="number" step="0.01" min="0" name="rate[{{ $item->id }}]" class="form-control rec-rate" value="{{ $item->rate }}" required></td>
                                        <td><input type="text" class="form-control rec-total" value="{{ number_format($item->total, 2, '.', '') }}" readonly></td>
                                    </tr>
                                @endforeach
                            </tbody>
                        </table>

                        <button type="submit" class="btn btn-success fw-bold mt-2">
                            <i class="fas fa-check me-1"></i> Confirm Receive & Update Stock / Ledger
                        </button>
                    </form>
                </div>
            </div>
        </div>
    </div>
</div>
<script>
    document.addEventListener('input', function (e) {
        if (e.target.classList.contains('rec-qty') || e.target.classList.contains('rec-rate')) {
            const tr = e.target.closest('tr');
            const q = parseFloat(tr.querySelector('.rec-qty').value || 0);
            const r = parseFloat(tr.querySelector('.rec-rate').value || 0);
            tr.querySelector('.rec-total').value = (q * r).toFixed(2);
        }
    });
</script>
@endsection
