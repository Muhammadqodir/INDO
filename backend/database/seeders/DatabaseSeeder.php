<?php

namespace Database\Seeders;

use App\Enums\ProjectStatus;
use App\Enums\UserRole;
use App\Models\Project;
use App\Models\User;
use Illuminate\Database\Seeder;
use RuntimeException;

class DatabaseSeeder extends Seeder
{
    /**
     * Creates the first admin account from ADMIN_LOGIN / ADMIN_PASSWORD.
     * In local/testing demo foremen (login `prorab`, password `password`)
     * and projects are added as well.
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
                'role' => UserRole::Admin,
                'password' => $password,
            ],
        );

        if (app()->environment('local', 'testing')) {
            $foreman = User::factory()->foreman()->create(['name' => 'Aziz Karimov', 'login' => 'prorab']);
            User::factory()->foreman()->count(2)->create();

            Project::factory()->create([
                'name' => 'Yunusobod Residence',
                'address' => 'Toshkent, Yunusobod tumani, 19-kvartal',
                'status' => ProjectStatus::Construction,
            ])->foremen()->attach($foreman);
            Project::factory()->create(['name' => 'Mirobod Office', 'status' => ProjectStatus::Design]);
        }
    }
}
