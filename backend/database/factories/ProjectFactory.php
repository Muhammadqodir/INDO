<?php

namespace Database\Factories;

use App\Enums\ProjectStatus;
use App\Enums\ProjectType;
use App\Models\Project;
use App\Models\User;
use Illuminate\Database\Eloquent\Factories\Factory;

/**
 * @extends Factory<Project>
 */
class ProjectFactory extends Factory
{
    /** @return array<string, mixed> */
    public function definition(): array
    {
        return [
            'name' => fake()->streetName().' uyi',
            'type' => ProjectType::House,
            'status' => ProjectStatus::Construction,
            'address' => fake()->address(),
            'area' => 280,
            'starts_on' => now()->subMonths(6)->toDateString(),
            'handover_on' => now()->addMonths(6)->toDateString(),
        ];
    }

    /** Adds the given client(s) to the project. */
    public function for_clients(User ...$clients): static
    {
        return $this->afterCreating(fn (Project $p) => $p->clients()->attach(collect($clients)->pluck('id')));
    }

    public function withStages(): static
    {
        return $this->afterCreating(function (Project $p) {
            foreach (Project::DEFAULT_STAGES as $i => $name) {
                $p->stages()->create(['name' => $name, 'position' => $i]);
            }
        });
    }
}
