<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('assets', function (Blueprint $table) {
            $table->string('project_id', 100)->nullable()->index()->after('serial_number');
        });

        Schema::table('andalan_assets', function (Blueprint $table) {
            $table->string('project_id', 100)->nullable()->index()->after('serial_number');
        });
    }

    public function down(): void
    {
        Schema::table('assets', function (Blueprint $table) {
            $table->dropColumn('project_id');
        });

        Schema::table('andalan_assets', function (Blueprint $table) {
            $table->dropColumn('project_id');
        });
    }
};
