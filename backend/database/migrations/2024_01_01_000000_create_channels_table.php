<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('channels', function (Blueprint $table) {
            $table->id();
            $table->string('channel_id', 100)->unique();
            $table->string('display_name', 200);
            $table->string('icon_url', 500)->nullable();
            $table->timestamps();
            
            $table->index(['channel_id']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('channels');
    }
};