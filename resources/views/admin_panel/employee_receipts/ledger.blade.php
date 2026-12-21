@extends('admin_panel.layout.app')
@section('content')
<div class="main-content">
    <div class="main-content-inner">
        <div class="container-fluid py-3">

            <div class="d-flex justify-content-between align-items-center mb-3">
                <h4 class="mb-0 font-weight-bold"><i class="fas fa-book mr-2 text-primary"></i> Employee Recovery Ledger</h4>
                <a href="{{ route('employee.receipts.index') }}" class="btn btn-sm btn-secondary">
                    <i class="fas fa-arrow-left mr-1"></i> Back to Vouchers
                </a>
            </div>

            {{-- Per-Employee Pending Balance Cards --}}
            <div class="row mb-3">
                @forelse($employeeBalances as $eb)
                    <div class="col-md-3 mb-2">
                        <div class="card border-0 shadow-sm h-100" style="border-left: 4px solid {{ (float)$eb->pending_balance > 0 ? '#f59e0b' : '#10b981' }} !important;">
                            <div class="card-body py-2 px-3">
                                <div class="font-weight-bold text-dark">{{ $eb->employee?->name ?? ('Employee #' . $eb->employee_id) }}</div>
                                <div class="small text-muted">Collected: Rs. {{ number_format((float)$eb->total_collected, 2) }}</div>
                                <div class="small text-muted">Settled: Rs. {{ number_format((float)$eb->total_settled, 2) }}</div>
                                <div class="font-weight-bold {{ (float)$eb->pending_balance > 0 ? 'text-danger' : 'text-success' }}">
                                    Pending: Rs. {{ number_format((float)$eb->pending_balance, 2) }}
                                </div>
                            </div>
                        </div>
                    </div>
                @empty
                    <div class="col-12"><div class="alert alert-light border text-muted mb-0">No recovery ledger entries yet.</div></div>
                @endforelse
            </div>

            <div class="card shadow-sm border-0">
                <div class="card-body">
                    <form method="GET" action="{{ route('employee.receipts.ledger') }}" class="row mb-3">
                        @if($canViewAll)
                            <div class="col-md-3 mb-2">
                                <label class="small font-weight-bold text-muted mb-1">Employee</label>
                                <select name="employee_id" class="form-control form-control-sm">
                                    <option value="all">-- All Employees --</option>
                                    @foreach($employees as $emp)
                                        <option value="{{ $emp->id }}" {{ $selectedEmployeeId == $emp->id ? 'selected' : '' }}>
                                            {{ $emp->name }}
                                        </option>
                                    @endforeach
                                </select>
                            </div>
                        @endif
                        <div class="col-md-2 mb-2">
                            <label class="small font-weight-bold text-muted mb-1">From Date</label>
                            <input type="date" name="date_from" class="form-control form-control-sm" value="{{ request('date_from') }}">
                        </div>
                        <div class="col-md-2 mb-2">
                            <label class="small font-weight-bold text-muted mb-1">To Date</label>
                            <input type="date" name="date_to" class="form-control form-control-sm" value="{{ request('date_to') }}">
                        </div>
                        <div class="col-md-3 mb-2 d-flex align-items-end" style="gap: 6px;">
                            <button type="submit" class="btn btn-sm btn-primary font-weight-bold">Filter</button>
                            <a href="{{ route('employee.receipts.ledger') }}" class="btn btn-sm btn-outline-secondary">Reset</a>
                        </div>
                    </form>

                    <div class="table-responsive">
                        <table class="table table-bordered table-sm table-hover mb-0">
                            <thead class="thead-light">
                                <tr>
                                    <th>#</th>
                                    <th>Date</th>
                                    <th>Employee</th>
                                    <th>Type</th>
                                    <th>Description</th>
                                    <th class="text-right">Collected (Dr)</th>
                                    <th class="text-right">Received / Minus (Cr)</th>
                                    <th class="text-right">Balance</th>
                                </tr>
                            </thead>
                            <tbody>
                                @forelse($entries as $idx => $e)
                                    <tr>
                                        <td>{{ $idx + 1 }}</td>
                                        <td>{{ $e->transaction_date?->format('d M Y') }}</td>
                                        <td><strong>{{ $e->employee?->name ?? '—' }}</strong></td>
                                        <td>
                                            @if($e->transaction_type === 'collection')
                                                <span class="badge badge-warning">Collection</span>
                                            @elseif($e->transaction_type === 'settlement')
                                                <span class="badge badge-success">Settled</span>
                                            @else
                                                <span class="badge badge-danger">Reversal</span>
                                            @endif
                                        </td>
                                        <td>{{ $e->description }}</td>
                                        <td class="text-right text-warning font-weight-bold">{{ (float)$e->debit > 0 ? number_format((float)$e->debit, 2) : '—' }}</td>
                                        <td class="text-right text-success font-weight-bold">{{ (float)$e->credit > 0 ? number_format((float)$e->credit, 2) : '—' }}</td>
                                        <td class="text-right font-weight-bold">{{ number_format((float)$e->running_balance, 2) }}</td>
                                    </tr>
                                @empty
                                    <tr>
                                        <td colspan="8" class="text-center text-muted py-4">No ledger transactions found.</td>
                                    </tr>
                                @endforelse
                            </tbody>
                        </table>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>
@endsection
