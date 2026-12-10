<?php

namespace App\Models;

use App\Enums\ProjectStatus;
use App\Enums\ProjectType;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\BelongsToMany;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Support\Facades\Storage;

class Project extends Model
{
    use HasFactory;

    /** Stages a new project starts with (Uzbek: stage names are project data). */
    public const DEFAULT_STAGES = [
        'Loyihalash va arxitektura',
        'Poydevor',
        'Devorlar va karkas',
        'Tom yopish',
        'Muhandislik tarmoqlari',
        'Pardozlash ishlari',
        'Obodonlashtirish va topshirish',
    ];

    /** Column defaults, so new models have them before a refresh. */
    protected $attributes = ['currency' => 'UZS'];

    protected $fillable = ['name', 'type', 'status', 'address', 'area', 'currency', 'description', 'starts_on', 'handover_on', 'manager_id'];

    protected function casts(): array
    {
        return [
            'type' => ProjectType::class,
            'status' => ProjectStatus::class,
            'area' => 'float',
            'starts_on' => 'date',
            'handover_on' => 'date',
        ];
    }

    protected static function booted(): void
    {
        // Every stored file of a project lives under projects/{id}/.
        static::deleted(fn (Project $project) => Storage::deleteDirectory($project->storageDir()));
    }

    public function storageDir(): string
    {
        return 'projects/'.$this->id;
    }

    /** @param Builder<Project> $query */
    public function scopeVisibleTo(Builder $query, User $user): void
    {
        if (! $user->isManager()) {
            $query->whereHas('clients', fn (Builder $q) => $q->whereKey($user->id));
        }
    }

    public function manager(): BelongsTo
    {
        return $this->belongsTo(User::class, 'manager_id');
    }

    public function clients(): BelongsToMany
    {
        return $this->belongsToMany(User::class);
    }

    public function stages(): HasMany
    {
        return $this->hasMany(Stage::class)->orderBy('position')->orderBy('id');
    }

    public function estimateLines(): HasMany
    {
        return $this->hasMany(EstimateLine::class);
    }

    public function estimateVersions(): HasMany
    {
        return $this->hasMany(EstimateVersion::class);
    }

    public function payments(): HasMany
    {
        return $this->hasMany(Payment::class);
    }

    public function expenses(): HasMany
    {
        return $this->hasMany(Expense::class);
    }

    public function files(): HasMany
    {
        return $this->hasMany(ProjectFile::class);
    }

    public function updates(): HasMany
    {
        return $this->hasMany(ProjectUpdate::class);
    }

    public function cameras(): HasMany
    {
        return $this->hasMany(Camera::class)->orderBy('position')->orderBy('id');
    }

    /** Overall progress: the average of the stages, as the client sees it. */
    public function progress(): int
    {
        $stages = $this->relationLoaded('stages') ? $this->stages : $this->stages()->get();

        return $stages->isEmpty() ? 0 : (int) round($stages->avg('progress'));
    }

    /** The stage in progress; else the first unfinished one; else the last. */
    public function currentStage(): ?Stage
    {
        $stages = $this->relationLoaded('stages') ? $this->stages : $this->stages()->get();

        return $stages->first(fn (Stage $s) => $s->progress > 0 && $s->progress < 100)
            ?? $stages->first(fn (Stage $s) => $s->progress < 100)
            ?? $stages->last();
    }
}
