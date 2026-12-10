<?php

namespace App\Http\Controllers;

use App\Models\Booking;
use App\Models\Transaction;
use Carbon\Carbon;
use Illuminate\Http\Request;

class TransactionController extends Controller
{
    private const VALID_FILTERS = ['semua', 'masuk', 'keluar', 'operasional'];

    /**
     * Hitung ringkasan keuangan satu event/booking (termasuk kas sanggar per event).
     *
     * @return array{masuk: float, biaya_event: float, honor_terbayar: float, laba_sebelum_honor: float, kas_sanggar: float, dana_honor: float, sisa_tagihan: float}
     */
    public static function hitungKeuanganBooking(Booking $booking): array
    {
        $tx = $booking->relationLoaded('transactions')
            ? $booking->transactions
            : $booking->transactions()->get();

        $masuk = (float) $tx->where('jenis', 'pemasukan')->sum('jumlah');
        $biayaEvent = (float) $tx->where('jenis', 'pengeluaran')->whereNull('honor_payment_id')->sum('jumlah');
        $honorTerbayar = (float) $tx->where('jenis', 'pengeluaran')->whereNotNull('honor_payment_id')->sum('jumlah');
        $labaSebelumHonor = $masuk - $biayaEvent;

        $kas = $booking->kas_tipe === 'persen'
            ? max(0.0, $labaSebelumHonor) * ((float) $booking->kas_nilai) / 100
            : (float) $booking->kas_nilai;
        $kas = round(max(0.0, $kas), 2);
        $danaHonor = round(max(0.0, $labaSebelumHonor - $kas), 2);

        return [
            'masuk' => round($masuk, 2),
            'biaya_event' => round($biayaEvent, 2),
            'honor_terbayar' => round($honorTerbayar, 2),
            'laba_sebelum_honor' => round($labaSebelumHonor, 2),
            'kas_sanggar' => $kas,
            'dana_honor' => $danaHonor,
            'sisa_tagihan' => round(max(0.0, (float) $booking->total_biaya - $masuk), 2),
        ];
    }

    private function parseBulan(?string $bulan): Carbon
    {
        if ($bulan && preg_match('/^\d{4}-\d{2}$/', $bulan)) {
            return Carbon::createFromFormat('Y-m', $bulan)->startOfMonth();
        }

        return Carbon::today()->startOfMonth();
    }

    // Status booking otomatis mengikuti pemasukan yang tertaut ke booking tersebut
    private function updateBookingStatus(?int $bookingId): void
    {
        if (! $bookingId) {
            return;
        }
        $booking = Booking::find($bookingId);
        if (! $booking || in_array($booking->status, ['selesai', 'batal'])) {
            return;
        }

        $bayar = (float) $booking->transactions()->where('jenis', 'pemasukan')->sum('jumlah');
        $total = (float) $booking->total_biaya;

        if ($total > 0 && $bayar >= $total) {
            $booking->update(['status' => 'lunas']);
        } else {
            $booking->update(['status' => 'dp']);
        }
    }

