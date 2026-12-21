<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class EmployeeLedger extends Model
{
    use HasFactory;

    protected $fillable = [
        'employee_id',
        'branch_id',
        'reference_id',
        'transaction_type',
        'transaction_date',
        'description',
        'debit',
        'credit',
        'running_balance',
        'created_by',
    ];

    protected $casts = [
        'transaction_date' => 'date',
        'debit'            => 'decimal:2',
        'credit'           => 'decimal:2',
        'running_balance'  => 'decimal:2',
    ];

    public function employee()
    {
        return $this->belongsTo(SalesOfficer::class, 'employee_id');
    }

    public function branch()
    {
        return $this->belongsTo(Branch::class, 'branch_id');
    }

    public static function recalculateBalance(int $employeeId): float
    {
        $entries = self::where('employee_id', $employeeId)
            ->orderBy('transaction_date', 'asc')
            ->orderBy('id', 'asc')
            ->get();

        $balance = 0.0;
        foreach ($entries as $entry) {
            $balance += ((float) $entry->debit - (float) $entry->credit);
            if (abs((float) $entry->running_balance - $balance) > 0.001) {
                $entry->running_balance = $balance;
                $entry->save();
            }
        }
        return $balance;
    }
}
