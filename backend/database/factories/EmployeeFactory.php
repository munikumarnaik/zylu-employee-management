<?php

namespace Database\Factories;

use App\Models\Employee;
use Illuminate\Database\Eloquent\Factories\Factory;

/** @extends Factory<Employee> */
class EmployeeFactory extends Factory
{
    public function definition(): array
    {
        return [
            'name' => fake()->name(),
            'email' => fake()->unique()->safeEmail(),
            'phone' => '+91 90000 00000',
            'job_title' => 'Software Engineer',
            'department' => fake()->randomElement(Employee::DEPARTMENTS),
            'joined_on' => '2024-01-15',
            'is_active' => true,
        ];
    }
}
