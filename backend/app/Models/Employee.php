<?php

namespace App\Models;

use Database\Factories\EmployeeFactory;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Employee extends Model
{
    /** @use HasFactory<EmployeeFactory> */
    use HasFactory;

    public const HIGHLIGHT_AFTER_YEARS = 5;

    public const DEPARTMENTS = [
        'Design',
        'Engineering',
        'Finance',
        'Marketing',
        'Operations',
        'People',
        'Product',
        'Sales',
    ];

    protected $fillable = [
        'name',
        'email',
        'phone',
        'job_title',
        'department',
        'joined_on',
        'is_active',
    ];

    protected $attributes = [
        'is_active' => true,
    ];

    protected function casts(): array
    {
        return [
            'joined_on' => 'date',
            'is_active' => 'boolean',
        ];
    }

    protected static function booted(): void
    {
        static::created(function (Employee $employee): void {
            $employee->employee_code = sprintf('ZY-%04d', $employee->id);
            $employee->saveQuietly();
        });
    }

    /**
     * Spec R2: active AND strictly more than five completed years.
     * On the fifth anniversary itself the employee is not highlighted yet.
     */
    public function isHighlighted(): bool
    {
        return $this->is_active
            && $this->joined_on->copy()->addYearsNoOverflow(self::HIGHLIGHT_AFTER_YEARS)->lt(today());
    }

    /** @return array{years: int, months: int} */
    public function tenure(): array
    {
        $interval = $this->joined_on->diff(today());

        return ['years' => $interval->y, 'months' => $interval->m];
    }
}
