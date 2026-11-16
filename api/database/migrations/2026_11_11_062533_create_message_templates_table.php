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
        Schema::create('message_templates', function (Blueprint $table) {
            $table->id();
        $table->string('kode')->unique(); // latihan / event
        $table->text('isi');
        $table->timestamps();
        });
         Schema::create('app_settings', function (Blueprint $table) {
        $table->id();
        $table->string('kunci')->unique();
        $table->text('nilai')->nullable();
        $table->timestamps();
    });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('app_settings');
    Schema::dropIfExists('message_templates');
    }
};
