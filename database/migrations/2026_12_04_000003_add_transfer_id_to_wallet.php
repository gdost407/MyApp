<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('wallet', function (Blueprint $table): void {
            $table->uuid('transfer_id')->nullable();
            $table->unique(['user_id', 'transfer_id', 'type']);
        });
    }

    public function down(): void
    {
        Schema::table('wallet', function (Blueprint $table): void {
            $table->dropUnique(['user_id', 'transfer_id', 'type']);
            $table->dropColumn('transfer_id');
        });
    }
};
