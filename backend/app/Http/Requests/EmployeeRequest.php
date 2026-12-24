<?php

namespace App\Http\Requests;

use App\Models\Employee;
use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Support\Str;
use Illuminate\Validation\Rule;

/** Validates both create and update; the API always takes the full employee. */
class EmployeeRequest extends FormRequest
{
    protected function prepareForValidation(): void
    {
        // Normalise first so the unique check cannot be bypassed by letter case.
        if (is_string($this->input('email'))) {
            $this->merge(['email' => Str::lower($this->input('email'))]);
        }
    }

    public function rules(): array
    {
        return [
            'name' => ['required', 'string', 'max:100'],
            'email' => [
                'required', 'string', 'email', 'max:255',
                Rule::unique('employees', 'email')->ignore($this->route('employee')),
            ],
            'phone' => ['nullable', 'string', 'max:20', 'regex:/^[0-9+() -]+$/'],
            'job_title' => ['required', 'string', 'max:100'],
            'department' => ['required', 'string', Rule::in(Employee::DEPARTMENTS)],
            'joined_on' => ['required', 'date_format:Y-m-d', 'before_or_equal:today'],
            'is_active' => ['sometimes', 'required', 'boolean'],
        ];
    }

    public function messages(): array
    {
        return [
            'email.unique' => 'Another employee already uses this email.',
            'phone.regex' => 'Use only digits, spaces and + - ( ).',
            'joined_on.before_or_equal' => 'The joining date cannot be in the future.',
        ];
    }
}
