<?php

namespace App\Http\Controllers;

use App\Models\AppSetting;
use App\Models\Booking;
use App\Models\Transaction;
use Carbon\Carbon;

class DashboardController extends Controller
{
    private function setting(string $k, $default)
    {
        return AppSetting::where('kunci', $k)->value('nilai') ?? $default;
    }

    public function index()
    {
        $today = Carbon::today();
        $ym = $today->format('Y-m');

        // Latihan berikutnya (hari dalam pekan: 0=Minggu..6=Sabtu)
        $hari = (int) $this->setting('latihan_hari', 6);
        $diff = ($hari - $today->dayOfWeek + 7) % 7;
        $latihanTgl = $today->copy()->addDays($diff);

        $latihan = [
            'tanggal' => $latihanTgl->toDateString(),
            'waktu' => $this->setting('latihan_waktu', '19.00 WIB - selesai'),
            'tempat' => $this->setting('latihan_tempat', 'Rumah Gadang Gebu Minang'),
            'maps' => $this->setting('latihan_maps', null),
        ];

        // Ringkasan bulan ini (akumulasi profit kas sanggar per event + pemasukan bulanan)
        $bookingBulan = Booking::with('transactions')
            ->whereYear('tanggal', $today->year)
            ->whereMonth('tanggal', $today->month)
            ->where('status', '!=', 'batal')
            ->get();

        $pemasukan = (float) Transaction::whereYear('tanggal', $today->year)
            ->whereMonth('tanggal', $today->month)
            ->where('jenis', 'pemasukan')
            ->sum('jumlah');

        $kas = 0.0;
        foreach ($bookingBulan as $b) {
            $kas += TransactionController::hitungKeuanganBooking($b)['kas_sanggar'];
        }

        // Total kas sanggar keseluruhan yang tersedia per tanggal hari ini
        $allBookingsUpToToday = Booking::with('transactions')
            ->where('tanggal', '<=', $today->toDateString())
            ->where('status', '!=', 'batal')
            ->get();
        $totalKasEvents = 0.0;
        foreach ($allBookingsUpToToday as $b) {
            $totalKasEvents += TransactionController::hitungKeuanganBooking($b)['kas_sanggar'];
        }
        $opsIn = (float) Transaction::where('tanggal', '<=', $today->toDateString())
            ->where('sumber', 'operasional')
            ->where('jenis', 'pemasukan')
            ->sum('jumlah');
        $opsOut = (float) Transaction::where('tanggal', '<=', $today->toDateString())
            ->where('sumber', 'operasional')
            ->where('jenis', 'pengeluaran')
            ->sum('jumlah');
        $saldoKasSekarang = round($totalKasEvents + $opsIn - $opsOut, 2);

        // 3 event terdekat (hari ini ke depan)
        $events = Booking::with(['client', 'dances'])
            ->whereDate('tanggal', '>=', $today)
            ->where('status', '!=', 'batal')
            ->orderBy('tanggal')
            ->limit(3)
            ->get()
            ->map(function ($b) use ($today) {
                $bayar = (float) $b->transactions()->where('jenis', 'pemasukan')->sum('jumlah');
                $total = (float) $b->total_biaya;
                return [
                    'id' => $b->id,
                    'jenis_acara' => $b->jenis_acara,
                    'klien' => $b->client->nama ?? '-',
                    'tanggal' => Carbon::parse($b->tanggal)->toDateString(),
                    'hari_lagi' => $today->diffInDays(Carbon::parse($b->tanggal), false),
                    'lokasi' => $b->lokasi,
                    'status' => $b->status,
                    'tari' => $b->dances->pluck('nama_tari')->values(),
                    'sisa_tagihan' => max(0, $total - $bayar),
                    'persen_bayar' => $total > 0 ? round($bayar / $total * 100) : 0,
                ];
            });

        return response()->json([
            'latihan' => $latihan,
            'bulan' => $ym,
            'total_booking' => $bookingBulan->count(),
            'pemasukan' => $pemasukan,
            'kas' => round($kas, 2),
            'saldo_kas_sekarang' => $saldoKasSekarang,
            'tanggal_posisi_kas' => $today->toDateString(),
            'events' => $events,
        ]);
    }
}
