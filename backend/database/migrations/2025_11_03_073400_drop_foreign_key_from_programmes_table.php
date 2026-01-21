<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * Run the migrations.
     */
    public function up(): void
    {
        try {
            Schema::table('programmes', function (Blueprint $table) {
                $table->dropForeign(['channel_id']);
            });
        } catch (\Exception $e) {
            // Foreign key likely already dropped
        }
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::table('programmes', function (Blueprint $table) {
            $table->foreign('channel_id')
                  ->references('channel_id')
                  ->on('channels')
                  ->onDelete('cascade');
        });
    }
};
