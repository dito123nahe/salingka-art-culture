<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Transaction extends Model
{
    protected $fillable = [
        'booking_id',
        'honor_payment_id',
        'sumber',
        'jenis',
        'kategori',
        'keterangan',
        'catatan',
        'status_label',
        'jumlah',
        'tanggal',
    ];

    public function booking()
    {
        return $this->belongsTo(Booking::class);
    }

    public function honorPayment()
    {
        return $this->belongsTo(HonorPayment::class);
    }
}
