<?php

declare(strict_types=1);

namespace App\Modules\Employee\Requests;

use App\Modules\Employee\DTO\EmployeeListQuery;
use App\Modules\Employee\Enums\EmployeeFilter;
use App\Modules\Employee\Enums\EmployeeSort;
use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

/**
 * The list query of spec §4: page, per_page, search, filter and sort, all optional.
 */
final class ListEmployeesRequest extends FormRequest
{
    public function rules(): array
    {
        return [
            'page' => ['sometimes', 'integer', 'min:1'],
            'per_page' => ['sometimes', 'integer', 'between:1,'.EmployeeListQuery::MAX_PER_PAGE],
            'search' => ['sometimes', 'nullable', 'string', 'max:100'],
            'filter' => ['sometimes', Rule::enum(EmployeeFilter::class)],
            'sort' => ['sometimes', Rule::enum(EmployeeSort::class)],
        ];
    }

    public function messages(): array
    {
        return [
            'page.integer' => 'page must be a whole number of 1 or more.',
            'page.min' => 'page must be a whole number of 1 or more.',
            'per_page.integer' => 'per_page must be between 1 and 100.',
            'per_page.between' => 'per_page must be between 1 and 100.',
            'search.string' => 'Search for at most 100 characters.',
            'search.max' => 'Search for at most 100 characters.',
            'filter.enum' => 'Choose a valid filter.',
            'sort.enum' => 'Choose a valid sort.',
        ];
    }

    public function toQuery(): EmployeeListQuery
    {
        $search = trim((string) $this->validated('search', ''));

        return new EmployeeListQuery(
            search: $search === '' ? null : $search,
            filter: $this->enum('filter', EmployeeFilter::class) ?? EmployeeFilter::All,
            sort: $this->enum('sort', EmployeeSort::class) ?? EmployeeSort::Name,
            page: $this->integer('page', 1),
            perPage: $this->integer('per_page', EmployeeListQuery::DEFAULT_PER_PAGE),
        );
    }
}
