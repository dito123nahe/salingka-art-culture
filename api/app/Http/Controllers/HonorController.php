<?php

namespace App\Http\Controllers;

use App\Models\Booking;
use App\Models\BookingAssignment;
use App\Models\HonorPayment;
use App\Models\Transaction;
use Illuminate\Http\Request;

class HonorController extends Controller
{
    /**
     * Sinkronkan daftar pemain yang ditugaskan di booking ini ke honor_payments
     * dengan nominal awal 0 (manajer yang menentukan nominal masing-masing, tidak dibagi rata).
     *
     * @return array<int, string> map member_id => daftar peran
     */
    private function syncPlayersAndRoles(Booking $booking): array
    {
        $assignments = BookingAssignment::query()
            ->join('booking_dances', 'booking_dances.id', '=', 'booking_assignments.booking_dance_id')
            ->join('roles', 'roles.id', '=', 'booking_assignments.role_id')
            ->where('booking_dances.booking_id', $booking->id)
            ->select(
                'booking_assignments.member_id',
                'booking_assignments.booking_dance_id',
                'roles.nama_peran'
            )
            ->get();

        $perMember = $assignments->groupBy('member_id');
        $roleMap = [];

        foreach ($perMember as $memberId => $items) {
            $n = $items->pluck('booking_dance_id')->unique()->count();
            $roles = $items->pluck('nama_peran')->unique()->values()->implode(', ');
            $roleMap[(int) $memberId] = $roles;

            $existing = HonorPayment::where('booking_id', $booking->id)
                ->where('member_id', $memberId)
                ->first();

            if (! $existing) {
                HonorPayment::create([
                    'booking_id' => $booking->id,
                    'member_id' => $memberId,
                    'jumlah_penampilan' => $n,
                    'jumlah_honor' => 0,
                    'status_bayar' => 'belum',
                ]);
            } elseif ($existing->jumlah_penampilan !== $n) {
                $existing->update(['jumlah_penampilan' => $n]);
            }
        }

        // Hapus slot pemain yang sudah dicabut penugasannya jika belum dibayar & nominal masih 0
        $assignedIds = array_keys($roleMap);
        HonorPayment::where('booking_id', $booking->id)
            ->where('status_bayar', '!=', 'sudah')
            ->where('jumlah_honor', '<=', 0)
            ->when(! empty($assignedIds), fn ($q) => $q->whereNotIn('member_id', $assignedIds))
            ->when(empty($assignedIds), fn ($q) => $q)
            ->delete();

        return $roleMap;
    }

    private function hasil(Booking $booking)
    {
        $roleMap = $this->syncPlayersAndRoles($booking);
        $fin = TransactionController::hitungKeuanganBooking($booking->fresh());

        $rows = HonorPayment::with('member')
            ->where('booking_id', $booking->id)
            ->get()
            ->sortBy(fn ($h) => $h->member->nama)
            ->values()
            ->map(fn ($h) => [
                'id' => $h->id,
                'member_id' => $h->member_id,
                'nama' => $h->member->nama,
                'peran' => $roleMap[$h->member_id] ?? '-',
                'bank' => $h->member->bank,
                'no_rekening' => $h->member->no_rekening,
                'atas_nama' => $h->member->atas_nama,
                'jumlah_penampilan' => $h->jumlah_penampilan,
                'jumlah_honor' => (float) $h->jumlah_honor,
                'status_bayar' => $h->status_bayar,
                'tanggal_bayar' => $h->tanggal_bayar,
            ]);

        $dana = $fin['dana_honor'];
        $total = (float) $rows->sum('jumlah_honor');
        $sudahCount = $rows->where('status_bayar', 'sudah')->count();

        return response()->json([
            'pemasukan' => $fin['masuk'],
            'biaya_event' => $fin['biaya_event'],
            'laba_event' => $fin['laba_sebelum_honor'],
            'kas_tipe' => $booking->kas_tipe ?? 'nominal',
            'kas_nilai' => (float) ($booking->kas_nilai ?? 0),
            'kas_sanggar' => $fin['kas_sanggar'],
            'dana_honor' => $dana,
            'total_dibagikan' => round($total, 2),
            'selisih' => round($dana - $total, 2),
            'jumlah_pemain' => $rows->count(),
            'sudah_dibayar_count' => $sudahCount,
            'data' => $rows,
        ]);
    }

    public function index(Booking $booking)
    {
        return $this->hasil($booking);
    }

    // Muat ulang daftar pemain yang ditugaskan tanpa membagi rata nominal honor
    public function hitung(Booking $booking)
    {
        $hasAssignments = BookingAssignment::query()
            ->join('booking_dances', 'booking_dances.id', '=', 'booking_assignments.booking_dance_id')
            ->where('booking_dances.booking_id', $booking->id)
            ->exists();

        if (! $hasAssignments) {
            return response()->json(
                ['message' => 'Belum ada pemain yang ditugaskan di booking ini.'],
                422
            );
        }

        return $this->hasil($booking);
    }

    // Atur pembagian kas sanggar & dana honor langsung dari layar Honor
    public function updateKas(Request $request, Booking $booking)
    {
        $data = $request->validate([
            'kas_tipe' => 'required|in:persen,nominal',
            'kas_nilai' => 'required|numeric|min:0|max:9999999999',
        ]);

        if ($data['kas_tipe'] === 'persen' && $data['kas_nilai'] > 100) {
            return response()->json(['message' => 'Persentase maksimal 100%.'], 422);
        }

        $booking->update($data);

        return $this->hasil($booking->fresh());
    }

    // Ubah nominal atau status bayar satu pemain (terintegrasi ke Pembukuan & Kas Sanggar)
    public function update(Request $request, Booking $booking, HonorPayment $honor)
    {
        if ($honor->booking_id !== $booking->id) {
            return response()->json(['message' => 'Data tidak ditemukan.'], 404);
        }

        $data = $request->validate([
            'jumlah_honor' => 'sometimes|numeric|min:0|max:9999999999',
            'status_bayar' => 'sometimes|in:belum,sudah',
        ]);

        if (isset($data['status_bayar'])) {
            $data['tanggal_bayar'] = $data['status_bayar'] === 'sudah' ? now()->toDateString() : null;
        }

        $honor->update($data);
        $honor->load('member');

        if ($honor->status_bayar === 'sudah' && (float) $honor->jumlah_honor > 0) {
            Transaction::updateOrCreate(
                ['honor_payment_id' => $honor->id],
                [
                    'booking_id' => $booking->id,
                    'sumber' => 'event',
                    'jenis' => 'pengeluaran',
                    'kategori' => 'Bagi Hasil',
                    'keterangan' => 'Honor ' . ($honor->member->nama ?? 'Anggota'),
                    'catatan' => $booking->jenis_acara . ' • ' . $honor->jumlah_penampilan . 'x tampil',
                    'status_label' => 'Disalurkan',
                    'jumlah' => (float) $honor->jumlah_honor,
                    'tanggal' => $honor->tanggal_bayar ?? now()->toDateString(),
                ]
            );
        } else {
            Transaction::where('honor_payment_id', $honor->id)->delete();
        }

        return $this->hasil($booking);
    }
}
