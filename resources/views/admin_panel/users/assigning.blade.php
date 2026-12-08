@extends('admin_panel.layout.app')

@section('content')
<div class="main-content">
    <div class="main-content-inner">
        <div class="container-fluid py-3">
            <div class="d-flex justify-content-between align-items-center mb-3">
                <div>
                    <h4 class="fw-bold mb-0"><i class="fas fa-user-shield text-primary me-2"></i>User Assigning</h4>
                    <small class="text-muted">Manage user warehouse assignments across branches</small>
                </div>
                <a href="{{ route('users.index') }}" class="btn btn-sm btn-outline-secondary fw-bold">
                    <i class="fas fa-users me-1"></i> All Users
                </a>
            </div>

            <div class="card border-0 shadow-sm" style="border-radius: 10px;">
                <div class="card-body p-3">
                    <div class="table-responsive">
                        <table class="table table-hover align-middle mb-0" id="assigningTable">
                            <thead class="table-light">
                                <tr>
                                    <th>#</th>
                                    <th>User</th>
                                    <th>Branch</th>
                                    <th>Roles</th>
                                    <th>Assigned Warehouses</th>
                                    <th class="text-end">Action</th>
                                </tr>
                            </thead>
                            <tbody>
                                @forelse($users as $idx => $u)
                                    <tr>
                                        <td>{{ $idx + 1 }}</td>
                                        <td>
                                            <div class="fw-bold text-dark">{{ $u->name }}</div>
                                            <small class="text-muted">{{ $u->email }}</small>
                                        </td>
                                        <td>
                                            <span class="badge bg-light text-dark border">{{ $u->branch->name ?? 'All / Unassigned' }}</span>
                                        </td>
                                        <td>
                                            @forelse($u->roles as $r)
                                                <span class="badge bg-primary">{{ $r->name }}</span>
                                            @empty
                                                <span class="text-muted small">No Role</span>
                                            @endforelse
                                        </td>
                                        <td>
                                            @forelse($u->warehouses as $wh)
                                                <span class="badge bg-info text-dark mb-1">{{ $wh->warehouse_name }}</span>
                                            @empty
                                                <span class="text-muted small">None</span>
                                            @endforelse
                                        </td>
                                        <td class="text-end">
                                            <button type="button" class="btn btn-sm btn-primary btn-assign-wh" data-user-id="{{ $u->id }}" data-user-name="{{ $u->name }}">
                                                <i class="fas fa-warehouse me-1"></i> Assign Warehouses
                                            </button>
                                        </td>
                                    </tr>
                                @empty
                                    <tr>
                                        <td colspan="6" class="text-center text-muted py-4">No users found.</td>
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

<!-- Assign Warehouses Modal -->
<div class="modal fade" id="assignWhModal" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog modal-lg modal-dialog-scrollable">
        <div class="modal-content">
            <div class="modal-header bg-primary text-white py-2">
                <h6 class="modal-title fw-bold mb-0"><i class="fas fa-warehouse me-2"></i>Assign Warehouses: <span id="assignWhUserName"></span></h6>
                <button type="button" class="close text-white" data-dismiss="modal" aria-label="Close"><span>&times;</span></button>
            </div>
            <form id="assignWhForm">
                @csrf
                <input type="hidden" name="user_id" id="assignWhUserId">
                <div class="modal-body" id="assignWhBody">
                    <div class="text-center py-4 text-muted">Loading...</div>
                </div>
                <div class="modal-footer py-2">
                    <button type="button" class="btn btn-sm btn-secondary" data-dismiss="modal">Close</button>
                    <button type="submit" class="btn btn-sm btn-success fw-bold" id="btnSaveAssignWh">
                        <i class="fas fa-save me-1"></i> Save Assignments
                    </button>
                </div>
            </form>
        </div>
    </div>
</div>
@endsection

@section('js')
<script>
$(document).ready(function() {
    $(document).on('click', '.btn-assign-wh', function() {
        const userId = $(this).data('user-id');
        const userName = $(this).data('user-name');
        $('#assignWhUserId').val(userId);
        $('#assignWhUserName').text(userName);
        $('#assignWhBody').html('<div class="text-center py-4 text-muted">Loading...</div>');
        $('#assignWhModal').modal('show');

        $.get('/users/' + userId + '/warehouse-assignments', function(res) {
            const assigned = res.assigned_entries || [];
            let html = '';
            (res.branches || []).forEach(function(b) {
                html += '<div class="mb-3 p-2 border rounded bg-light">';
                html += '<div class="fw-bold text-primary mb-2"><i class="fas fa-building me-1"></i>' + (b.name || 'Branch') + '</div>';
                if (!b.warehouses || b.warehouses.length === 0) {
                    html += '<div class="text-muted small">No warehouses in this branch.</div>';
                } else {
                    html += '<div class="row">';
                    b.warehouses.forEach(function(w) {
                        const entry = b.id + '_' + w.id;
                        const checked = assigned.includes(entry) ? 'checked' : '';
                        html += '<div class="col-md-6 mb-1"><label class="d-flex align-items-center gap-2 mb-0" style="cursor:pointer;">';
                        html += '<input type="checkbox" name="entries[]" value="' + entry + '" ' + checked + '> ';
                        html += '<span>' + (w.name || w.warehouse_name) + '</span></label></div>';
                    });
                    html += '</div>';
                }
                html += '</div>';
            });
            $('#assignWhBody').html(html || '<div class="text-muted text-center py-3">No branches/warehouses available.</div>');
        }).fail(function() {
            $('#assignWhBody').html('<div class="alert alert-danger mb-0">Failed to load warehouse assignments.</div>');
        });
    });

    $('#assignWhForm').on('submit', function(e) {
        e.preventDefault();
        $('#btnSaveAssignWh').prop('disabled', true);
        $.post('{{ route("users.assign.warehouses") }}', $(this).serialize(), function(res) {
            $('#assignWhModal').modal('hide');
            location.reload();
        }).fail(function(xhr) {
            $('#btnSaveAssignWh').prop('disabled', false);
            alert((xhr.responseJSON && xhr.responseJSON.message) || 'Failed to save assignments.');
        });
    });
});
</script>
@endsection
