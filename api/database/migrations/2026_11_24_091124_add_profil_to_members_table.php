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
        $table->string('gelar_adat')->nullable()->after('nama');
        $table->string('kampus')->nullable()->after('no_hp');
        $table->unsignedSmallInteger('tahun_masuk')->nullable()->after('kampus');
        $table->string('status_keterangan')->nullable()->after('status_aktif');
    });
}

public function down(): void
{
    Schema::table('members', function (Blueprint $table) {
        $table->dropColumn(['gelar_adat', 'kampus', 'tahun_masuk', 'status_keterangan']);
    });
}
};
