<?php

declare(strict_types=1);

namespace Tests\Unit\Modules\Employee;

use App\Modules\Employee\Models\Employee;
use App\Modules\Employee\Services\EmployeeTenurePolicy;
use Carbon\CarbonImmutable;
use PHPUnit\Framework\Attributes\DataProvider;
use Tests\TestCase;

/**
 * The spec §2 table, row by row, against the pure policy. No database: models are built in memory.
 */
final class EmployeeTenurePolicyTest extends TestCase
{
    private EmployeeTenurePolicy $policy;

    protected function setUp(): void
    {
        parent::setUp();
        $this->policy = new EmployeeTenurePolicy;
    }

    /** @return array<string, array{string, bool, string, bool}> joined, active, today, highlighted */
    public static function highlightCases(): array
    {
        return [
            'active, 7 years' => ['2019-12-09', true, '2026-12-09', true],
            'active, exactly 5 years' => ['2021-12-09', true, '2026-12-09', false],
            'active, 5 years + 1 day' => ['2021-12-08', true, '2026-12-09', true],
            'active, 2 years' => ['2024-12-09', true, '2026-12-09', false],
            'inactive, 10 years' => ['2016-12-09', false, '2026-12-09', false],
            'joining date in the future' => ['2027-01-09', true, '2026-12-09', false],
            'exactly 5 years, late in the day' => ['2021-12-09', true, '2026-12-09 23:59:59', false],
            'joined 29 Feb, on 28 Feb five years on' => ['2020-02-29', true, '2025-02-28', false],
            'joined 29 Feb, on 1 Mar five years on' => ['2020-02-29', true, '2025-03-01', true],
            'today is 29 Feb, joined 5 years + 1 day ago' => ['2023-02-28', true, '2028-02-29', true],
            'today is 29 Feb, joined under 5 years ago' => ['2023-03-01', true, '2028-02-29', false],
        ];
    }

    #[DataProvider('highlightCases')]
    public function test_is_highlighted(string $joined, bool $active, string $today, bool $expected): void
    {
        $employee = $this->employee($joined, $active);

        $this->assertSame($expected, $this->policy->isHighlighted($employee, CarbonImmutable::parse($today)));
    }

    /** @return array<string, array{string, string, int}> joined, today, years */
    public static function yearsCases(): array
    {
        return [
            'exactly 5 years' => ['2021-12-09', '2026-12-09', 5],
            'one day short of 5 years' => ['2021-12-10', '2026-12-09', 4],
            'five and a half years' => ['2021-06-09', '2026-12-09', 5],
            'joined today' => ['2026-12-09', '2026-12-09', 0],
            'joining date in the future' => ['2027-01-09', '2026-12-09', 0],
        ];
    }

    #[DataProvider('yearsCases')]
    public function test_years_of_service(string $joined, string $today, int $expected): void
    {
        $employee = $this->employee($joined, true);

        $this->assertSame($expected, $this->policy->yearsOfService($employee, CarbonImmutable::parse($today)));
    }

    public function test_five_and_a_half_years_shows_5_years_but_is_highlighted(): void
    {
        // Why the rule compares dates: whole years round 5.5 down to 5, yet the employee has more than 5 years.
        $employee = $this->employee('2021-06-09', true);
        $today = CarbonImmutable::parse('2026-12-09');

        $this->assertSame(5, $this->policy->yearsOfService($employee, $today));
        $this->assertTrue($this->policy->isHighlighted($employee, $today));
    }

    public function test_the_cutoff_is_today_minus_5_years_at_midnight_also_on_29_february(): void
    {
        $this->assertSame('2021-12-11 00:00:00', $this->policy->highlightCutoff(CarbonImmutable::parse('2026-12-11 15:30'))->toDateTimeString());
        // 28 Feb 2023 has passed 5 years on 29 Feb 2028; 1 Mar 2023 hasn't yet.
        $this->assertSame('2023-03-01', $this->policy->highlightCutoff(CarbonImmutable::parse('2028-02-29'))->toDateString());
    }

    private function employee(string $joiningDate, bool $isActive): Employee
    {
        return new Employee(['joining_date' => $joiningDate, 'is_active' => $isActive]);
    }
}
