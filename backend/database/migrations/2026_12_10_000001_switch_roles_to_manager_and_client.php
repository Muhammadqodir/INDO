<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * Roles are now `manager` (runs everything) and `client` (sees own projects).
     */
    public function up(): void
    {
        DB::table('users')->where('role', 'admin')->update(['role' => 'manager']);
        DB::table('users')->where('role', 'foreman')->update(['role' => 'client']);

        Schema::table('users', function (Blueprint $table) {
            $table->boolean('must_change_password')->default(false)->after('password');
        });
    }

    public function down(): void
    {
        Schema::table('users', function (Blueprint $table) {
            $table->dropColumn('must_change_password');
        });

        DB::table('users')->where('role', 'manager')->update(['role' => 'admin']);
        DB::table('users')->where('role', 'client')->update(['role' => 'foreman']);
    }
};
