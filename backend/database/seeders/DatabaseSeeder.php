<?php

namespace Database\Seeders;

use App\Enums\UserRole;
use App\Models\User;
use Illuminate\Database\Seeder;
use RuntimeException;

class DatabaseSeeder extends Seeder
{
    /**
     * Creates the first manager account from ADMIN_LOGIN / ADMIN_PASSWORD.
     */
    public function run(): void
    {
        $login = config('indo.admin.login');
        $password = config('indo.admin.password');

        if (blank($password)) {
            throw new RuntimeException('Set ADMIN_PASSWORD in .env before seeding.');
        }

        User::query()->firstOrCreate(
            ['login' => $login],
            [
                'name' => config('indo.admin.name'),
                'role' => UserRole::Manager,
                'password' => $password,
            ],
        );
    }
}
