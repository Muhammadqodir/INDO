<?php

namespace App\Models;

use App\Enums\FileCategory;
use App\Enums\ProjectStatus;
use App\Enums\UserRole;
use Database\Factories\ProjectFactory;
use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\BelongsToMany;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Support\Collection;
use Illuminate\Support\Facades\Storage;

#[Fillable(['name', 'address', 'description', 'status', 'created_by'])]
class Project extends Model
{
    /** @use HasFactory<ProjectFactory> */
    use HasFactory;

    protected static function booted(): void
    {
        static::deleted(function (Project $project) {
            Storage::disk('local')->deleteDirectory($project->storageDirectory());
        });
    }

    /**
     * @return array<string, string>
     */
    protected function casts(): array
    {
        return ['status' => ProjectStatus::class];
    }

    /** @return BelongsToMany<User, $this> */
    public function foremen(): BelongsToMany
    {
        return $this->belongsToMany(User::class)->withTimestamps()->orderBy('name');
    }

    /** @return HasMany<ProjectFile, $this> */
    public function files(): HasMany
    {
        return $this->hasMany(ProjectFile::class);
    }

    /** @return BelongsTo<User, $this> */
    public function creator(): BelongsTo
    {
        return $this->belongsTo(User::class, 'created_by');
    }

    public function isAssigned(User $user): bool
    {
        return $this->foremen()->whereKey($user->getKey())->exists();
    }

    /**
     * Sets a `cover` relation on each project: its newest render image
     * (or null). Two queries for the whole page instead of one per card.
     *
     * @param  Collection<int, Project>  $projects
     */
    public static function loadCovers(Collection $projects): void
    {
        if ($projects->isEmpty()) {
            return;
        }

        $coverIds = ProjectFileVersion::query()
            ->join('project_files', 'project_files.id', '=', 'project_file_versions.project_file_id')
            ->whereIn('project_files.project_id', $projects->pluck('id'))
            ->where('project_files.category', FileCategory::Render->value)
            ->whereIn('project_file_versions.mime', ProjectFileVersion::IMAGE_MIMES)
            ->groupBy('project_files.project_id')
            ->selectRaw('project_files.project_id as project_id, max(project_file_versions.id) as version_id')
            ->pluck('version_id', 'project_id');

        $versions = ProjectFileVersion::query()->findMany($coverIds->values())->keyBy('id');

        foreach ($projects as $project) {
            $project->setRelation('cover', $versions->get($coverIds->get($project->id)));
        }
    }

    public function storageDirectory(): string
    {
        return 'projects/'.$this->getKey();
    }

    /**
     * Admins see every project; foremen only the ones they are assigned to.
     *
     * @param  Builder<Project>  $query
     */
    public function scopeVisibleTo(Builder $query, User $user): void
    {
        if ($user->role !== UserRole::Admin) {
            $query->whereHas('foremen', fn (Builder $q) => $q->whereKey($user->getKey()));
        }
    }

    /**
     * @param  Builder<Project>  $query
     */
    public function scopeSearch(Builder $query, ?string $term): void
    {
        $term = trim((string) $term);

        if ($term === '') {
            return;
        }

        $like = '%'.str_replace(['%', '_'], ['\%', '\_'], $term).'%';

        $query->where(fn (Builder $q) => $q->where('name', 'like', $like)->orWhere('address', 'like', $like));
    }
}
