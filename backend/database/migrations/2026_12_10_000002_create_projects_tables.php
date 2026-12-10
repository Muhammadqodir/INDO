<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('projects', function (Blueprint $table) {
            $table->id();
            $table->string('name');
            $table->string('type', 16); // house, apartment, office
            $table->string('status', 16)->index(); // design, construction, paused, completed
            $table->string('address')->nullable();
            $table->decimal('area', 10, 2)->nullable(); // m²
            $table->string('currency', 3)->default('UZS');
            $table->text('description')->nullable();
            $table->date('starts_on')->nullable();
            $table->date('handover_on')->nullable();
            $table->foreignId('manager_id')->nullable()->constrained('users')->nullOnDelete();
            $table->timestamps();
        });

        // Clients who can see the project.
        Schema::create('project_user', function (Blueprint $table) {
            $table->foreignId('project_id')->constrained()->cascadeOnDelete();
            $table->foreignId('user_id')->constrained()->cascadeOnDelete();
            $table->primary(['project_id', 'user_id']);
        });

        // Construction stages: progress (Bosqichlar) and the smeta share them.
        Schema::create('stages', function (Blueprint $table) {
            $table->id();
            $table->foreignId('project_id')->constrained()->cascadeOnDelete();
            $table->unsignedSmallInteger('position')->default(0);
            $table->string('name');
            $table->text('description')->nullable();
            $table->date('starts_on')->nullable();
            $table->date('ends_on')->nullable();
            $table->unsignedTinyInteger('progress')->default(0);
            $table->timestamps();
        });

        // Smeta lines. Removed lines are soft-deleted so expenses keep their link.
        Schema::create('estimate_lines', function (Blueprint $table) {
            $table->id();
            $table->foreignId('project_id')->constrained()->cascadeOnDelete();
            $table->foreignId('stage_id')->constrained()->cascadeOnDelete();
            $table->unsignedSmallInteger('position')->default(0);
            $table->string('name');
            $table->string('type', 16); // material, labor, equipment, transport, other
            $table->string('unit', 16)->nullable();
            $table->decimal('quantity', 14, 3)->default(1);
            $table->unsignedBigInteger('unit_price')->default(0);
            $table->unsignedBigInteger('amount')->default(0);
            $table->timestamps();
            $table->softDeletes();
        });

        // Every saved smeta is a numbered version with a full snapshot.
        Schema::create('estimate_versions', function (Blueprint $table) {
            $table->id();
            $table->foreignId('project_id')->constrained()->cascadeOnDelete();
            $table->unsignedInteger('number');
            $table->unsignedBigInteger('total');
            $table->string('note')->nullable();
            $table->json('snapshot');
            $table->foreignId('created_by')->nullable()->constrained('users')->nullOnDelete();
            $table->timestamps();
            $table->unique(['project_id', 'number']);
        });

        // Payment schedule rows; a row becomes `paid` when money arrives.
        Schema::create('payments', function (Blueprint $table) {
            $table->id();
            $table->foreignId('project_id')->constrained()->cascadeOnDelete();
            $table->string('title');
            $table->date('due_on')->nullable();
            $table->unsignedBigInteger('amount');
            $table->string('status', 8)->default('planned'); // planned, paid
            $table->date('paid_on')->nullable();
            $table->unsignedBigInteger('paid_amount')->nullable();
            $table->string('method', 8)->nullable(); // bank, cash, card
            $table->string('note')->nullable();
            $table->string('receipt_path')->nullable();
            $table->timestamp('reminded_at')->nullable();
            $table->timestamps();
        });

        Schema::create('expenses', function (Blueprint $table) {
            $table->id();
            $table->foreignId('project_id')->constrained()->cascadeOnDelete();
            $table->foreignId('stage_id')->nullable()->constrained()->nullOnDelete();
            $table->foreignId('estimate_line_id')->nullable()->constrained()->nullOnDelete();
            $table->string('title');
            $table->string('type', 16);
            $table->decimal('quantity', 14, 3)->nullable();
            $table->string('unit', 16)->nullable();
            $table->unsignedBigInteger('unit_price')->nullable();
            $table->unsignedBigInteger('amount');
            $table->date('spent_on');
            $table->string('supplier')->nullable();
            $table->string('receipt_path')->nullable();
            $table->boolean('visible_to_client')->default(true);
            $table->foreignId('created_by')->nullable()->constrained('users')->nullOnDelete();
            $table->timestamps();
            $table->index(['project_id', 'spent_on']);
        });

        Schema::create('project_files', function (Blueprint $table) {
            $table->id();
            $table->foreignId('project_id')->constrained()->cascadeOnDelete();
            $table->string('category', 16); // render, plan, size, doc
            $table->string('title');
            $table->boolean('is_hidden')->default(false);
            $table->foreignId('created_by')->nullable()->constrained('users')->nullOnDelete();
            $table->timestamps();
        });

        Schema::create('file_versions', function (Blueprint $table) {
            $table->id();
            $table->foreignId('project_file_id')->constrained()->cascadeOnDelete();
            $table->unsignedInteger('number');
            $table->string('path');
            $table->string('original_name');
            $table->string('mime', 128)->nullable();
            $table->unsignedBigInteger('size')->default(0);
            $table->string('note', 1000)->nullable();
            $table->foreignId('uploaded_by')->nullable()->constrained('users')->nullOnDelete();
            $table->timestamps();
            $table->unique(['project_file_id', 'number']);
        });

        // News for the client, optionally moving a stage's progress.
        Schema::create('project_updates', function (Blueprint $table) {
            $table->id();
            $table->foreignId('project_id')->constrained()->cascadeOnDelete();
            $table->foreignId('stage_id')->nullable()->constrained()->nullOnDelete();
            $table->text('body')->nullable();
            $table->unsignedTinyInteger('progress_from')->nullable();
            $table->unsignedTinyInteger('progress_to')->nullable();
            $table->foreignId('author_id')->nullable()->constrained('users')->nullOnDelete();
            $table->timestamps();
        });

        Schema::create('update_photos', function (Blueprint $table) {
            $table->id();
            $table->foreignId('project_update_id')->constrained()->cascadeOnDelete();
            $table->string('path');
            $table->timestamps();
        });

        // EZVIZ cameras linked to projects (EZVIZ stays the source of status).
        Schema::create('cameras', function (Blueprint $table) {
            $table->id();
            $table->string('serial', 32)->unique();
            $table->foreignId('project_id')->nullable()->constrained()->nullOnDelete();
            $table->string('name')->nullable();
            $table->unsignedTinyInteger('channel')->default(1);
            $table->unsignedSmallInteger('position')->default(0);
            $table->boolean('is_online')->nullable();
            $table->timestamp('status_changed_at')->nullable();
            $table->timestamps();
        });

        // Daily 12:00 pictures, kept 30 days.
        Schema::create('camera_snapshots', function (Blueprint $table) {
            $table->id();
            $table->foreignId('camera_id')->constrained()->cascadeOnDelete();
            $table->string('path');
            $table->timestamp('taken_at')->index();
            $table->timestamps();
        });
    }

    public function down(): void
    {
        foreach (['camera_snapshots', 'cameras', 'update_photos', 'project_updates', 'file_versions', 'project_files',
            'expenses', 'payments', 'estimate_versions', 'estimate_lines', 'stages', 'project_user', 'projects'] as $table) {
            Schema::dropIfExists($table);
        }
    }
};
