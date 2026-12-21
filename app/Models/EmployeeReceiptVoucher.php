<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class EmployeeReceiptVoucher extends Model
{
    use HasFactory;

    protected $fillable = [
        'voucher_no',
        'branch_id',
        'employee_id',
        'customer_id',
        'collection_date',
        'collection_time',
        'payment_mode',
        'instrument_no',
        'instrument_date',
        'amount',
        'status',
        'account_id',
        'receipt_voucher_id',
        'remarks',
        'created_by',
        'posted_by',
        'posted_at',
        'rejection_reason',
    ];

    protected $casts = [
        'collection_date' => 'date',
        'instrument_date' => 'date',
        'posted_at'       => 'datetime',
        'amount'          => 'decimal:2',
    ];

    public static function generateVoucherNo(): string
    {
        $lastId = (int) self::max('id') + 1;
        return 'ERV-' . str_pad($lastId, 5, '0', STR_PAD_LEFT);
    }

    public function employee()
    {
        return $this->belongsTo(SalesOfficer::class, 'employee_id');
    }

    public function customer()
    {
        return $this->belongsTo(Customer::class, 'customer_id');
    }

    public function branch()
    {
        return $this->belongsTo(Branch::class, 'branch_id');
    }

    public function account()
    {
        return $this->belongsTo(Account::class, 'account_id');
    }

    public function creator()
    {
        return $this->belongsTo(User::class, 'created_by');
    }

    public function poster()
    {
        return $this->belongsTo(User::class, 'posted_by');
    }

    public function receiptVoucher()
    {
        return $this->belongsTo(ReceiptsVoucher::class, 'receipt_voucher_id');
    }
}
