<?php

namespace Database\Seeders;

use App\Models\Employee;
use Illuminate\Database\Seeder;

class EmployeeSeeder extends Seeder
{
    /**
     * Fictional sample data. Joining dates are relative to today, so the
     * boundary cases of the five-year rule stay visible whenever this runs.
     */
    public function run(): void
    {
        $today = today();

        // name, job title, department, joined on, active
        $people = [
            ['Ananya Rao', 'Engineering Manager', 'Engineering', $today->copy()->subMonths(117), true],
            ['Rohan Mehta', 'Principal Engineer', 'Engineering', $today->copy()->subMonths(100), true],
            ['Priya Nair', 'Head of Design', 'Design', $today->copy()->subMonths(88), true],
            ['Karthik Iyer', 'Finance Director', 'Finance', $today->copy()->subMonths(134), true],
            ['Fatima Sheikh', 'Operations Lead', 'Operations', $today->copy()->subMonths(73), true],
            ['Daniel Thomas', 'Senior Account Executive', 'Sales', $today->copy()->subMonths(66), true],
            // Boundary: one day past five years, highlighted.
            ['Meera Joshi', 'Product Manager', 'Product', $today->copy()->subYearsNoOverflow(5)->subDay(), true],
            // Boundary: exactly five years, not highlighted until tomorrow.
            ['Arjun Reddy', 'Backend Engineer', 'Engineering', $today->copy()->subYearsNoOverflow(5), true],
            // More than five years but inactive: never highlighted.
            ['Sunita Patil', 'HR Business Partner', 'People', $today->copy()->subMonths(109), false],
            ['Vikram Singh', 'Regional Sales Head', 'Sales', $today->copy()->subMonths(81), false],
            ['Ishita Banerjee', 'Product Designer', 'Design', $today->copy()->subMonths(38), true],
            ['Nikhil Verma', 'Flutter Developer', 'Engineering', $today->copy()->subMonths(26), true],
            ['Sara Khan', 'Marketing Specialist', 'Marketing', $today->copy()->subMonths(45), true],
            ['Aditya Kulkarni', 'Financial Analyst', 'Finance', $today->copy()->subMonths(14), true],
            ['Lakshmi Menon', 'Talent Partner', 'People', $today->copy()->subMonths(52), true],
            ['Joel Fernandes', 'Content Strategist', 'Marketing', $today->copy()->subMonths(19), false],
            ['Tara Kapoor', 'Associate Product Manager', 'Product', $today->copy()->subMonths(7), true],
            ['Dev Malhotra', 'Support Specialist', 'Operations', $today->copy()->subMonths(2), true],
        ];

        foreach ($people as $index => [$name, $jobTitle, $department, $joinedOn, $active]) {
            // Keyed by email so running the seeder twice does not duplicate anyone.
            Employee::firstOrCreate(
                ['email' => str($name)->lower()->replace(' ', '.').'@example.com'],
                [
                    'name' => $name,
                    'phone' => sprintf('+91 90000 %05d', $index + 1),
                    'job_title' => $jobTitle,
                    'department' => $department,
                    'joined_on' => $joinedOn,
                    'is_active' => $active,
                ],
            );
        }
    }
}
