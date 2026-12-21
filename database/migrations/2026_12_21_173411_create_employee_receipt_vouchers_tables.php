<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * Run the migrations.
     */
    public function up(): void
    {
        if (!Schema::hasTable('employee_receipt_vouchers')) {
            Schema::create('employee_receipt_vouchers', function (Blueprint $table) {
                $table->id();
                $table->string('voucher_no', 50)->unique();
                $table->unsignedBigInteger('branch_id')->nullable()->index();
                $table->unsignedBigInteger('employee_id')->index();
                $table->unsignedBigInteger('customer_id')->index();
                $table->date('collection_date')->index();
                $table->string('collection_time', 20)->nullable();
                $table->enum('payment_mode', ['cash', 'cheque', 'pdc', 'online'])->default('cash');
                $table->string('instrument_no', 100)->nullable();
                $table->date('instrument_date')->nullable();
                $table->decimal('amount', 15, 2)->default(0);
                $table->enum('status', ['pending', 'posted', 'rejected'])->default('pending')->index();
                $table->unsignedBigInteger('account_id')->nullable();
                $table->unsignedBigInteger('receipt_voucher_id')->nullable();
                $table->text('remarks')->nullable();
                $table->unsignedBigInteger('created_by')->nullable();
                $table->unsignedBigInteger('posted_by')->nullable();
                $table->timestamp('posted_at')->nullable();
                $table->text('rejection_reason')->nullable();
                $table->timestamps();
            });
        }

        if (!Schema::hasTable('employee_ledgers')) {
            Schema::create('employee_ledgers', function (Blueprint $table) {
                $table->id();
                $table->unsignedBigInteger('employee_id')->index();
                $table->unsignedBigInteger('branch_id')->nullable()->index();
                $table->unsignedBigInteger('reference_id')->nullable()->index();
                $table->string('transaction_type', 50)->default('collection'); // collection, settlement, reversal
                $table->date('transaction_date')->index();
                $table->string('description', 500)->nullable();
                $table->decimal('debit', 15, 2)->default(0);
                $table->decimal('credit', 15, 2)->default(0);
                $table->decimal('running_balance', 15, 2)->default(0);
                $table->unsignedBigInteger('created_by')->nullable();
                $table->timestamps();
            });
        }

        $perms = [
            'employee.receipt.view',
            'employee.receipt.create',
            'employee.receipt.view.all',
            'employee.receipt.post',
        ];
        foreach ($perms as $name) {
            \Spatie\Permission\Models\Permission::firstOrCreate(['name' => $name, 'guard_name' => 'web']);
        }
        foreach (['super admin', 'admin', 'Super Admin'] as $roleName) {
            $role = \Spatie\Permission\Models\Role::where('name', $roleName)->first();
            if ($role) {
                $role->givePermissionTo($perms);
            }
        }
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('employee_ledgers');
        Schema::dropIfExists('employee_receipt_vouchers');
        \Spatie\Permission\Models\Permission::whereIn('name', [
            'employee.receipt.view',
            'employee.receipt.create',
            'employee.receipt.view.all',
            'employee.receipt.post',
        ])->delete();
    }
};
