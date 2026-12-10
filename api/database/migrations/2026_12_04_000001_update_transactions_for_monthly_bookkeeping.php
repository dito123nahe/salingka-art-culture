<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('transactions', function (Blueprint $table) {
            $table->unsignedBigInteger('booking_id')->nullable()->change();
            $table->string('sumber')->default('event')->after('booking_id');
            $table->string('kategori')->default('Kas Masuk')->after('jenis');
            $table->string('catatan')->nullable()->after('keterangan');
            $table->string('status_label')->nullable()->after('catatan');
        });
    }

    public function down(): void
    {
        Schema::table('transactions', function (Blueprint $table) {
            $table->dropColumn(['sumber', 'kategori', 'catatan', 'status_label']);
        });
    }
};
