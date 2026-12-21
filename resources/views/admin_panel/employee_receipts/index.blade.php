@extends('admin_panel.layout.app')
@section('content')
<div class="main-content">
    <div class="main-content-inner">
        <div class="container-fluid py-3">

            @if(session('success'))
                <div class="alert alert-success alert-dismissible fade show shadow-sm border-0">
                    <i class="fas fa-check-circle mr-1"></i> {{ session('success') }}
                    <button type="button" class="close" data-dismiss="alert">&times;</button>
                </div>
            @endif
            @if(session('error'))
                <div class="alert alert-danger alert-dismissible fade show shadow-sm border-0">
                    <i class="fas fa-exclamation-circle mr-1"></i> {{ session('error') }}
                    <button type="button" class="close" data-dismiss="alert">&times;</button>
                </div>
            @endif

            {{-- KPI Summary --}}
            <div class="row mb-3">
                <div class="col-md-4 mb-2">
                    <div class="card border-0 shadow-sm h-100" style="border-left: 4px solid #f59e0b !important;">
                        <div class="card-body py-3">
                            <div class="small text-muted font-weight-bold text-uppercase">Pending With Employees</div>
                            <h4 class="mb-0 font-weight-bold text-warning">Rs. {{ number_format($pendingAmount, 2) }}</h4>
                            <small class="text-muted">{{ $pendingCount }} pending voucher(s)</small>
                        </div>
                    </div>
                </div>
                <div class="col-md-4 mb-2">
                    <div class="card border-0 shadow-sm h-100" style="border-left: 4px solid #10b981 !important;">
                        <div class="card-body py-3">
                            <div class="small text-muted font-weight-bold text-uppercase">Total Received / Posted</div>
                            <h4 class="mb-0 font-weight-bold text-success">Rs. {{ number_format($postedAmount, 2) }}</h4>
                            <small class="text-muted">Adjusted in Customer &amp; Account Ledgers</small>
                        </div>
                    </div>
                </div>
                <div class="col-md-4 mb-2 d-flex align-items-center justify-content-md-end" style="gap: 8px;">
                    <a href="{{ route('employee.receipts.ledger') }}" class="btn btn-outline-primary font-weight-bold">
                        <i class="fas fa-book mr-1"></i> Employee Ledger
                    </a>
                    @can('employee.receipt.create')
                        <a href="{{ route('employee.receipts.create') }}" class="btn btn-success font-weight-bold">
                            <i class="fas fa-plus mr-1"></i> New Recovery Voucher
                        </a>
                    @endcan
                </div>
            </div>

            <div class="card shadow-sm border-0">
                <div class="card-header bg-dark text-white d-flex justify-content-between align-items-center py-3">
                    <h5 class="mb-0"><i class="fas fa-hand-holding-usd mr-2"></i> Employee Receipt Vouchers (Field Recovery)</h5>
                </div>
                <div class="card-body">

                    {{-- Filters --}}
                    <form method="GET" action="{{ route('employee.receipts.index') }}" class="row mb-3">
                        @if($canViewAll)
                            <div class="col-md-3 mb-2">
                                <label class="small font-weight-bold text-muted mb-1">Employee</label>
                                <select name="employee_id" class="form-control form-control-sm">
                                    <option value="all">-- All Employees --</option>
                                    @foreach($employees as $emp)
                                        <option value="{{ $emp->id }}" {{ request('employee_id') == $emp->id ? 'selected' : '' }}>
                                            {{ $emp->name }}
                                        </option>
                                    @endforeach
                                </select>
                            </div>
                        @endif
                        <div class="col-md-2 mb-2">
                            <label class="small font-weight-bold text-muted mb-1">Status</label>
                            <select name="status" class="form-control form-control-sm">
                                <option value="">-- All --</option>
                                <option value="pending" {{ request('status') === 'pending' ? 'selected' : '' }}>Pending</option>
                                <option value="posted" {{ request('status') === 'posted' ? 'selected' : '' }}>Posted (Received)</option>
                                <option value="rejected" {{ request('status') === 'rejected' ? 'selected' : '' }}>Rejected</option>
                            </select>
                        </div>
                        <div class="col-md-2 mb-2">
                            <label class="small font-weight-bold text-muted mb-1">From Date</label>
                            <input type="date" name="date_from" class="form-control form-control-sm" value="{{ request('date_from') }}">
                        </div>
                        <div class="col-md-2 mb-2">
                            <label class="small font-weight-bold text-muted mb-1">To Date</label>
                            <input type="date" name="date_to" class="form-control form-control-sm" value="{{ request('date_to') }}">
                        </div>
                        <div class="col-md-3 mb-2 d-flex align-items-end" style="gap: 6px;">
                            <button type="submit" class="btn btn-sm btn-primary font-weight-bold"><i class="fas fa-filter mr-1"></i> Filter</button>
                            <a href="{{ route('employee.receipts.index') }}" class="btn btn-sm btn-outline-secondary">Reset</a>
                        </div>
                    </form>

                    <div class="table-responsive">
                        <table class="table table-bordered table-hover align-middle mb-0">
                            <thead class="thead-light">
                                <tr>
                                    <th>Voucher #</th>
                                    <th>Date / Time</th>
                                    <th>Employee</th>
                                    <th>Customer</th>
                                    <th>Mode / Ref</th>
                                    <th class="text-right">Amount (Rs.)</th>
                                    <th>Status</th>
                                    <th>Actions</th>
                                </tr>
                            </thead>
                            <tbody>
                                @forelse($vouchers as $v)
                                    <tr>
                                        <td><strong>{{ $v->voucher_no }}</strong></td>
                                        <td>
                                            <div>{{ $v->collection_date?->format('d M Y') }}</div>
                                            @if($v->collection_time)
                                                <small class="text-muted">{{ $v->collection_time }}</small>
                                            @endif
                                        </td>
                                        <td>{{ $v->employee?->name ?? '—' }}</td>
                                        <td>
                                            <strong>{{ $v->customer?->customer_name ?? '—' }}</strong>
                                            @if($v->customer?->mobile)
                                                <div class="small text-muted">{{ $v->customer->mobile }}</div>
                                            @endif
                                        </td>
                                        <td>
                                            <span class="badge badge-info text-uppercase">{{ $v->payment_mode }}</span>
                                            @if($v->instrument_no)
                                                <div class="small text-muted">#{{ $v->instrument_no }}</div>
                                            @endif
                                            @if($v->instrument_date)
                                                <div class="small text-muted">Due: {{ $v->instrument_date->format('d M Y') }}</div>
                                            @endif
                                        </td>
                                        <td class="text-right font-weight-bold">Rs. {{ number_format((float)$v->amount, 2) }}</td>
                                        <td>
                                            @if($v->status === 'pending')
                                                <span class="badge badge-warning">Pending</span>
                                            @elseif($v->status === 'posted')
                                                <span class="badge badge-success">Posted</span>
                                                <div class="small text-muted">{{ $v->account?->title ?? '' }}</div>
                                            @else
                                                <span class="badge badge-danger">Rejected</span>
                                            @endif
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <a href="{{ route('employee.receipts.print', $v->id) }}" target="_blank" class="btn btn-sm btn-outline-secondary" title="Print Receipt">
                                                <i class="fas fa-print"></i> Print
                                            </a>
                                            @if($canPost && $v->status === 'pending')
                                                <button type="button" class="btn btn-sm btn-success font-weight-bold ml-1" data-toggle="modal" data-target="#postModal{{ $v->id }}">
                                                    <i class="fas fa-check"></i> Receive &amp; Post
                                                </button>
                                                <button type="button" class="btn btn-sm btn-outline-danger ml-1" data-toggle="modal" data-target="#rejectModal{{ $v->id }}">
                                                    <i class="fas fa-times"></i>
                                                </button>
                                            @endif
                                        </td>
                                    </tr>
                                @empty
                                    <tr>
                                        <td colspan="8" class="text-center text-muted py-4">No employee recovery vouchers found.</td>
                                    </tr>
                                @endforelse
                            </tbody>
                        </table>
                    </div>

                    {{-- Modals placed strictly outside <table> so Bootstrap 4 dropdowns & close buttons work cleanly --}}
                    @if($canPost)
                        @foreach($vouchers as $v)
                            @if($v->status === 'pending')
                                {{-- Receive & Post Modal --}}
                                <div class="modal fade" id="postModal{{ $v->id }}" tabindex="-1">
                                    <div class="modal-dialog">
                                        <form action="{{ route('employee.receipts.post', $v->id) }}" method="POST" class="modal-content">
                                            @csrf
                                            <div class="modal-header bg-success text-white">
                                                <h6 class="modal-title font-weight-bold">Receive &amp; Post — {{ $v->voucher_no }}</h6>
                                                <button type="button" class="close text-white" data-dismiss="modal">&times;</button>
                                            </div>
                                            <div class="modal-body">
                                                <div class="bg-light p-2 rounded mb-3 small">
                                                    <div><strong>Employee:</strong> {{ $v->employee?->name ?? '—' }}</div>
                                                    <div><strong>Customer:</strong> {{ $v->customer?->customer_name ?? '—' }}</div>
                                                    <div><strong>Amount:</strong> <span class="text-success font-weight-bold">Rs. {{ number_format((float)$v->amount, 2) }}</span> ({{ strtoupper($v->payment_mode) }})</div>
                                                </div>
                                                <div class="form-group">
                                                    <label class="font-weight-bold small">Select Cash / Bank Account to Receive Into *</label>
                                                    <select name="account_id" class="form-control" required>
                                                        <option value="">-- Select Cash / Bank Account --</option>
                                                        @foreach($accounts as $acc)
                                                            <option value="{{ $acc->id }}">{{ $acc->title }} (Bal: Rs. {{ number_format((float)($acc->opening_balance ?? 0), 2) }})</option>
                                                        @endforeach
                                                    </select>
                                                </div>
                                                <p class="small text-muted mb-0">
                                                    <i class="fas fa-info-circle mr-1"></i>
                                                    Confirming will: (1) deduct Rs. {{ number_format((float)$v->amount, 2) }} from employee ledger, (2) adjust customer ledger, and (3) credit the selected shop account.
                                                </p>
                                            </div>
                                            <div class="modal-footer">
                                                <button type="button" class="btn btn-secondary btn-sm" data-dismiss="modal">Close</button>
                                                <button type="submit" class="btn btn-success btn-sm font-weight-bold">Confirm Receive &amp; Post</button>
                                            </div>
                                        </form>
                                    </div>
                                </div>

                                {{-- Reject Modal --}}
                                <div class="modal fade" id="rejectModal{{ $v->id }}" tabindex="-1">
                                    <div class="modal-dialog">
                                        <form action="{{ route('employee.receipts.reject', $v->id) }}" method="POST" class="modal-content">
                                            @csrf
                                            <div class="modal-header bg-danger text-white">
                                                <h6 class="modal-title font-weight-bold">Reject Voucher — {{ $v->voucher_no }}</h6>
                                                <button type="button" class="close text-white" data-dismiss="modal">&times;</button>
                                            </div>
                                            <div class="modal-body">
                                                <div class="form-group mb-0">
                                                    <label class="font-weight-bold small">Rejection Reason *</label>
                                                    <input type="text" name="rejection_reason" class="form-control" required placeholder="e.g. Cheque bounced / Wrong entry">
                                                </div>
                                            </div>
                                            <div class="modal-footer">
                                                <button type="button" class="btn btn-secondary btn-sm" data-dismiss="modal">Close</button>
                                                <button type="submit" class="btn btn-danger btn-sm font-weight-bold">Confirm Reject</button>
                                            </div>
                                        </form>
                                    </div>
                                </div>
                            @endif
                        @endforeach
                    @endif

                </div>
            </div>
        </div>
    </div>
</div>
@endsection
