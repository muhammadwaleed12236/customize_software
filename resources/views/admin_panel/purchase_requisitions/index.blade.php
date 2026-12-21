@extends('admin_panel.layout.app')
@section('content')
<div class="main-content">
    <div class="main-content-inner">
        <div class="container-fluid py-3">
            <div class="card shadow-sm border-0">
                <div class="card-header bg-dark text-white d-flex justify-content-between align-items-center">
                    <h5 class="mb-0"><i class="fas fa-file-signature me-2"></i> Purchase Requisitions (Market / Local Vendor)</h5>
                    @can('purchase.requisition.create')
                        <a href="{{ route('purchase.requisitions.create') }}" class="btn btn-sm btn-primary fw-bold">
                            <i class="fas fa-plus me-1"></i> New Requisition Slip
                        </a>
                    @endcan
                </div>
                <div class="card-body">
                    @if(session('success'))
                        <div class="alert alert-success">{{ session('success') }}</div>
                    @endif
                    @if(session('error'))
                        <div class="alert alert-danger">{{ session('error') }}</div>
                    @endif

                    <div class="table-responsive">
                        <table class="table table-bordered table-hover align-middle">
                            <thead class="table-light">
                                <tr>
                                    <th>Req #</th>
                                    <th>Date</th>
                                    <th>Branch</th>
                                    <th>Vendor / Market</th>
                                    <th>Items</th>
                                    <th class="text-end">Est. Total (Rs.)</th>
                                    <th>Status</th>
                                    <th>Actions</th>
                                </tr>
                            </thead>
                            <tbody>
                                @forelse($requisitions as $req)
                                    <tr>
                                        <td><strong>{{ $req->req_no }}</strong></td>
                                        <td>{{ $req->req_date?->format('d M Y') }}</td>
                                        <td>{{ $req->branch?->name ?? '—' }}</td>
                                        <td>{{ $req->vendor?->name ?? $req->local_vendor_name ?? 'Local Market' }}</td>
                                        <td>{{ $req->items->count() }} item(s)</td>
                                        <td class="text-end fw-bold">Rs. {{ number_format($req->total_amount, 2) }}</td>
                                        <td>
                                            @if($req->status === 'pending')
                                                <span class="badge bg-warning text-dark">Pending</span>
                                            @elseif($req->status === 'accepted')
                                                <span class="badge bg-info text-dark">Accepted</span>
                                            @elseif($req->status === 'received')
                                                <span class="badge bg-success">Received (OK)</span>
                                            @else
                                                <span class="badge bg-danger">Cancelled</span>
                                            @endif
                                        </td>
                                        <td class="d-flex gap-1 flex-wrap">
                                            <a href="{{ route('purchase.requisitions.print', $req->id) }}" target="_blank" class="btn btn-sm btn-outline-secondary" title="A4 Print Slip">
                                                <i class="fas fa-print"></i> A4
                                            </a>
                                            <a href="{{ route('purchase.requisitions.print', [$req->id, 'type' => 'thermal']) }}" target="_blank" class="btn btn-sm btn-outline-dark" title="80mm Thermal Print">
                                                <i class="fas fa-receipt"></i> Thermal
                                            </a>
                                            @can('purchase.requisition.approve')
                                                @if($req->status === 'pending')
                                                    <form action="{{ route('purchase.requisitions.accept', $req->id) }}" method="POST" class="d-inline">
                                                        @csrf
                                                        <button type="submit" class="btn btn-sm btn-info text-white">Accept</button>
                                                    </form>
                                                @endif
                                                @if(in_array($req->status, ['pending', 'accepted']))
                                                    <a href="{{ route('purchase.requisitions.receive.form', $req->id) }}" class="btn btn-sm btn-success">
                                                        Received (OK)
                                                    </a>
                                                    <form action="{{ route('purchase.requisitions.cancel', $req->id) }}" method="POST" class="d-inline" onsubmit="return confirm('Cancel this requisition?')">
                                                        @csrf
                                                        <button type="submit" class="btn btn-sm btn-danger">Cancel</button>
                                                    </form>
                                                @endif
                                            @endcan
                                        </td>
                                    </tr>
                                @empty
                                    <tr><td colspan="8" class="text-center text-muted py-4">No purchase requisitions found.</td></tr>
                                @endforelse
                            </tbody>
                        </table>
                    </div>

                    @foreach($requisitions as $req)
                        @if(in_array($req->status, ['pending', 'accepted']))
                            <div class="modal fade" id="receiveModal{{ $req->id }}" tabindex="-1">
                                <div class="modal-dialog">
                                    <form action="{{ route('purchase.requisitions.receive', $req->id) }}" method="POST" class="modal-content">
                                        @csrf
                                        <div class="modal-header bg-success text-white">
                                            <h6 class="modal-title">Receive Stock — {{ $req->req_no }}</h6>
                                            <button type="button" class="close text-white" data-dismiss="modal">&times;</button>
                                        </div>
                                        <div class="modal-body">
                                            <div class="mb-3">
                                                <label class="form-label fw-bold">Destination Location</label>
                                                <select name="warehouse_id" class="form-control">
                                                    <option value="">Shop / Branch Stock</option>
                                                    @foreach($warehouses as $w)
                                                        <option value="{{ $w->id }}">{{ $w->warehouse_name }}</option>
                                                    @endforeach
                                                </select>
                                            </div>
                                            <div class="mb-3">
                                                <label class="form-label fw-bold">Paid Amount (Optional - Cash/Spot)</label>
                                                <input type="number" step="0.01" min="0" name="paid_amount" class="form-control" value="0">
                                            </div>
                                            <div class="mb-3">
                                                <label class="form-label fw-bold">Payment Account (If Paid)</label>
                                                <select name="account_id" class="form-control">
                                                    <option value="">-- Credit / None --</option>
                                                    @foreach($accounts as $acc)
                                                        <option value="{{ $acc->id }}">{{ $acc->title }}</option>
                                                    @endforeach
                                                </select>
                                            </div>
                                        </div>
                                        <div class="modal-footer">
                                            <button type="button" class="btn btn-secondary" data-dismiss="modal">Close</button>
                                            <button type="submit" class="btn btn-success">Confirm Receive & Update Stock</button>
                                        </div>
                                    </form>
                                </div>
                            </div>
                        @endif
                    @endforeach
                </div>
            </div>
        </div>
    </div>
</div>
@endsection
