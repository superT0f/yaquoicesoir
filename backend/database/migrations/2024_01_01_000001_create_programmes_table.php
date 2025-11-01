<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('programmes', function (Blueprint $table) {
            $table->id();
            $table->string('channel_id', 100);
            $table->dateTime('start_time');
            $table->dateTime('stop_time');
            $table->string('title', 300);
            $table->text('description')->nullable();
            $table->string('category', 100)->nullable();
            $table->string('rating', 50)->nullable();
            $table->string('icon_url', 500)->nullable();
            $table->timestamps();
            
            $table->index(['channel_id', 'start_time']);
            $table->index(['start_time']);
            
            $table->foreign('channel_id')
                  ->references('channel_id')
                  ->on('channels')
                  ->onDelete('cascade');
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('programmes');
    }
};