    private function buildMonthlyPayload(Carbon $awalBulan, string $filter = 'semua'): array
    {
        $ym = $awalBulan->format('Y-m');
        $akhirBulan = $awalBulan->copy()->endOfMonth();

        $bookingsBulan = Booking::with(['client', 'transactions'])
            ->whereBetween('tanggal', [$awalBulan->toDateString(), $akhirBulan->toDateString()])
            ->where('status', '!=', 'batal')
            ->orderBy('tanggal')
            ->get();

        $totalTagihan = (float) $bookingsBulan->sum('total_biaya');

        $allBulan = Transaction::with(['booking.client'])
            ->whereBetween('tanggal', [$awalBulan->toDateString(), $akhirBulan->toDateString()])
            ->get();

        $diterimaEvent = (float) $allBulan
            ->where('jenis', 'pemasukan')
            ->where('sumber', 'event')
            ->sum('jumlah');

        $filtered = match ($filter) {
            'masuk' => $allBulan->where('jenis', 'pemasukan')->values(),
            'keluar' => $allBulan->where('jenis', 'pengeluaran')->values(),
            'operasional' => $allBulan->where('sumber', 'operasional')->values(),
            default => $allBulan->values(),
        };

        $pemasukan = (float) $allBulan->where('jenis', 'pemasukan')->sum('jumlah');
        $pengeluaran = (float) $allBulan->where('jenis', 'pengeluaran')->sum('jumlah');
        $labaBersih = $pemasukan - $pengeluaran;
        $marginPersen = $pemasukan > 0 ? round(($labaBersih / $pemasukan) * 100, 1) : 0.0;

        // Profit Kas Sanggar dihitung PER EVENT dari masing-masing booking di bulan ini
        $profitEventRows = $bookingsBulan->map(function (Booking $b) {
            $fin = self::hitungKeuanganBooking($b);
            return [
                'id' => $b->id,
                'jenis_acara' => $b->jenis_acara,
                'klien' => $b->client?->nama ?? '-',
                'tanggal' => Carbon::parse($b->tanggal)->toDateString(),
                'total_biaya' => (float) $b->total_biaya,
                'status' => $b->status,
                'kas_tipe' => $b->kas_tipe ?? 'nominal',
                'kas_nilai' => (float) ($b->kas_nilai ?? 0),
                'masuk' => $fin['masuk'],
                'biaya_event' => $fin['biaya_event'],
                'honor_terbayar' => $fin['honor_terbayar'],
                'laba_sebelum_honor' => $fin['laba_sebelum_honor'],
                'kas_sanggar' => $fin['kas_sanggar'],
                'dana_honor' => $fin['dana_honor'],
                'sisa_tagihan' => $fin['sisa_tagihan'],
            ];
        })->values();

        $kasDariEvent = round((float) $profitEventRows->sum('kas_sanggar'), 2);
        $danaHonorTotal = round((float) $profitEventRows->sum('dana_honor'), 2);

        $honorTerbayar = (float) $allBulan
            ->where('jenis', 'pengeluaran')
            ->filter(fn (Transaction $t) => $t->honor_payment_id !== null || strtolower((string) $t->kategori) === 'bagi hasil')
            ->sum('jumlah');

        $kasMasukLangsung = (float) $allBulan->where('sumber', 'operasional')->where('jenis', 'pemasukan')->sum('jumlah');
        $kasKeluarOps = (float) $allBulan->where('sumber', 'operasional')->where('jenis', 'pengeluaran')->sum('jumlah');
        $kasBersihBulan = round($kasDariEvent + $kasMasukLangsung - $kasKeluarOps, 2);

        // Hitung saldo kas sanggar keseluruhan per tanggal tertentu
        $hitungSaldoKasPerTanggal = function (string $cutoffDate): float {
            $bookingsUpTo = Booking::with('transactions')
                ->where('tanggal', '<=', $cutoffDate)
                ->where('status', '!=', 'batal')
                ->get();
            $totalKasEvents = 0.0;
            foreach ($bookingsUpTo as $b) {
                $totalKasEvents += self::hitungKeuanganBooking($b)['kas_sanggar'];
            }
            $opsIn = (float) Transaction::where('tanggal', '<=', $cutoffDate)
                ->where('sumber', 'operasional')
                ->where('jenis', 'pemasukan')
                ->sum('jumlah');
            $opsOut = (float) Transaction::where('tanggal', '<=', $cutoffDate)
                ->where('sumber', 'operasional')
                ->where('jenis', 'pengeluaran')
                ->sum('jumlah');

            return round($totalKasEvents + $opsIn - $opsOut, 2);
        };

        $saldoKasAkumulasi = $hitungSaldoKasPerTanggal($akhirBulan->toDateString());
        $todayStr = Carbon::today()->toDateString();
        $saldoKasSekarang = $hitungSaldoKasPerTanggal($todayStr);

        // Rincian uang keluar per kategori/keperluan
        $rincianKeluar = $allBulan
            ->where('jenis', 'pengeluaran')
            ->groupBy(fn (Transaction $t) => $t->kategori ?: 'Operasional')
            ->map(function ($group, $kategori) use ($pengeluaran) {
                $total = (float) $group->sum('jumlah');
                return [
                    'kategori' => $kategori,
                    'total' => round($total, 2),
                    'jumlah_transaksi' => $group->count(),
                    'persen' => $pengeluaran > 0 ? round(($total / $pengeluaran) * 100, 1) : 0.0,
                ];
            })
            ->sortByDesc('total')
            ->values();

        // Rincian sumber uang masuk (dari mana & tanggal berapa)
        $rincianMasuk = $allBulan
            ->where('jenis', 'pemasukan')
            ->sortByDesc(fn (Transaction $t) => [$t->tanggal, $t->id])
            ->values()
            ->map(fn (Transaction $t) => [
                'id' => $t->id,
                'asal' => $t->booking
                    ? ($t->booking->jenis_acara . ' (' . ($t->booking->client?->nama ?? '-') . ')')
                    : 'Kas Operasional Sanggar',
                'keterangan' => $t->keterangan,
                'kategori' => $t->kategori ?? 'Kas Masuk',
                'tanggal' => Carbon::parse($t->tanggal)->toDateString(),
                'jumlah' => (float) $t->jumlah,
            ]);

        $transaksi = $filtered
            ->sortByDesc(fn (Transaction $t) => [$t->tanggal, $t->id])
            ->values()
            ->map(fn (Transaction $t) => [
                'id' => $t->id,
                'booking_id' => $t->booking_id,
                'honor_payment_id' => $t->honor_payment_id,
                'sumber' => $t->sumber ?? ($t->booking_id ? 'event' : 'operasional'),
                'jenis' => $t->jenis,
                'kategori' => $t->kategori ?? ($t->jenis === 'pemasukan' ? 'Kas Masuk' : 'Operasional'),
                'keterangan' => $t->keterangan,
                'catatan' => $t->catatan,
                'status_label' => $t->status_label,
                'jumlah' => (float) $t->jumlah,
                'tanggal' => Carbon::parse($t->tanggal)->toDateString(),
                'booking_nama' => $t->booking ? $t->booking->jenis_acara : null,
                'client_nama' => $t->booking?->client?->nama,
            ]);

        return [
            'bulan' => $ym,
            'filter' => $filter,
            'ringkasan' => [
                'laba_bersih' => round($labaBersih, 2),
                'margin_persen' => $marginPersen,
                'total_tagihan' => round($totalTagihan, 2),
                'diterima_event' => round($diterimaEvent, 2),
                'sisa_tagihan' => round(max(0, $totalTagihan - $diterimaEvent), 2),
                'pemasukan' => round($pemasukan, 2),
                'pengeluaran' => round($pengeluaran, 2),
                'kas_sanggar' => $kasDariEvent,
                'kas_masuk_langsung' => round($kasMasukLangsung, 2),
                'kas_operasional_keluar' => round($kasKeluarOps, 2),
                'kas_bersih_bulan' => $kasBersihBulan,
                'saldo_kas_akumulasi' => $saldoKasAkumulasi,
                'saldo_kas_sekarang' => $saldoKasSekarang,
                'tanggal_posisi_kas' => $todayStr,
                'dana_honor' => $danaHonorTotal,
                'honor_terbayar' => round($honorTerbayar, 2),
            ],
            'profit_per_event' => $profitEventRows,
            'rincian_masuk' => $rincianMasuk,
            'rincian_keluar' => $rincianKeluar,
            'bookings_bulan' => $profitEventRows,
            'transaksi' => $transaksi,
        ];
    }

