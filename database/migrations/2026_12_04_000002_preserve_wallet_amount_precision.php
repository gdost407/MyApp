<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('wallet', function (Blueprint $table): void {
            $table->decimal('amount', 12, 2)->default(0)->change();
        });
    }

    public function down(): void
    {
        // Retain fractional amounts in existing transactions.
    }
};
