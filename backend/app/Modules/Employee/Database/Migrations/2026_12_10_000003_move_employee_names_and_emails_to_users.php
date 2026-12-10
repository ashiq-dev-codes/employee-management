<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;
use Illuminate\Support\Str;

// v1 → v2 (spec §3): every employee gets a user (role `employee`, no password) holding its name
// and email, and the employee keeps only its HR fields. The query builder, not the models, so the
// migration keeps working however the models change later.
return new class extends Migration
{
    public function up(): void
    {
        Schema::table('employees', function (Blueprint $table) {
            // Nullable until the existing rows are linked below.
            $table->foreignId('user_id')->nullable()->after('id')->unique()->constrained()->cascadeOnDelete();
        });

        $this->createUsersForEmployees();

        Schema::table('employees', function (Blueprint $table) {
            $table->foreignId('user_id')->nullable(false)->change();
            $table->dropIndex(['name']);
            $table->dropUnique(['email']);
            $table->dropColumn(['name', 'email']);
            $table->index('department');
        });
    }

    public function down(): void
    {
        Schema::table('employees', function (Blueprint $table) {
            $table->dropIndex(['department']);
            $table->string('name')->nullable()->after('employee_code');
            $table->string('email')->nullable()->after('name');
        });

        $userIds = DB::table('employees')->pluck('user_id');
        $this->copyNamesAndEmailsBack();

        Schema::table('employees', function (Blueprint $table) {
            $table->string('name')->nullable(false)->change();
            $table->string('email')->nullable(false)->change();
            $table->index('name');
            $table->unique('email');
            $table->dropForeign(['user_id']);
            $table->dropUnique(['user_id']);
            $table->dropColumn('user_id');
        });

        // After the link is gone, so deleting the users doesn't cascade to the employees.
        DB::table('users')->whereIn('id', $userIds)->delete();
    }

    private function createUsersForEmployees(): void
    {
        DB::table('employees')->lazyById()->each(function (object $employee) {
            $userId = DB::table('users')->insertGetId([
                'name' => $employee->name,
                'email' => Str::lower($employee->email),
                'password' => null,
                'role' => 'employee',
                'created_at' => $employee->created_at,
                'updated_at' => $employee->updated_at,
            ]);

            DB::table('employees')->where('id', $employee->id)->update(['user_id' => $userId]);
        });
    }

    private function copyNamesAndEmailsBack(): void
    {
        DB::table('employees')
            ->join('users', 'users.id', '=', 'employees.user_id')
            ->select(['employees.id', 'users.name', 'users.email'])
            ->orderBy('employees.id')
            ->each(function (object $row) {
                DB::table('employees')->where('id', $row->id)->update(['name' => $row->name, 'email' => $row->email]);
            });
    }
};