    public function monthlyIndex(Request $request)
    {
        $awal = $this->parseBulan($request->query('bulan'));
        $filter = in_array($request->query('filter'), self::VALID_FILTERS)
            ? $request->query('filter')
            : 'semua';

        return response()->json($this->buildMonthlyPayload($awal, $filter));
    }

    public function monthlyStore(Request $request)
    {
        $data = $request->validate([
            'booking_id' => 'nullable|exists:bookings,id',
            'sumber' => 'required|in:event,operasional',
            'jenis' => 'required|in:pemasukan,pengeluaran',
            'kategori' => 'required|string|max:80',
            'keterangan' => 'required|string|max:255',
            'catatan' => 'nullable|string|max:255',
            'status_label' => 'nullable|string|max:80',
            'jumlah' => 'required|numeric|min:1|max:9999999999',
            'tanggal' => 'required|date',
        ]);

        if ($data['sumber'] === 'operasional') {
            $data['booking_id'] = null;
        }

        $tx = Transaction::create($data);
        $this->updateBookingStatus($tx->booking_id);

        $awal = Carbon::parse($tx->tanggal)->startOfMonth();
        $filter = in_array($request->input('filter'), self::VALID_FILTERS)
            ? $request->input('filter')
            : 'semua';

        return response()->json($this->buildMonthlyPayload($awal, $filter), 201);
    }

