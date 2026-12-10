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
    Schema::table('dances', function (Blueprint $table) {
        $table->string('kategori')->default('Tradisional')->after('nama_tari');
        $table->unsignedSmallInteger('durasi_menit')->nullable()->after('kategori');
        $table->decimal('harga_dasar', 12, 2)->default(0)->after('durasi_menit');
    });
}

public function down(): void
{
    Schema::table('dances', function (Blueprint $table) {
        $table->dropColumn(['kategori', 'durasi_menit', 'harga_dasar']);
    });
}
};
