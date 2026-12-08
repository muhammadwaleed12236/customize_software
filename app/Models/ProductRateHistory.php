<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class ProductRateHistory extends Model
{
    protected $table = 'product_rate_histories';

    protected $guarded = [];

    protected $casts = [
        'wholesale_rate'     => 'float',
        'purchase_rate'      => 'float',
        'old_wholesale_rate' => 'float',
        'old_purchase_rate'  => 'float',
        'changed_at'         => 'datetime',
    ];

    public function product()
    {
        return $this->belongsTo(Product::class, 'product_id');
    }

    public function branch()
    {
        return $this->belongsTo(Branch::class, 'branch_id');
    }

    public function changedByUser()
    {
        return $this->belongsTo(User::class, 'changed_by');
    }
}
