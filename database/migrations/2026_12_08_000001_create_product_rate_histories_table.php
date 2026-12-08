<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        if (!Schema::hasTable('product_rate_histories')) {
            Schema::create('product_rate_histories', function (Blueprint $table) {
                $table->id();
                $table->unsignedBigInteger('product_id')->index();
                $table->unsignedBigInteger('branch_id')->nullable()->index();
                $table->decimal('wholesale_rate', 15, 2)->default(0);
                $table->decimal('purchase_rate', 15, 2)->default(0);
                $table->decimal('old_wholesale_rate', 15, 2)->nullable();
                $table->decimal('old_purchase_rate', 15, 2)->nullable();
                $table->string('source_type', 50)->default('product_edit');
                $table->string('reference_no', 100)->nullable();
                $table->unsignedBigInteger('changed_by')->nullable();
                $table->timestamp('changed_at')->useCurrent()->index();
                $table->timestamps();
            });
        }
    }

    public function down(): void
    {
        Schema::dropIfExists('product_rate_histories');
    }
};
