<?php

namespace Database\Factories;

use App\Enums\ProjectStatus;
use App\Models\Project;
use Illuminate\Database\Eloquent\Factories\Factory;

/**
 * @extends Factory<Project>
 */
class ProjectFactory extends Factory
{
    /**
     * @return array<string, mixed>
     */
    public function definition(): array
    {
        return [
            'name' => fake()->randomElement(['Yunusobod', 'Chilonzor', 'Mirobod', 'Sergeli']).' '.fake()->numberBetween(1, 30).'-uy',
            'address' => fake()->streetAddress(),
            'description' => null,
            'status' => ProjectStatus::Design,
        ];
    }
}
