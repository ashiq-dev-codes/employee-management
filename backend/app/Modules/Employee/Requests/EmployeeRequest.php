<?php

declare(strict_types=1);

namespace App\Modules\Employee\Requests;

use App\Modules\Employee\DTO\EmployeeData;
use Carbon\CarbonImmutable;
use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Support\Str;
use Illuminate\Validation\Rule;

/**
 * The add/edit body of spec §4: the validation table in one place, shared by the store and update requests.
 */
abstract class EmployeeRequest extends FormRequest
{
    private const EARLIEST_JOINING_DATE = '1950-01-01';

    private const TEXT_FIELDS = ['name', 'email', 'designation', 'department'];

    public function messages(): array
    {
        return [
            'name.required' => 'Enter a name.',
            'name.string' => 'Enter a name.',
            'name.between' => 'The name must be between 2 and 100 characters.',
            'email.required' => 'Enter an email address.',
            'email.string' => 'Enter a valid email address.',
            'email.email' => 'Enter a valid email address.',
            'email.max' => 'Enter a valid email address.',
            'email.unique' => 'This email is already in use.',
            'designation.required' => 'Enter a designation.',
            'designation.string' => 'Enter a designation.',
            'department.required' => 'Enter a department.',
            'department.string' => 'Enter a department.',
            'joining_date.required' => 'Enter a joining date.',
            'joining_date.date_format' => 'Enter a joining date.',
            'joining_date.after_or_equal' => 'Enter a date between 1 Jan 1950 and one year from today.',
            'joining_date.before_or_equal' => 'Enter a date between 1 Jan 1950 and one year from today.',
            'is_active.required' => 'Choose whether the employee is active.',
            'is_active.boolean' => 'Choose whether the employee is active.',
        ];
    }

    public function toData(): EmployeeData
    {
        return new EmployeeData(
            name: $this->validated('name'),
            email: $this->validated('email'),
            designation: $this->validated('designation'),
            department: $this->validated('department'),
            joiningDate: CarbonImmutable::parse($this->validated('joining_date')),
            isActive: $this->boolean('is_active'),
        );
    }

    /**
     * @param  int|null  $ownUserId  The employee's own user on update, so keeping its email isn't a duplicate.
     * @return array<string, list<mixed>>
     */
    protected function employeeRules(?int $ownUserId): array
    {
        return [
            'name' => ['bail', 'required', 'string', 'between:2,100'],
            // Unique among all users, admins included: an email names one account.
            'email' => ['bail', 'required', 'string', 'email', 'max:255', Rule::unique('users', 'email')->ignore($ownUserId)],
            'designation' => ['bail', 'required', 'string', 'max:100'],
            'department' => ['bail', 'required', 'string', 'max:100'],
            'joining_date' => [
                'bail',
                'required',
                'date_format:Y-m-d',
                'after_or_equal:'.self::EARLIEST_JOINING_DATE,
                'before_or_equal:'.CarbonImmutable::today()->addYear()->toDateString(),
            ],
            'is_active' => ['bail', 'required', 'boolean'],
        ];
    }

    // Trimmed and lower-cased before the rules run, so " Asha@Example.com " is checked and saved as one value.
    protected function prepareForValidation(): void
    {
        $clean = [];

        foreach (self::TEXT_FIELDS as $field) {
            $value = $this->input($field);

            if (is_string($value)) {
                $clean[$field] = $field === 'email' ? Str::lower(trim($value)) : trim($value);
            }
        }

        $this->merge($clean);
    }
}
