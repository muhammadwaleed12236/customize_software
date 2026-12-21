@extends('admin_panel.layout.app')
@section('content')

    <style>
        :root {
            --role-primary: #6366f1;
            --role-success: #22c55e;
            --role-warning: #f59e0b;
            --role-danger: #ef4444;
            --role-bg: #f8fafc;
            --role-card: #ffffff;
            --role-border: #e2e8f0;
            --role-text: #1e293b;
            --role-muted: #64748b;
        }

        .roles-container {
            background: var(--role-bg);
            min-height: 100vh;
            padding: 24px 0;
        }

        .page-header {
            margin-bottom: 28px;
        }

        .page-title {
            font-size: 1.75rem;
            font-weight: 700;
            color: var(--role-text);
            margin: 0;
            display: flex;
            align-items: center;
            gap: 12px;
        }

        .page-title i {
            color: var(--role-primary);
        }

        .page-subtitle {
            color: var(--role-muted);
            font-size: 0.9rem;
            margin-top: 4px;
        }

        /* Stats Cards */
        .stats-row {
            display: grid;
            grid-template-columns: repeat(4, 1fr);
            gap: 20px;
            margin-bottom: 28px;
        }

        .stat-card {
            background: var(--role-card);
            border-radius: 12px;
            padding: 20px;
            border: 1px solid var(--role-border);
            transition: all 0.2s;
        }

        .stat-card:hover {
            transform: translateY(-2px);
            box-shadow: 0 4px 12px rgba(0, 0, 0, 0.08);
        }

        .stat-card .stat-icon {
            width: 48px;
            height: 48px;
            border-radius: 12px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 1.25rem;
            margin-bottom: 12px;
        }

        .stat-card.primary .stat-icon {
            background: #eef2ff;
            color: var(--role-primary);
        }

        .stat-card.success .stat-icon {
            background: #dcfce7;
            color: var(--role-success);
        }

        .stat-card.warning .stat-icon {
            background: #fef3c7;
            color: var(--role-warning);
        }

        .stat-card.danger .stat-icon {
            background: #fee2e2;
            color: var(--role-danger);
        }

        .stat-card .stat-value {
            font-size: 1.75rem;
            font-weight: 700;
            color: var(--role-text);
        }

        .stat-card .stat-label {
            font-size: 0.8rem;
            color: var(--role-muted);
            text-transform: uppercase;
            letter-spacing: 0.05em;
        }

        /* Roles Card Container */
        .roles-card {
            background: var(--role-card);
            border-radius: 16px;
            border: 1px solid var(--role-border);
            overflow: hidden;
        }

        .roles-header {
            padding: 20px 24px;
            border-bottom: 1px solid var(--role-border);
            display: flex;
            justify-content: space-between;
            align-items: center;
            gap: 16px;
            flex-wrap: wrap;
        }

        .roles-header-left {
            display: flex;
            align-items: center;
            gap: 16px;
            flex: 1;
        }

        .search-box {
            position: relative;
            max-width: 320px;
            flex: 1;
        }

        .search-box input {
            width: 100%;
            padding: 10px 16px 10px 42px;
            border: 1px solid var(--role-border);
            border-radius: 10px;
            font-size: 0.9rem;
            transition: all 0.2s;
        }

        .search-box input:focus {
            outline: none;
            border-color: var(--role-primary);
            box-shadow: 0 0 0 3px rgba(99, 102, 241, 0.1);
        }

        .search-box i {
            position: absolute;
            left: 14px;
            top: 50%;
            transform: translateY(-50%);
            color: var(--role-muted);
        }

        .btn-create-role {
            background: linear-gradient(135deg, #6366f1, #8b5cf6);
            color: white;
            border: none;
            padding: 10px 20px;
            border-radius: 10px;
            font-weight: 600;
            display: flex;
            align-items: center;
            gap: 8px;
            transition: all 0.2s;
        }

        .btn-create-role:hover {
            transform: translateY(-1px);
            box-shadow: 0 4px 12px rgba(99, 102, 241, 0.3);
            color: white;
        }

        /* Role Cards */
        .roles-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(360px, 1fr));
            gap: 20px;
            padding: 24px;
        }

        .role-card {
            background: var(--role-card);
            border: 1px solid var(--role-border);
            border-radius: 14px;
            padding: 20px;
            transition: all 0.2s;
            position: relative;
            overflow: hidden;
        }

        .role-card:hover {
            border-color: var(--role-primary);
            box-shadow: 0 8px 24px rgba(99, 102, 241, 0.12);
            transform: translateY(-2px);
        }

        .role-card-header {
            display: flex;
            align-items: flex-start;
            justify-content: space-between;
            margin-bottom: 16px;
        }

        .role-avatar {
            width: 52px;
            height: 52px;
            border-radius: 14px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 1.25rem;
            font-weight: 700;
            color: white;
            background: linear-gradient(135deg, #6366f1, #8b5cf6);
        }

        .role-info {
            flex: 1;
            margin-left: 14px;
        }

        .role-name {
            font-size: 1.1rem;
            font-weight: 600;
            color: var(--role-text);
            margin: 0;
        }

        .role-meta {
            font-size: 0.8rem;
            color: var(--role-muted);
            margin-top: 2px;
        }

        .role-actions {
            display: flex;
            gap: 6px;
        }

        .role-actions .btn {
            width: 36px;
            height: 36px;
            border-radius: 10px;
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 0;
            transition: all 0.2s;
        }

        .role-actions .btn-edit-perm {
            background: #eef2ff;
            color: var(--role-primary);
            border: none;
        }

        .role-actions .btn-edit-perm:hover {
            background: var(--role-primary);
            color: white;
        }

        .role-actions .btn-edit {
            background: #fef3c7;
            color: var(--role-warning);
            border: none;
        }

        .role-actions .btn-edit:hover {
            background: var(--role-warning);
            color: white;
        }

        .role-actions .btn-delete {
            background: #fee2e2;
            color: var(--role-danger);
            border: none;
        }

        .role-actions .btn-delete:hover {
            background: var(--role-danger);
            color: white;
        }

        /* Permission Tags */
        .permissions-section {
            margin-top: 14px;
        }

        .permissions-label {
            font-size: 0.75rem;
            text-transform: uppercase;
            letter-spacing: 0.05em;
            color: var(--role-muted);
            margin-bottom: 8px;
            font-weight: 600;
        }

        .permission-tags {
            display: flex;
            flex-wrap: wrap;
            gap: 6px;
        }

        .permission-tag {
            background: #f1f5f9;
            color: var(--role-text);
            font-size: 0.75rem;
            padding: 4px 10px;
            border-radius: 6px;
            font-weight: 500;
            border: 1px solid var(--role-border);
        }

        .permission-tag.more {
            background: var(--role-primary);
            color: white;
            border: none;
            cursor: pointer;
        }

        /* Permission count badge */
        .perm-count-badge {
            background: linear-gradient(135deg, #22c55e, #16a34a);
            color: white;
            font-size: 0.75rem;
            padding: 4px 10px;
            border-radius: 20px;
            font-weight: 600;
        }

        /* Modal Improvements */
        .modal-content {
            border: none;
            border-radius: 20px;
            overflow: hidden;
            box-shadow: 0 25px 50px -12px rgba(0, 0, 0, 0.25);
        }

        .modal-header.gradient {
            background: linear-gradient(135deg, #6366f1, #8b5cf6);
            color: white;
            padding: 24px 28px;
            border: none;
        }

        .modal-header.gradient .modal-title {
            font-weight: 700;
            font-size: 1.25rem;
            display: flex;
            align-items: center;
            gap: 10px;
        }

        .modal-header.gradient .btn-close {
            filter: brightness(0) invert(1);
            opacity: 0.8;
        }

        .modal-header.gradient .btn-close:hover {
            opacity: 1;
        }

        .modal-body {
            padding: 28px;
            background: #ffffff;
        }

        /* Form Styling */
        .form-group-modern {
            margin-bottom: 24px;
        }

        .form-group-modern .form-label {
            font-weight: 600;
            color: var(--role-text);
            margin-bottom: 10px;
            display: flex;
            align-items: center;
            gap: 8px;
            font-size: 0.95rem;
        }

        .form-group-modern .form-label i {
            color: var(--role-primary);
            font-size: 0.9rem;
        }

        .form-group-modern .form-control {
            border: 2px solid var(--role-border);
            border-radius: 12px;
            padding: 14px 18px;
            font-size: 1rem;
            transition: all 0.2s ease;
            background: #f8fafc;
        }

        .form-group-modern .form-control:focus {
            border-color: var(--role-primary);
            box-shadow: 0 0 0 4px rgba(99, 102, 241, 0.1);
            background: #ffffff;
        }

        .form-group-modern .form-control::placeholder {
            color: #94a3b8;
        }

        .form-group-modern .form-hint {
            font-size: 0.85rem;
            color: var(--role-muted);
            margin-top: 8px;
            display: flex;
            align-items: center;
            gap: 6px;
        }

        .form-group-modern .form-hint i {
            font-size: 0.8rem;
        }

        .modal-footer-modern {
            padding: 20px 28px;
            background: #f8fafc;
            border-top: 1px solid var(--role-border);
            display: flex;
            justify-content: flex-end;
            gap: 12px;
        }

        .btn-cancel {
            background: #f1f5f9;
            color: var(--role-text);
            border: none;
            padding: 12px 24px;
            border-radius: 10px;
            font-weight: 600;
            transition: all 0.2s;
        }

        .btn-cancel:hover {
            background: #e2e8f0;
            color: var(--role-text);
        }

        .btn-save {
            background: linear-gradient(135deg, #6366f1, #8b5cf6);
            color: white;
            border: none;
            padding: 12px 28px;
            border-radius: 10px;
            font-weight: 600;
            display: flex;
            align-items: center;
            gap: 8px;
            transition: all 0.2s;
        }

        .btn-save:hover {
            transform: translateY(-2px);
            box-shadow: 0 8px 20px rgba(99, 102, 241, 0.35);
            color: white;
        }

        .btn-save:active {
            transform: translateY(0);
        }

        /* Permission Controls Bar */
        .perm-controls-bar {
            display: flex;
            justify-content: space-between;
            align-items: center;
            gap: 20px;
            margin-bottom: 24px;
            padding: 16px 20px;
            background: white;
            border-radius: 14px;
            border: 1px solid var(--role-border);
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.04);
            position: sticky;
            top: 0;
            z-index: 10;
        }

        .perm-search-wrapper {
            flex: 1;
            max-width: 400px;
        }

        .perm-search-box {
            position: relative;
            width: 100%;
        }

        .perm-search-box i {
            position: absolute;
            left: 16px;
            top: 50%;
            transform: translateY(-50%);
            color: var(--role-muted);
            font-size: 0.9rem;
        }

        .perm-search-box input {
            width: 100%;
            padding: 12px 16px 12px 44px;
            border: 2px solid var(--role-border);
            border-radius: 10px;
            font-size: 0.95rem;
            transition: all 0.2s ease;
            background: #f8fafc;
        }

        .perm-search-box input:focus {
            outline: none;
            border-color: var(--role-primary);
            background: white;
            box-shadow: 0 0 0 4px rgba(99, 102, 241, 0.1);
        }

        .perm-search-box input::placeholder {
            color: #94a3b8;
        }

        /* Make Select2 fit visually with the search input */
        .perm-search-box .select2-container--default .select2-selection--single {
            height: 44px;
            padding-left: 44px;
            border: 2px solid var(--role-border);
            border-radius: 10px;
            font-size: 0.95rem;
            background: #f8fafc;
            display: flex;
            align-items: center;
        }

        .perm-search-box .select2-selection__rendered {
            padding-left: 0;
        }

        .perm-search-box .select2-selection__arrow {
            right: 12px;
        }

        .perm-search-box .select2-container--open .select2-selection--single {
            border-color: var(--role-primary);
            background: white;
            box-shadow: 0 0 0 4px rgba(99, 102, 241, 0.1);
        }

        .perm-actions-wrapper {
            display: flex;
            align-items: center;
            gap: 16px;
        }

        .select-all-toggle {
            display: flex;
            align-items: center;
            gap: 10px;
            cursor: pointer;
            padding: 10px 16px;
            background: #f1f5f9;
            border-radius: 10px;
            transition: all 0.2s;
            margin: 0;
        }

        .select-all-toggle:hover {
            background: #e2e8f0;
        }

        .select-all-toggle input[type="checkbox"] {
            width: 18px;
            height: 18px;
            accent-color: var(--role-primary);
            cursor: pointer;
        }

        .select-all-toggle .toggle-label {
            font-size: 0.9rem;
            font-weight: 600;
            color: var(--role-text);
        }

        .selected-badge {
            display: flex;
            align-items: center;
            gap: 8px;
            background: linear-gradient(135deg, #6366f1, #8b5cf6);
            color: white;
            padding: 10px 16px;
            border-radius: 10px;
            font-size: 0.85rem;
            font-weight: 600;
        }

        .selected-badge i {
            font-size: 0.9rem;
        }

        /* Permission Modal Enhancements */
        .permission-group {
            background: white;
            border-radius: 12px;
            border: 1px solid var(--role-border);
            margin-bottom: 16px;
            overflow: hidden;
        }

        .permission-group-header {
            background: #f8fafc;
            padding: 14px 18px;
            display: flex;
            justify-content: space-between;
            align-items: center;
            border-bottom: 1px solid var(--role-border);
        }

        .permission-group-header .module-name {
            font-weight: 600;
            color: var(--role-text);
            display: flex;
            align-items: center;
            gap: 10px;
        }

        .permission-group-header .module-name .module-icon {
            width: 32px;
            height: 32px;
            border-radius: 8px;
            background: linear-gradient(135deg, #6366f1, #8b5cf6);
            color: white;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 0.9rem;
        }

        .permission-group-body {
            padding: 16px;
        }

        .perm-item {
            display: flex;
            align-items: center;
            padding: 10px 14px;
            border-radius: 8px;
            transition: all 0.15s;
            margin-bottom: 6px;
        }

        .perm-item:hover {
            background: #f1f5f9;
        }

        .perm-item.checked {
            background: #eef2ff;
            border-left: 3px solid var(--role-primary);
        }

        /* Make entire item clickable */
        .perm-item label {
            cursor: pointer;
            flex: 1;
            padding: 8px 0;
            /* Increase hit area */
        }

        .perm-item-wrapper {
            cursor: pointer;
        }

        .perm-item input[type="checkbox"] {
            width: 18px;
            height: 18px;
            margin-right: 12px;
            accent-color: var(--role-primary);
        }

        .perm-item label {
            font-size: 0.9rem;
            color: var(--role-text);
            cursor: pointer;
            flex: 1;
        }

        .perm-action-badge {
            font-size: 0.7rem;
            padding: 2px 8px;
            border-radius: 4px;
            font-weight: 500;
        }

        .perm-action-badge.view {
            background: #dbeafe;
            color: #1e40af;
        }

        .perm-action-badge.create {
            background: #dcfce7;
            color: #166534;
        }

        .perm-action-badge.edit {
            background: #fef3c7;
            color: #92400e;
        }

        .perm-action-badge.delete {
            background: #fee2e2;
            color: #991b1b;
        }

        .perm-action-badge.approve {
            background: #f3e8ff;
            color: #7c3aed;
        }

        .perm-action-badge.mark {
            background: #ffedd5;
            color: #c2410c;
        }

        .perm-action-badge.print {
            background: #f3f4f6;
            color: #4b5563;
        }

        .perm-action-badge.export {
            background: #e0e7ff;
            color: #4338ca;
        }

        .perm-action-badge.other {
            background: #f1f5f9;
            color: #64748b;
        }

        /* Empty State */
        .empty-state {
            text-align: center;
            padding: 60px 20px;
            color: var(--role-muted);
        }

        .empty-state i {
            font-size: 3rem;
            margin-bottom: 16px;
            color: #cbd5e1;
        }

        /* Responsive */
        @media (max-width: 992px) {
            .stats-row {
                grid-template-columns: repeat(2, 1fr);
            }

            .roles-grid {
                grid-template-columns: 1fr;
            }
        }

        @media (max-width: 576px) {
            .stats-row {
                grid-template-columns: 1fr;
            }

            .roles-header {
                flex-direction: column;
                gap: 12px;
            }

            .search-box {
                max-width: 100%;
            }
        }
    </style>

    <div class="main-content">
        <div class="main-content-inner">
            <div class="container">
                <!-- Page Header -->
                <div class="page-header d-flex justify-content-between align-items-start">
                    <div>
                        <h1 class="page-title"><i class="fa fa-user-shield"></i> Role Management</h1>
                        <p class="page-subtitle">Manage user roles and their permissions</p>
                    </div>
                    {{-- @can('roles.create') --}}
                        <button type="button" class="btn btn-create-role" data-bs-toggle="modal" data-bs-target="#roleModal"
                            id="createRoleBtn">
                            <i class="fa fa-plus"></i> Create Role
                        </button>
                    {{-- @endcan --}}
                </div>

                <!-- Stats Row -->
                <div class="stats-row">
                    <div class="stat-card primary">
                        <div class="stat-icon"><i class="fa fa-user-shield"></i></div>
                        <div class="stat-value">{{ $roles->count() }}</div>
                        <div class="stat-label">Total Roles</div>
                    </div>
                    <div class="stat-card success">
                        <div class="stat-icon"><i class="fa fa-key"></i></div>
                        <div class="stat-value">{{ $allPermissions->count() }}</div>
                        <div class="stat-label">Total Permissions</div>
                    </div>
                    <div class="stat-card warning">
                        <div class="stat-icon"><i class="fa fa-users"></i></div>
                        <div class="stat-value">{{ \App\Models\User::count() }}</div>
                        <div class="stat-label">Total Users</div>
                    </div>
                    <div class="stat-card danger">
                        <div class="stat-icon"><i class="fa fa-layer-group"></i></div>
                        <div class="stat-value">
                            {{ count(config('permissions', [])) }}
                        </div>
                        <div class="stat-label">Modules</div>
                    </div>
                </div>

                <!-- Roles Card -->
                <div class="roles-card">
                    <div class="roles-header">
                        <div class="roles-header-left">
                            <div class="search-box">
                                <i class="fa fa-search"></i>
                                <input type="search" id="roleSearch" placeholder="Search roles or permissions...">
                            </div>
                            <div class="btn-group">
                                <button class="btn btn-outline-secondary btn-sm" id="exportRolesBtn"><i
                                        class="fa fa-download"></i></button>
                                <button class="btn btn-outline-secondary btn-sm" id="refreshBtn"><i
                                        class="fa fa-sync"></i></button>
                            </div>
                        </div>
                    </div>

                    <div class="roles-grid" id="rolesGrid">
                        @forelse($roles as $role)
                            <div class="role-card" data-role-id="{{ $role->id }}"
                                data-name="{{ strtolower($role->name) }}"
                                data-permissions="{{ json_encode($role->getPermissionNames()) }}">
                                <div class="role-card-header">
                                    <div class="d-flex align-items-start flex-grow-1">
                                        <div class="role-avatar">{{ strtoupper(substr($role->name, 0, 2)) }}</div>
                                        <div class="role-info">
                                            <h4 class="role-name">{{ $role->name }}</h4>
                                            <div class="role-meta">ID: {{ $role->id }} • Created
                                                {{ $role->created_at?->diffForHumans() ?? 'N/A' }}</div>
                                            <div class="role-users-list mt-1">
                                                @if($role->users->count() > 0)
                                                    @foreach($role->users as $u)
                                                        <div class="d-flex align-items-center gap-1 flex-wrap mb-1 text-muted" title="User: {{ $u->name }}">
                                                            <span class="d-inline-flex align-items-center text-dark fw-semibold" style="font-size: 0.78rem;">
                                                                <i class="fa fa-envelope text-primary me-1" style="font-size: 0.7rem;"></i>{{ $u->email }}
                                                            </span>
                                                            <span class="badge" style="background:#e0f2fe;color:#0369a1;font-size:0.68rem;padding:2px 6px;border-radius:4px;">
                                                                <i class="fa fa-building text-secondary me-1"></i>{{ $u->branch?->name ?? 'Global / Super' }}
                                                            </span>
                                                        </div>
                                                    @endforeach
                                                @else
                                                    <div class="text-muted small fst-italic" style="font-size: 0.72rem;">
                                                        <i class="fa fa-info-circle me-1"></i>No users assigned
                                                    </div>
                                                @endif
                                            </div>
                                        </div>
                                    </div>
                                    <div class="role-actions">
                                        {{-- @can('roles.edit') --}}
                                            <button class="btn btn-edit-perm edit-permission-btn" title="Edit Permissions">
                                                <i class="fa fa-key"></i>
                                            </button>
                                            <button class="btn btn-edit edit-role-btn" title="Edit Role">
                                                <i class="fa fa-pen"></i>
                                            </button>
                                        {{-- @endcan --}}
                                        {{-- @can('roles.delete') --}}
                                            <button class="btn btn-delete delete-role-btn" data-id="{{ $role->id }}"
                                                title="Delete Role">
                                                <i class="fa fa-trash"></i>
                                            </button>
                                        {{-- @endcan --}}
                                    </div>
                                </div>
                                <div class="permissions-section">
                                    <div class="d-flex justify-content-between align-items-center">
                                        <div class="permissions-label">Permissions</div>
                                        <span class="perm-count-badge">{{ $role->getPermissionNames()->count() }}
                                            permissions</span>
                                    </div>
                                    <div class="permission-tags">
                                        @foreach ($role->getPermissionNames()->take(5) as $perm)
                                            <span class="permission-tag">{{ $perm }}</span>
                                        @endforeach
                                        @if ($role->getPermissionNames()->count() > 5)
                                            <span
                                                class="permission-tag more">+{{ $role->getPermissionNames()->count() - 5 }}
                                                more</span>
                                        @endif
                                    </div>
                                </div>
                            </div>
                        @empty
                            <div class="empty-state" style="grid-column: 1/-1;">
                                <i class="fa fa-user-shield"></i>
                                <p>No roles found. Create your first role!</p>
                            </div>
                        @endforelse
                    </div>
                </div>
            </div>
        </div>
    </div>

    <!-- Create/Edit Role Modal -->
    <div class="modal fade" id="roleModal" tabindex="-1" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered">
            <div class="modal-content">
                <div class="modal-header gradient">
                    <h5 class="modal-title" id="roleModalTitle">
                        <i class="fa fa-user-shield"></i>
                        <span>Create New Role</span>
                    </h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                </div>
                <form id="roleForm" action="{{ route('roles.store') }}" method="POST">
                    @csrf
                    <input type="hidden" name="edit_id" id="roleEditId">

                    <div class="modal-body">
                        <div class="form-group-modern">
                            <label class="form-label">
                                <i class="fa fa-tag"></i>
                                Role Name
                            </label>
                            <input type="text" name="name" id="roleName" class="form-control"
                                placeholder="Enter role name (e.g., Manager, Admin)" required autocomplete="off">
                            <div class="form-hint">
                                <i class="fa fa-info-circle"></i>
                                Choose a descriptive name that reflects the role's purpose
                            </div>
                        </div>
                    </div>

                    <div class="modal-footer-modern">
                        <button type="button" class="btn btn-cancel" data-bs-dismiss="modal">
                            <i class="fa fa-times me-2"></i>Cancel
                        </button>
                        <button type="submit" class="btn btn-save">
                            <i class="fa fa-check"></i>
                            <span>Save Role</span>
                        </button>
                    </div>
                </form>
            </div>
        </div>
    </div>

    <!-- Edit Permissions Modal -->
    <div class="modal fade" id="permissionModal" tabindex="-1" aria-hidden="true">
        <div class="modal-dialog modal-xl modal-dialog-centered modal-dialog-scrollable">
            <div class="modal-content">
                <div class="modal-header gradient">
                    <div class="d-flex flex-column">
                        <h5 class="modal-title">
                            <i class="fa fa-key"></i>
                            <span>Edit Permissions</span>
                        </h5>
                        <small class="text-white-50 mt-1" id="permRoleName">Role: Super Admin</small>
                    </div>
                    <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                </div>

                {{-- Tab Navigation for Standard vs Cross-Branch Permissions --}}
                <ul class="nav nav-pills px-4 pt-3 pb-2" id="rolePermTabs" role="tablist" style="background:#ffffff;border-bottom:1px solid #e2e8f0;gap:8px;">
                    <li class="nav-item" role="presentation">
                        <button class="nav-link active fw-bold py-2 px-3" id="standard-perms-tab" data-bs-toggle="pill" data-bs-target="#standard-perms-pane" type="button" role="tab" style="border-radius:8px;font-size:13px;">
                            <i class="fa fa-layer-group me-1"></i> Standard Permissions (Home Branch)
                        </button>
                    </li>
                    <li class="nav-item" role="presentation">
                        <button class="nav-link fw-bold py-2 px-3" id="crossbranch-perms-tab" data-bs-toggle="pill" data-bs-target="#crossbranch-perms-pane" type="button" role="tab" style="border-radius:8px;font-size:13px;">
                            <i class="fa fa-globe me-1"></i> Cross-Branch Permissions (Other Branches)
                            <span class="badge bg-primary ms-1" id="crossBranchBadgeCount">0</span>
                        </button>
                    </li>
                </ul>

                <div class="modal-body" style="max-height: 70vh; overflow-y: auto; background: #f8fafc;">
                    <form id="permissionForm" action="{{ route('roles.update.permission') }}" method="POST">
                        @csrf
                        <input type="hidden" name="edit_id" id="permEditId">
                        <input type="hidden" name="name" id="permRoleNameInput">

                        <div class="tab-content" id="rolePermTabContent">
                            <!-- TAB 1: Standard Permissions -->
                            <div class="tab-pane fade show active" id="standard-perms-pane" role="tabpanel">
                                <!-- Quick Visibility Toggles (Top Checkboxes) -->
                                <div class="card border-primary mb-3 shadow-sm">
                                    <div class="card-body py-2 px-3 d-flex flex-wrap align-items-center" style="background:#eff6ff; gap: 16px;">
                                        <span class="fw-bold text-primary small"><i class="fa fa-sliders-h me-1"></i> Quick Access:</span>
                                        <label class="d-inline-flex align-items-center m-0" style="cursor:pointer; gap: 6px;">
                                            <input type="checkbox" class="quick-perm-checkbox" name="permissions[]" value="dashboard.financials" id="quickPermDashboard" style="width:15px; height:15px; cursor:pointer;">
                                            <span class="fw-bold text-dark small">Show Dashboard Financials</span>
                                        </label>
                                        <label class="d-inline-flex align-items-center m-0" style="cursor:pointer; gap: 6px;">
                                            <input type="checkbox" class="quick-perm-checkbox" name="permissions[]" value="sale.create" id="quickPermSaleCreate" style="width:15px; height:15px; cursor:pointer;">
                                            <span class="fw-bold text-dark small">Create New Sale / POS</span>
                                        </label>
                                        <label class="d-inline-flex align-items-center m-0" style="cursor:pointer; gap: 6px;">
                                            <input type="checkbox" class="quick-perm-checkbox" name="permissions[]" value="sale.view.all" id="quickPermSaleViewAll" style="width:15px; height:15px; cursor:pointer;">
                                            <span class="fw-bold text-dark small">View All Sales</span>
                                        </label>
                                        <label class="d-inline-flex align-items-center m-0" style="cursor:pointer; gap: 6px;">
                                            <input type="checkbox" class="quick-perm-checkbox" name="permissions[]" value="purchase.requisition.view" id="quickPermReqView" style="width:15px; height:15px; cursor:pointer;">
                                            <span class="fw-bold text-dark small">Requisition View</span>
                                        </label>
                                        <label class="d-inline-flex align-items-center m-0" style="cursor:pointer; gap: 6px;">
                                            <input type="checkbox" class="quick-perm-checkbox" name="permissions[]" value="purchase.requisition.create" id="quickPermReqCreate" style="width:15px; height:15px; cursor:pointer;">
                                            <span class="fw-bold text-dark small">Requisition Create</span>
                                        </label>
                                        <label class="d-inline-flex align-items-center m-0" style="cursor:pointer; gap: 6px;">
                                            <input type="checkbox" class="quick-perm-checkbox" name="permissions[]" value="purchase.requisition.approve" id="quickPermReqApprove" style="width:15px; height:15px; cursor:pointer;">
                                            <span class="fw-bold text-dark small">Requisition Approve</span>
                                        </label>
                                        <label class="d-inline-flex align-items-center m-0" style="cursor:pointer; gap: 6px;">
                                            <input type="checkbox" class="quick-perm-checkbox" name="permissions[]" value="employee.receipt.view" id="quickPermEmpRecView" style="width:15px; height:15px; cursor:pointer;">
                                            <span class="fw-bold text-dark small">Emp. Receipt View</span>
                                        </label>
                                        <label class="d-inline-flex align-items-center m-0" style="cursor:pointer; gap: 6px;">
                                            <input type="checkbox" class="quick-perm-checkbox" name="permissions[]" value="employee.receipt.create" id="quickPermEmpRecCreate" style="width:15px; height:15px; cursor:pointer;">
                                            <span class="fw-bold text-dark small">Emp. Receipt Create</span>
                                        </label>
                                        <label class="d-inline-flex align-items-center m-0" style="cursor:pointer; gap: 6px;">
                                            <input type="checkbox" class="quick-perm-checkbox" name="permissions[]" value="employee.receipt.view.all" id="quickPermEmpRecAll" style="width:15px; height:15px; cursor:pointer;">
                                            <span class="fw-bold text-dark small">Emp. Receipt View All</span>
                                        </label>
                                        <label class="d-inline-flex align-items-center m-0" style="cursor:pointer; gap: 6px;">
                                            <input type="checkbox" class="quick-perm-checkbox" name="permissions[]" value="employee.receipt.post" id="quickPermEmpRecPost" style="width:15px; height:15px; cursor:pointer;">
                                            <span class="fw-bold text-dark small">Emp. Receipt Post (Accounts)</span>
                                        </label>
                                    </div>
                                </div>
                                <!-- Search and Controls -->
                                <div class="perm-controls-bar d-flex align-items-center mb-3" style="gap:12px;">
                                    <div style="min-width:260px;">
                                        <label class="form-label small mb-1">Module</label>
                                        <div class="perm-search-box">
                                            <i class="fa fa-th-large"></i>
                                            <select id="permModuleSelect" class="form-control" style="width:100%"></select>
                                        </div>
                                    </div>

                                    <div class="perm-search-wrapper flex-grow-1">
                                        <div class="perm-search-box">
                                            <i class="fa fa-search"></i>
                                            <input type="search" id="permSearch" placeholder="Search standard permissions...">
                                        </div>
                                    </div>

                                    <div class="perm-actions-wrapper">
                                        <label class="select-all-toggle">
                                            <input type="checkbox" id="selectAllPerms">
                                            <span class="toggle-label">Select All</span>
                                        </label>
                                        <span class="selected-badge" id="selectedCount">
                                            <i class="fa fa-check-circle"></i>
                                            <span>0 selected</span>
                                        </span>
                                    </div>
                                </div>

                                <!-- Permission Groups Container -->
                                <div id="permissionGroupsContainer">
                                    <!-- Will be populated by JS -->
                                </div>
                            </div>

                            <!-- TAB 2: Cross-Branch Permissions -->
                            <div class="tab-pane fade" id="crossbranch-perms-pane" role="tabpanel">
                                <div class="alert border-0 mb-3" style="background:#dbeafe;color:#1e40af;border-radius:10px;">
                                    <i class="fa fa-info-circle me-2"></i>
                                    <strong>Cross-Branch Permissions:</strong> Grant users with this role access to view / monitor data (stocks, sales, purchases, reports, etc.) across other specific branches.
                                </div>

                                <div class="perm-search-box mb-3">
                                    <i class="fa fa-search"></i>
                                    <input type="search" id="crossBranchSearch" placeholder="Search branch or module...">
                                </div>

                                <div id="crossBranchGroupsContainer">
                                    <!-- Will be populated by JS -->
                                </div>
                            </div>
                        </div>
                    </form>
                </div>
                <div class="modal-footer-modern">
                    <button type="button" class="btn btn-cancel" data-bs-dismiss="modal">
                        <i class="fa fa-times me-2"></i>Cancel
                    </button>
                    <button type="submit" form="permissionForm" class="btn btn-save">
                        <i class="fa fa-check"></i>
                        <span>Save Permissions</span>
                    </button>
                </div>
            </div>
        </div>
    </div>

    <script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
    <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
    <!-- Select2 for module selector -->
    <link href="https://cdn.jsdelivr.net/npm/select2@4.1.0-rc.0/dist/css/select2.min.css" rel="stylesheet" />
    <script src="https://cdn.jsdelivr.net/npm/select2@4.1.0-rc.0/dist/js/select2.min.js"></script>

    <script>
        const allPermissions = @json($allPermissions);
        // Config-based modules for clean grouping
        const permissionModules = @json($permissionModules);
        const branchesList = @json($branches ?? []);
        const crossBranchModules = @json($crossBranchModules ?? []);

        $(document).ready(function() {
            // Initialize module select2 and load modules from server
            var moduleTitleMap = {
                'productbranch.view': 'Branch Wise Product View',
                'branch.wise.product.view': 'Branch Wise Product View'
            };
            function loadModulesIntoSelect() {
                var $sel = $('#permModuleSelect');
                if (!$sel.length) return;
                // init select2
                if (!$sel.hasClass('select2-hidden-accessible')) {
                    $sel.select2({ placeholder: 'Type to search modules', allowClear: true, width: 'resolve', dropdownParent: $('#permissionModal') });
                }
                $sel.empty();

                // Derive module headings from available permissions so dropdown matches permission group headings
                var modulesMap = {};
                allPermissions.forEach(function(p) {
                    var parts = p.name.split('.');
                    var module;
                    if (parts.length > 1) {
                        parts.pop();
                        module = parts.join('.');
                    } else {
                        module = 'General';
                    }
                    modulesMap[module] = true;
                });

                // Also attempt to include server-side modules if available
                try {
                    $.getJSON('{{ route('modules.list') }}')
                        .done(function(res) {
                            (res || []).forEach(function(m) { modulesMap[m] = true; });
                            appendModuleOptions();
                        })
                        .fail(function() {
                            appendModuleOptions();
                        });
                } catch (e) {
                    appendModuleOptions();
                }

                function appendModuleOptions() {
                    var list = Object.keys(modulesMap).sort();
                    list.forEach(function(m) {
                        var title = moduleTitleMap[m] || String(m).replace(/\./g, ' ').replace(/\b\w/g, function(l){ return l.toUpperCase(); });
                        title = title.replace('Hr ', 'HR ');
                        var option = new Option(title, m, false, false);
                        $sel.append(option);
                    });
                    $sel.trigger('change');
                }
            }
            loadModulesIntoSelect();

            // Ensure Select2 dropdown attaches inside the modal when shown
            $('#permissionModal').on('shown.bs.modal', function() {
                var $sel = $('#permModuleSelect');
                if (!$sel.length) return;
                if ($sel.hasClass('select2-hidden-accessible')) {
                    try { $sel.select2('destroy'); } catch (e) { /* ignore */ }
                }
                $sel.select2({ placeholder: 'Type to search modules', allowClear: true, width: 'resolve', dropdownParent: $('#permissionModal') });
            });

            // When module selection changes, show/hide permission groups
            $(document).on('change', '#permModuleSelect', function() {
                var selected = $(this).val() || [];
                if (!selected || selected.length === 0) {
                    $('#permissionGroupsContainer .permission-group').show();
                } else {
                    if (!Array.isArray(selected)) selected = [selected];
                    $('#permissionGroupsContainer .permission-group').each(function() {
                        var module = $(this).data('module');
                        $(this).toggle(selected.includes(module));
                    });
                }
                $('#permSearch').trigger('input');
            });

            // Create Role Button
            $('#createRoleBtn').click(function() {
                $('#roleEditId').val('');
                $('#roleName').val('');
                $('#roleModalTitle').html('<i class="fa fa-user-shield"></i><span>Create New Role</span>');
            });

            // Edit Role Button
            $(document).on('click', '.edit-role-btn', function() {
                var card = $(this).closest('.role-card');
                var id = card.data('role-id');
                var name = card.find('.role-name').text();

                $('#roleEditId').val(id);
                $('#roleName').val(name);
                $('#roleModalTitle').html('<i class="fa fa-pen"></i><span>Edit Role</span>');
                $('#roleModal').modal('show');
            });

            // Role Form Submit
            $('#roleForm').submit(function(e) {
                e.preventDefault();
                $.ajax({
                    url: $(this).attr('action'),
                    type: 'POST',
                    data: new FormData(this),
                    processData: false,
                    contentType: false,
                    success: function(response) {
                        if (response.success) {
                            Swal.fire('Success', response.message || 'Role saved successfully',
                                'success').then(() => location.reload());
                        } else {
                            Swal.fire('Error', response.message || 'Something went wrong',
                                'error');
                        }
                    },
                    error: function(xhr) {
                        Swal.fire('Error', 'Something went wrong', 'error');
                    }
                });
            });

            // Delete Role
            $(document).on('click', '.delete-role-btn', function() {
                var id = $(this).data('id');
                Swal.fire({
                    title: 'Delete Role?',
                    text: 'This action cannot be undone!',
                    icon: 'warning',
                    showCancelButton: true,
                    confirmButtonColor: '#ef4444',
                    confirmButtonText: 'Yes, delete it!'
                }).then((result) => {
                    if (result.isConfirmed) {
                        window.location.href = '{{ url('roles/delete') }}/' + id;
                    }
                });
            });

            // Edit Permissions Button
            $(document).on('click', '.edit-permission-btn', function() {
                var card = $(this).closest('.role-card');
                var id = card.data('role-id');
                var name = card.find('.role-name').text();
                var assignedPerms = card.data('permissions') || [];

                $('#permEditId').val(id);
                $('#permRoleName').text('Role: ' + name);
                $('#permRoleNameInput').val(name);

                // Reset tabs to standard
                $('#standard-perms-tab').tab('show');

                // Clear module select so it does not show a prefilled module
                var $moduleSel = $('#permModuleSelect');
                if ($moduleSel.length) {
                    $moduleSel.val(null).trigger('change');
                }

                // Sync Quick Access checkboxes with the role's currently saved permissions
                $('.quick-perm-checkbox').each(function() {
                    var val = $(this).val();
                    $(this).prop('checked', Array.isArray(assignedPerms) && assignedPerms.includes(val));
                });

                buildPermissionGroups(assignedPerms);
                $('#permissionModal').modal('show');
            });

            // Keep Quick Access checkboxes in sync with the matching module checkboxes below
            $(document).on('change', '.quick-perm-checkbox', function() {
                var val = $(this).val();
                var checked = $(this).is(':checked');
                $('#permissionGroupsContainer input[name="permissions[]"][value="' + val + '"]').prop('checked', checked);
            });
            $(document).on('change', '#permissionGroupsContainer input[name="permissions[]"]', function() {
                var val = $(this).val();
                var checked = $(this).is(':checked');
                $('.quick-perm-checkbox[value="' + val + '"]').prop('checked', checked);
            });


            // Build Permission Groups UI — Standard & Cross-Branch
            function buildPermissionGroups(assignedPerms) {
                var container = $('#permissionGroupsContainer');
                container.empty();

                // Build a lookup: permissionName -> permission object
                var permLookup = {};
                allPermissions.forEach(function(p) { permLookup[p.name] = p; });

                // Track permissions handled by config modules
                var handledPermNames = new Set();

                // Render config-defined modules (clean, with human labels)
                Object.keys(permissionModules).forEach(function(moduleKey) {
                    var moduleDef = permissionModules[moduleKey];
                    var permsInModule = [];

                    Object.keys(moduleDef.permissions).forEach(function(permName) {
                        var permLabel = moduleDef.permissions[permName];
                        var permObj = permLookup[permName] || { id: 'cfg_' + permName.replace(/[^a-zA-Z0-9]/g, '_'), name: permName };
                        permsInModule.push({ obj: permObj, label: permLabel, name: permName });
                        handledPermNames.add(permName);
                    });

                    if (permsInModule.length === 0) return;

                    var checkedCount = permsInModule.filter(p => assignedPerms.includes(p.name)).length;
                    var icon  = moduleDef.icon  || 'fa-folder';
                    var color = moduleDef.color || '#6366f1';
                    var title = moduleDef.label || moduleKey;

                    var html = `
                        <div class="permission-group" data-module="${moduleKey}">
                            <div class="permission-group-header">
                                <div class="module-name">
                                    <span class="module-icon" style="background:${color};"><i class="fa ${icon}"></i></span>
                                    <span style="font-weight:700;">${title}</span>
                                    <span class="badge" style="background:#e2e8f0;color:#475569;">${permsInModule.length}</span>
                                </div>
                                <div class="d-flex align-items-center gap-2">
                                    <span class="badge bg-success module-active-badge">${checkedCount} active</span>
                                    <div class="form-check mb-0">
                                        <input class="form-check-input module-select" type="checkbox" data-module="${moduleKey}" title="Select All ${title}">
                                        <label class="form-check-label small fw-semibold">All</label>
                                    </div>
                                </div>
                            </div>
                            <div class="permission-group-body">
                                <div class="row g-2">
                    `;

                    permsInModule.forEach(function(p) {
                        var checked = assignedPerms.includes(p.name);
                        var action = p.name.split('.').pop();
                        var knownActions = ['view','create','edit','delete','approve','reject','print','export','mark'];
                        var actionClass = knownActions.includes(action) ? action : 'other';

                        html += `
                            <div class="col-12 col-md-6 col-lg-4 col-xl-3 perm-item-wrapper" data-name="${p.name.toLowerCase()} ${p.label.toLowerCase()}">
                                <div class="perm-item ${checked ? 'checked' : ''}" onclick="togglePerm('${p.obj.id}')">
                                    <input type="checkbox" name="permissions[]" value="${p.name}" id="perm-${p.obj.id}" ${checked ? 'checked' : ''} onclick="event.stopPropagation()">
                                    <label for="perm-${p.obj.id}" onclick="event.stopPropagation(); togglePerm('${p.obj.id}')">${p.label}</label>
                                    <span class="perm-action-badge ${actionClass}">${action}</span>
                                </div>
                            </div>
                        `;
                    });

                    html += `</div></div></div>`;
                    container.append(html);
                });

                // Render orphaned permissions (not in any config module)
                var orphaned = allPermissions.filter(p => !handledPermNames.has(p.name));
                if (orphaned.length > 0) {
                    var oChecked = orphaned.filter(p => assignedPerms.includes(p.name)).length;
                    var oHtml = `
                        <div class="permission-group" data-module="__other">
                            <div class="permission-group-header">
                                <div class="module-name">
                                    <span class="module-icon" style="background:#64748b;"><i class="fa fa-ellipsis-h"></i></span>
                                    <span style="font-weight:700;">Other / Legacy</span>
                                    <span class="badge" style="background:#e2e8f0;color:#475569;">${orphaned.length}</span>
                                </div>
                                <div class="d-flex align-items-center gap-2">
                                    <span class="badge bg-success">${oChecked} active</span>
                                    <div class="form-check mb-0">
                                        <input class="form-check-input module-select" type="checkbox" data-module="__other">
                                        <label class="form-check-label small fw-semibold">All</label>
                                    </div>
                                </div>
                            </div>
                            <div class="permission-group-body"><div class="row g-2">
                    `;
                    orphaned.forEach(function(p) {
                        var checked = assignedPerms.includes(p.name);
                        oHtml += `
                            <div class="col-12 col-md-6 col-lg-4 perm-item-wrapper" data-name="${p.name.toLowerCase()}">
                                <div class="perm-item ${checked ? 'checked' : ''}" onclick="togglePerm('${p.id}')">
                                    <input type="checkbox" name="permissions[]" value="${p.name}" id="perm-${p.id}" ${checked ? 'checked' : ''} onclick="event.stopPropagation()">
                                    <label for="perm-${p.id}" onclick="event.stopPropagation(); togglePerm('${p.id}')">${p.name}</label>
                                </div>
                            </div>
                        `;
                    });
                    oHtml += `</div></div></div>`;
                    container.append(oHtml);
                }

                // ── BUILD TAB 2: CROSS-BRANCH GROUPS ──
                var cbContainer = $('#crossBranchGroupsContainer');
                cbContainer.empty();

                if (!branchesList || branchesList.length === 0) {
                    cbContainer.html('<p class="text-muted p-3">No branches available.</p>');
                } else {
                    var cbHtml = '<div class="accordion" id="roleCrossBranchAccordion">';
                    branchesList.forEach(function(branch) {
                        var branchCheckedCount = 0;
                        var branchModulesHtml = '';

                        Object.keys(crossBranchModules).forEach(function(modKey) {
                            var modDef = crossBranchModules[modKey];
                            var modPerms = [];

                            Object.keys(modDef.permissions).forEach(function(permName) {
                                var permLabel = modDef.permissions[permName];
                                var crossPermName = "branch:" + branch.id + ":" + permName;
                                var checked = assignedPerms.includes(crossPermName);
                                if (checked) branchCheckedCount++;

                                modPerms.push({
                                    name: crossPermName,
                                    label: permLabel,
                                    checked: checked,
                                    action: permName.split('.').pop()
                                });
                            });

                            var icon = modDef.icon || 'fa-folder';
                            var color = modDef.color || '#2563eb';
                            var title = modDef.label || modKey;

                            branchModulesHtml += `
                                <div class="permission-group mb-3 border rounded-3 p-3 bg-white" data-cb-module="${modKey}">
                                    <div class="d-flex justify-content-between align-items-center mb-2 pb-2 border-bottom">
                                        <div class="d-flex align-items-center gap-2">
                                            <span class="module-icon" style="background:${color};width:28px;height:28px;border-radius:6px;display:flex;align-items:center;justify-content:center;color:white;font-size:12px;"><i class="fa ${icon}"></i></span>
                                            <span class="fw-bold" style="font-size:13px;">${title}</span>
                                        </div>
                                        <label class="form-check-label small fw-semibold cursor-pointer mb-0">
                                            <input type="checkbox" class="form-check-input cb-mod-select" data-branch="${branch.id}" data-mod="${modKey}">
                                            All
                                        </label>
                                    </div>
                                    <div class="row g-2">
                            `;

                            modPerms.forEach(function(p) {
                                var knownActions = ['view','create','edit','delete','print','export','ledger','report'];
                                var actionClass = knownActions.includes(p.action) ? p.action : 'other';
                                var safeId = 'cb_' + branch.id + '_' + p.name.replace(/[^a-zA-Z0-9]/g, '_');

                                branchModulesHtml += `
                                    <div class="col-12 col-md-6 col-lg-4 perm-item-wrapper" data-name="${p.name.toLowerCase()} ${p.label.toLowerCase()} ${branch.name.toLowerCase()}">
                                        <div class="perm-item ${p.checked ? 'checked' : ''}" onclick="toggleCbPerm('${safeId}')">
                                            <input type="checkbox" name="permissions[]" value="${p.name}" id="${safeId}" class="cb-perm-input" data-branch="${branch.id}" data-mod="${modKey}" ${p.checked ? 'checked' : ''} onclick="event.stopPropagation()">
                                            <label for="${safeId}" onclick="event.stopPropagation(); toggleCbPerm('${safeId}')">${p.label}</label>
                                            <span class="perm-action-badge ${actionClass}">${p.action}</span>
                                        </div>
                                    </div>
                                `;
                            });

                            branchModulesHtml += `</div></div>`;
                        });

                        cbHtml += `
                            <div class="accordion-item mb-3" style="border:1px solid #e2e8f0;border-radius:12px;overflow:hidden;box-shadow:0 2px 4px rgba(0,0,0,0.02);">
                                <h2 class="accordion-header" id="cbHeading_${branch.id}">
                                    <button class="accordion-button ${branchCheckedCount > 0 ? '' : 'collapsed'} py-3 px-4 fw-bold" type="button" data-bs-toggle="collapse" data-bs-target="#cbCollapse_${branch.id}" style="background:#f8fafc;font-size:14px;color:#1e293b;">
                                        <span class="badge bg-primary me-2">🏢</span>
                                        <span>${branch.name}</span>
                                        <span class="ms-auto badge ${branchCheckedCount > 0 ? 'bg-success text-white' : 'bg-white text-muted border'} me-3 cb-branch-active-count" id="cbActiveCount_${branch.id}">${branchCheckedCount} active</span>
                                    </button>
                                </h2>
                                <div id="cbCollapse_${branch.id}" class="accordion-collapse collapse ${branchCheckedCount > 0 ? 'show' : ''}" data-bs-parent="#roleCrossBranchAccordion">
                                    <div class="accordion-body p-3" style="background:#f8fafc;">
                                        <div class="d-flex justify-content-between align-items-center mb-3 pb-2 border-bottom bg-white p-2 rounded">
                                            <span class="text-muted small fw-semibold"><i class="fa fa-info-circle me-1 text-primary"></i>Permissions for <strong>${branch.name}</strong></span>
                                            <label class="form-check-label small fw-bold d-flex align-items-center gap-1 cursor-pointer mb-0">
                                                <input class="form-check-input cb-branch-all-toggle" type="checkbox" data-branch="${branch.id}">
                                                Select All for this Branch
                                            </label>
                                        </div>
                                        ${branchModulesHtml}
                                    </div>
                                </div>
                            </div>
                        `;
                    });
                    cbHtml += '</div>';
                    cbContainer.html(cbHtml);
                }

                // togglePerm global helper
                window.togglePerm = function(id) {
                    var checkbox = $('#perm-' + id);
                    checkbox.prop('checked', !checkbox.prop('checked')).trigger('change');
                };

                window.toggleCbPerm = function(safeId) {
                    var checkbox = $('#' + safeId);
                    checkbox.prop('checked', !checkbox.prop('checked')).trigger('change');
                };

                updateSelectedCount();
                updateModuleSelectStates();
            }


            // Update selected count
            function updateSelectedCount() {
                var standardCount = $('#permissionGroupsContainer input[type="checkbox"][name="permissions[]"]:checked').length;
                var cbCount = $('#crossBranchGroupsContainer input[type="checkbox"][name="permissions[]"]:checked').length;
                var totalCount = standardCount + cbCount;

                $('#selectedCount span').text(totalCount + ' selected');
                $('#crossBranchBadgeCount').text(cbCount);

                // Update branch-specific active count badges
                branchesList.forEach(function(branch) {
                    var bChecked = $('#crossBranchGroupsContainer .cb-perm-input[data-branch="' + branch.id + '"]:checked').length;
                    var bTotal = $('#crossBranchGroupsContainer .cb-perm-input[data-branch="' + branch.id + '"]').length;
                    var badge = $('#cbActiveCount_' + branch.id);
                    badge.text(bChecked + ' active');
                    if (bChecked > 0) {
                        badge.removeClass('bg-white text-muted border').addClass('bg-success text-white');
                    } else {
                        badge.removeClass('bg-success text-white').addClass('bg-white text-muted border');
                    }

                    var bToggle = $('.cb-branch-all-toggle[data-branch="' + branch.id + '"]');
                    if (bChecked === 0) {
                        bToggle.prop('checked', false).prop('indeterminate', false);
                    } else if (bChecked === bTotal) {
                        bToggle.prop('checked', true).prop('indeterminate', false);
                    } else {
                        bToggle.prop('checked', false).prop('indeterminate', true);
                    }
                });
            }

            // Update module select states
            function updateModuleSelectStates() {
                $('#permissionGroupsContainer .permission-group').each(function() {
                    var total = $(this).find('input[name="permissions[]"]').length;
                    var checked = $(this).find('input[name="permissions[]"]:checked').length;
                    var $select = $(this).find('.module-select');
                    var $badge = $(this).find('.module-active-badge');

                    if ($badge.length) {
                        $badge.text(checked + ' active');
                        if (checked > 0) {
                            $badge.removeClass('bg-secondary').addClass('bg-success');
                        } else {
                            $badge.removeClass('bg-success').addClass('bg-secondary');
                        }
                    }

                    if (checked === 0) {
                        $select.prop('checked', false).prop('indeterminate', false);
                    } else if (checked === total) {
                        $select.prop('checked', true).prop('indeterminate', false);
                    } else {
                        $select.prop('checked', false).prop('indeterminate', true);
                    }
                });

                var totalStandard = $('#permissionGroupsContainer input[name="permissions[]"]').length;
                var totalStandardChecked = $('#permissionGroupsContainer input[name="permissions[]"]:checked').length;
                var $selectAllHeader = $('#selectAllPerms');
                if (totalStandardChecked === 0) {
                    $selectAllHeader.prop('checked', false).prop('indeterminate', false);
                } else if (totalStandardChecked === totalStandard) {
                    $selectAllHeader.prop('checked', true).prop('indeterminate', false);
                } else {
                    $selectAllHeader.prop('checked', false).prop('indeterminate', true);
                }
            }

            // Permission checkbox change (standard or cross-branch)
            $(document).on('change', 'input[name="permissions[]"]', function() {
                $(this).closest('.perm-item').toggleClass('checked', $(this).is(':checked'));
                updateSelectedCount();
                updateModuleSelectStates();
            });

            // Module select all (standard)
            $(document).on('change', '.module-select', function() {
                var checked = $(this).is(':checked');
                $(this).closest('.permission-group').find('input[name="permissions[]"]').prop('checked',
                    checked).each(function() {
                    $(this).closest('.perm-item').toggleClass('checked', checked);
                });
                updateSelectedCount();
            });

            // Cross-branch module select all
            $(document).on('change', '.cb-mod-select', function() {
                var branchId = $(this).data('branch');
                var modKey = $(this).data('mod');
                var checked = $(this).is(':checked');

                var perms = $('#crossBranchGroupsContainer .cb-perm-input[data-branch="' + branchId + '"][data-mod="' + modKey + '"]');
                perms.prop('checked', checked).each(function() {
                    $(this).closest('.perm-item').toggleClass('checked', checked);
                });
                updateSelectedCount();
            });

            // Cross-branch branch select all
            $(document).on('change', '.cb-branch-all-toggle', function() {
                var branchId = $(this).data('branch');
                var checked = $(this).is(':checked');

                var perms = $('#crossBranchGroupsContainer .cb-perm-input[data-branch="' + branchId + '"]');
                perms.prop('checked', checked).each(function() {
                    $(this).closest('.perm-item').toggleClass('checked', checked);
                });
                $('.cb-mod-select[data-branch="' + branchId + '"]').prop('checked', checked);
                updateSelectedCount();
            });

            // Select all permissions (Standard tab)
            $('#selectAllPerms').change(function() {
                var checked = $(this).is(':checked');
                $('#permissionGroupsContainer input[name="permissions[]"]').prop('checked', checked).each(
                    function() {
                        $(this).closest('.perm-item').toggleClass('checked', checked);
                    });
                updateSelectedCount();
                updateModuleSelectStates();
            });

            // Search permissions (Standard tab)
            $('#permSearch').on('input', function() {
                var q = $(this).val().toLowerCase();
                $('#permissionGroupsContainer .perm-item-wrapper').each(function() {
                    var name = $(this).data('name') || '';
                    $(this).toggle(name.indexOf(q) !== -1);
                });
            });

            // Search cross-branch permissions
            $('#crossBranchSearch').on('input', function() {
                var q = $(this).val().toLowerCase();
                $('#crossBranchGroupsContainer .perm-item-wrapper').each(function() {
                    var name = $(this).data('name') || '';
                    $(this).toggle(name.indexOf(q) !== -1);
                });
            });

            // Role search
            $('#roleSearch').on('input', function() {
                var q = $(this).val().toLowerCase();
                $('.role-card').each(function() {
                    var name = $(this).data('name') || '';
                    var perms = JSON.stringify($(this).data('permissions') || []).toLowerCase();
                    var cardText = $(this).text().toLowerCase();
                    $(this).toggle(name.indexOf(q) !== -1 || perms.indexOf(q) !== -1 || cardText.indexOf(q) !== -1);
                });
            });

            // Refresh button
            $('#refreshBtn').click(function() {
                location.reload();
            });

            // Permission form submit
            $('#permissionForm').submit(function(e) {
                e.preventDefault();
                var btn = $(this).find('button[type="submit"]');
                var originalContent = btn.html();

                btn.prop('disabled', true).html('<i class="fa fa-spinner fa-spin"></i> Saving...');

                $.ajax({
                    url: $(this).attr('action'),
                    type: 'POST',
                    data: $(this).serialize(),
                    success: function(response) {
                        Swal.fire('Success', 'Permissions updated successfully', 'success')
                            .then(() => location.reload());
                    },
                    error: function() {
                        Swal.fire('Error', 'Something went wrong', 'error');
                        btn.prop('disabled', false).html(originalContent);
                    }
                });
            });
        });
    </script>

    @if (session('success'))
        <script>
            Swal.fire({
                icon: 'success',
                title: 'Success',
                text: "{{ session('success') }}",
                timer: 2000,
                showConfirmButton: false
            });
        </script>
    @endif

@endsection
