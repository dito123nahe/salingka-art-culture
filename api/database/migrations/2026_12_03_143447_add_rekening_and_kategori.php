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
    Schema::table('members', function (Blueprint $table) {
        $table->string('bank')->nullable();
        $table->string('no_rekening')->nullable();
        $table->string('atas_nama')->nullable();
    });
    Schema::table('roles', function (Blueprint $table) {
        $table->string('kategori')->default('Lainnya');
    });
}

public function down(): void
{
    Schema::table('members', function (Blueprint $table) {
        $table->dropColumn(['bank', 'no_rekening', 'atas_nama']);
    });
    Schema::table('roles', function (Blueprint $table) {
        $table->dropColumn('kategori');
    });
}
};
