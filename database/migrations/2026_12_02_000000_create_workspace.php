<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        if (! Schema::hasTable('user')) {
            Schema::create('user', function (Blueprint $table) {
                $table->increments('id');
                $table->string('name', 100)->nullable();
                $table->string('email', 100)->nullable()->unique();
                $table->string('password', 100)->nullable();
                $table->string('spass', 50)->nullable();
                $table->date('dob');
                $table->text('address')->nullable();
                foreach (['state', 'city', 'latitude', 'longitude'] as $field) {
                    $table->string($field, 50)->nullable();
                }
                $table->string('mobile', 10)->nullable();
                $table->string('pincode', 6)->nullable();
                $table->text('profile')->nullable();
                $table->integer('month_limit')->default(10000);
                $table->dateTime('created')->useCurrent();
            });
        }

        if (! Schema::hasTable('wallet')) {
            Schema::create('wallet', function (Blueprint $table) {
                $table->increments('id');
                $table->unsignedInteger('user_id');
                $table->date('date');
                $table->enum('type', ['Credit', 'Debit']);
                $table->string('bank', 20);
                $table->integer('amount');
                $table->text('perticular')->nullable();
                $table->string('perticular_type', 50)->default('Other');
                $table->boolean('karaz')->default(false);
                $table->string('karaz_user')->nullable();
                $table->timestamp('created')->useCurrent();
                $table->index(['user_id', 'date']);
            });
        }

        if (! Schema::hasTable('calendar')) {
            Schema::create('calendar', function (Blueprint $table) {
                $table->increments('id');
                $table->unsignedInteger('user_id');
                $table->date('date');
                $table->text('title')->nullable();
                $table->text('description')->nullable();
                $table->enum('repeat_this', ['Once', 'Daily', 'Monthly', 'Yearly']);
                $table->enum('type', ['Birthday', 'Anniversary', 'Event', 'ToDo']);
                $table->timestamp('created')->useCurrent();
                $table->index(['user_id', 'date']);
            });
        }
    }

    public function down(): void
    {
        throw new RuntimeException('Restore a backup to roll back the legacy schema safely.');
    }
};
