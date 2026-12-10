<?php

declare(strict_types=1);

namespace App\Modules\Employee\Database\Seeders;

use App\Modules\Employee\DTO\EmployeeData;
use App\Modules\Employee\Repositories\Contracts\EmployeeRepositoryInterface;
use Carbon\CarbonImmutable;
use Illuminate\Database\Seeder;
use Illuminate\Support\Str;

/**
 * Demo employees covering every case of the spec §2 table, each with its user. Dates are relative
 * to today, so the edge cases stay correct on whatever day a reviewer runs the seeder.
 */
final class EmployeeSeeder extends Seeder
{
    public function run(EmployeeRepositoryInterface $employees): void
    {
        $today = CarbonImmutable::today();

        // [name, designation, department, joining date, active]
        $rows = [
            ['Asha Rao', 'Engineering Manager', 'Engineering', $today->subYears(7)->subMonths(4), true],
            ['Rahul Menon', 'Senior Backend Engineer', 'Engineering', $today->subYears(5), true],          // exactly 5 years: not highlighted
            ['Priya Nair', 'Product Designer', 'Product', $today->subYears(5)->subDay(), true],          // 5 years + 1 day: highlighted
            ['Vikram Shetty', 'Flutter Developer', 'Engineering', $today->subYears(2)->subMonths(2), true],
            ['Meera Iyer', 'Head of Operations', 'Operations', $today->subYears(10), false],             // long service but inactive
            ['Arjun Das', 'QA Engineer', 'Engineering', $today->addMonth(), true],                       // joins next month
            ['Fatima Sheikh', 'Customer Success Lead', 'Support', CarbonImmutable::parse('2020-02-29'), true], // leap day
            ['Karthik Reddy', 'Sales Director', 'Sales', $today->subYears(9)->subMonths(7), true],
            ['Neha Kulkarni', 'Data Analyst', 'Product', $today->subYears(3)->subMonths(9), true],
            ['Sanjay Gupta', 'DevOps Engineer', 'Engineering', $today->subYears(6)->subMonths(1), false],
            ['Divya Pillai', 'HR Business Partner', 'Operations', $today->subYears(8), true],
            ['Imran Khan', 'Account Executive', 'Sales', $today->subMonths(8), true],
            ['Lakshmi Varma', 'Support Specialist', 'Support', $today->subYears(4)->subMonths(11), true],
            ['Rohan Joshi', 'Mobile Team Lead', 'Engineering', $today->subYears(5)->subMonths(6), true],
            ['Ananya Bose', 'Content Strategist', 'Product', $today->subYears(1)->subMonths(3), false],
            ['Deepak Kumar', 'Finance Manager', 'Operations', $today->subYears(11)->subMonths(2), true],
            ['Sneha Patil', 'Frontend Engineer', 'Engineering', $today->subYears(2), true],
            ['Aditya Malhotra', 'Solutions Architect', 'Engineering', $today->subYears(6)->subMonths(8), true],
            ['Zoya Ahmed', 'Onboarding Specialist', 'Support', $today->subYears(7), false],
            ['Harish Gowda', 'Regional Sales Manager', 'Sales', $today->subYears(4), true],
        ];

        // Through the repository, so each employee gets its user and code exactly as the API creates them.
        foreach ($rows as [$name, $designation, $department, $joiningDate, $isActive]) {
            $employees->create(new EmployeeData(
                name: $name,
                email: Str::slug($name, '.').'@example.com',
                designation: $designation,
                department: $department,
                joiningDate: $joiningDate,
                isActive: $isActive,
            ));
        }
    }
}