    public function monthlyUpdate(Request $request, Transaction $transaction)
    {
        $oldBookingId = $transaction->booking_id;
        $data = $request->validate([
            'booking_id' => 'nullable|exists:bookings,id',
            'sumber' => 'required|in:event,operasional',
            'jenis' => 'required|in:pemasukan,pengeluaran',
            'kategori' => 'required|string|max:80',
            'keterangan' => 'required|string|max:255',
            'catatan' => 'nullable|string|max:255',
            'status_label' => 'nullable|string|max:80',
            'jumlah' => 'required|numeric|min:1|max:9999999999',
            'tanggal' => 'required|date',
        ]);

        if ($data['sumber'] === 'operasional') {
            $data['booking_id'] = null;
        }

        $transaction->update($data);
        $this->updateBookingStatus($oldBookingId);
        $this->updateBookingStatus($transaction->booking_id);

        $awal = Carbon::parse($transaction->tanggal)->startOfMonth();
        $filter = in_array($request->input('filter'), self::VALID_FILTERS)
            ? $request->input('filter')
            : 'semua';

        return response()->json($this->buildMonthlyPayload($awal, $filter));
    }

    public function monthlyDestroy(Request $request, Transaction $transaction)
    {
        $bookingId = $transaction->booking_id;
        $awal = Carbon::parse($transaction->tanggal)->startOfMonth();
        $transaction->delete();
        $this->updateBookingStatus($bookingId);

        $filter = in_array($request->query('filter'), self::VALID_FILTERS)
            ? $request->query('filter')
            : 'semua';

        return response()->json($this->buildMonthlyPayload($awal, $filter));
    }

    // Atur profit kas sanggar per event (persentase atau nominal tetap)
    public function updateBookingKas(Request $request, Booking $booking)
    {
        $data = $request->validate([
            'kas_tipe' => 'required|in:persen,nominal',
            'kas_nilai' => 'required|numeric|min:0|max:9999999999',
            'bulan' => 'nullable|string',
            'filter' => 'nullable|in:semua,masuk,keluar,operasional',
        ]);

        if ($data['kas_tipe'] === 'persen' && $data['kas_nilai'] > 100) {
            return response()->json(['message' => 'Persentase maksimal 100%.'], 422);
        }

        $booking->update([
            'kas_tipe' => $data['kas_tipe'],
            'kas_nilai' => $data['kas_nilai'],
        ]);

        $awal = $this->parseBulan($data['bulan'] ?? Carbon::parse($booking->tanggal)->format('Y-m'));
        $filter = $data['filter'] ?? 'semua';

        return response()->json($this->buildMonthlyPayload($awal, $filter));
    }
}
