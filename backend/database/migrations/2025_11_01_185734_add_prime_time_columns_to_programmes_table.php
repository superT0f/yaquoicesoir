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
        Schema::table('programmes', function (Blueprint $table) {
            $table->tinyInteger('prime_time_slot')->nullable()->after('icon_url')
                  ->comment('1=20:35-22:00, 2=22:00-00:00, 3=00:00-02:00');
            $table->boolean('is_prime_time')->default(false)->after('prime_time_slot')
                  ->comment('True if programme is in prime time (19h+)');
            $table->integer('importance_score')->default(0)->after('is_prime_time')
                  ->comment('Calculated importance score for ranking');
            
            $table->index('prime_time_slot');
            $table->index('is_prime_time');
            $table->index('importance_score');
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::table('programmes', function (Blueprint $table) {
            $table->dropIndex(['prime_time_slot']);
            $table->dropIndex(['is_prime_time']);
            $table->dropIndex(['importance_score']);
            
            $table->dropColumn(['prime_time_slot', 'is_prime_time', 'importance_score']);
        });
    }
};
