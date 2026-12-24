<?php

namespace Tests\Feature;

use App\Models\Employee;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Carbon;
use PHPUnit\Framework\Attributes\DataProvider;
use Tests\TestCase;

/** Requirement IDs refer to specs/SPEC.md. */
class EmployeeApiTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        Carbon::setTestNow('2026-12-24 15:30:00');
    }

    private function payload(array $overrides = []): array
    {
        return [
            'name' => 'Asha Pillai',
            'email' => 'asha@example.com',
            'phone' => '+91 98765 43210',
            'job_title' => 'QA Engineer',
            'department' => 'Engineering',
            'joined_on' => '2020-06-01',
            'is_active' => true,
            ...$overrides,
        ];
    }

    public static function highlightCases(): array
    {
        return [
            'active, one day past five years' => ['2026-12-24 15:30:00', '2021-12-23', true, true],
            'active, exactly five years' => ['2026-12-24 15:30:00', '2021-12-24', true, false],
            'exactly five years, last second of the day' => ['2026-12-24 23:59:59', '2021-12-24', true, false],
            'active, one day short' => ['2026-12-24 15:30:00', '2021-12-25', true, false],
            'inactive, long serving' => ['2026-12-24 15:30:00', '2015-01-01', false, false],
            'leap day joiner on the anniversary' => ['2025-02-28 12:00:00', '2020-02-29', true, false],
            'leap day joiner the day after' => ['2025-03-01 12:00:00', '2020-02-29', true, true],
        ];
    }

    #[DataProvider('highlightCases')]
    public function test_r2_highlight_rule(string $now, string $joinedOn, bool $active, bool $expected): void
    {
        Carbon::setTestNow($now);
        $employee = Employee::factory()->create(['joined_on' => $joinedOn, 'is_active' => $active]);

        $this->getJson("/api/employees/{$employee->id}")
            ->assertOk()
            ->assertJsonPath('data.is_highlighted', $expected);
    }

    public function test_r1_and_r6_list_returns_everyone_with_summary(): void
    {
        Employee::factory()->create(['name' => 'Zoya', 'joined_on' => '2018-01-01']);
        Employee::factory()->create(['name' => 'Amit', 'joined_on' => '2025-01-01']);
        Employee::factory()->create(['name' => 'Bina', 'joined_on' => '2018-01-01', 'is_active' => false]);

        $this->getJson('/api/employees')
            ->assertOk()
            ->assertJsonPath('data.*.name', ['Amit', 'Bina', 'Zoya'])
            ->assertJsonPath('meta.summary', [
                'total' => 3, 'active' => 2, 'inactive' => 1, 'highlighted' => 1,
            ])
            ->assertJsonPath('meta.departments', Employee::DEPARTMENTS);
    }

    public function test_r4_create(): void
    {
        $response = $this->postJson('/api/employees', $this->payload(['email' => 'Asha@Example.com']))
            ->assertCreated()
            ->assertJsonPath('data.email', 'asha@example.com')
            ->assertJsonPath('data.joined_on', '2020-06-01')
            ->assertJsonPath('data.tenure', ['years' => 6, 'months' => 6])
            ->assertJsonPath('data.is_highlighted', true);

        // Built from the real id: MySQL does not reset ids between tests.
        $code = sprintf('ZY-%04d', $response->json('data.id'));
        $response->assertJsonPath('data.employee_code', $code);
        $this->assertDatabaseHas('employees', ['employee_code' => $code, 'name' => 'Asha Pillai']);
    }

    public function test_new_employees_default_to_active(): void
    {
        $payload = $this->payload();
        unset($payload['is_active']);

        $this->postJson('/api/employees', $payload)->assertCreated()->assertJsonPath('data.is_active', true);
    }

    public function test_r4_update_can_keep_own_email_and_recalculates_highlight(): void
    {
        $employee = Employee::factory()->create(['email' => 'asha@example.com']);

        $this->putJson("/api/employees/{$employee->id}", $this->payload(['is_active' => false]))
            ->assertOk()
            ->assertJsonPath('data.name', 'Asha Pillai')
            ->assertJsonPath('data.is_highlighted', false);
    }

    public function test_r4_delete(): void
    {
        $employee = Employee::factory()->create();

        $this->deleteJson("/api/employees/{$employee->id}")->assertNoContent();
        $this->assertDatabaseCount('employees', 0);
        $this->getJson("/api/employees/{$employee->id}")
            ->assertNotFound()
            ->assertExactJson(['message' => 'Employee not found.']);
    }

    public static function invalidFields(): array
    {
        return [
            'blank name' => ['name', '   '],
            'long name' => ['name', str_repeat('a', 101)],
            'malformed email' => ['email', 'not-an-email'],
            'email taken, different case' => ['email', 'TAKEN@example.com'],
            'letters in phone' => ['phone', 'call me'],
            'unknown department' => ['department', 'Wizardry'],
            'future joining date' => ['joined_on', '2026-12-25'],
            'impossible date' => ['joined_on', '2025-02-30'],
            'non-boolean status' => ['is_active', 'maybe'],
        ];
    }

    #[DataProvider('invalidFields')]
    public function test_r7_rejects_invalid_input(string $field, string $value): void
    {
        Employee::factory()->create(['email' => 'taken@example.com']);

        $this->postJson('/api/employees', $this->payload([$field => $value]))
            ->assertUnprocessable()
            ->assertOnlyJsonValidationErrors($field);
        $this->assertDatabaseCount('employees', 1);
    }

    public function test_seeder_is_repeatable(): void
    {
        $this->seed();
        $this->seed();

        $this->getJson('/api/employees')->assertJsonPath('meta.summary', [
            'total' => 18, 'active' => 15, 'inactive' => 3, 'highlighted' => 7,
        ]);
    }
}
