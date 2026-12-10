<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('transactions', function (Blueprint $table) {
            $table->foreignId('honor_payment_id')
                ->nullable()
                ->after('booking_id')
                ->constrained('honor_payments')
                ->nullOnDelete();
        });

        DB::table('bookings')
            ->where('status', 'menunggu')
            ->update(['status' => 'dp']);
    }

    public function down(): void
    {
        Schema::table('transactions', function (Blueprint $table) {
            $table->dropConstrainedForeignId('honor_payment_id');
        });
    }
};
