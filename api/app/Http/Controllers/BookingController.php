<?php

namespace App\Http\Controllers;

use App\Models\Booking;
use App\Models\Client;
use App\Models\Transaction;
use Carbon\Carbon;
use Illuminate\Http\Request;

class BookingController extends Controller
{
    private function rules(): array
    {
        return [
            'client_id' => 'nullable|exists:clients,id',
            'klien_baru' => 'nullable|array',
            'klien_baru.nama' => 'required_without:client_id|nullable|string|max:255',
            'klien_baru.no_wa' => 'nullable|string|max:20',
            'klien_baru.sumber' => 'nullable|in:WhatsApp,Instagram',
            'jenis_acara' => 'required|string|max:255',
            'tanggal' => 'required|date',
            'jam_mulai' => 'nullable|date_format:H:i',
            'jam_selesai' => 'nullable|date_format:H:i',
            'lokasi' => 'nullable|string|max:255',
            'link_maps' => 'nullable|url|max:500',
            'total_biaya' => 'required|numeric|min:0|max:9999999999',
            'status' => 'required|in:dp,lunas,selesai,batal',
            'catatan' => 'nullable|string',
            'dance_ids' => 'array',
            'dance_ids.*' => 'exists:dances,id',
            'bayar_awal' => 'nullable|numeric|min:0|max:9999999999',
            'tanggal_bayar' => 'nullable|date',
        ];
    }

    // Jika client_id kosong, buat klien baru dari klien_baru
    private function siapkan(array $data): array
    {
        if (empty($data['client_id'])) {
            $data['client_id'] = Client::create([
                'nama' => $data['klien_baru']['nama'],
                'no_wa' => $data['klien_baru']['no_wa'] ?? null,
                'sumber' => $data['klien_baru']['sumber'] ?? 'WhatsApp',
            ])->id;
        }
        unset($data['klien_baru']);

        return $data;
    }

    // Sinkronkan pembayaran booking ke Pembukuan agar asal uang masuk & tanggalnya selalu tercatat
    private function sinkronPembayaran(Booking $booking, ?float $bayarAwal, ?string $tanggalBayar): void
    {
        $booking->loadMissing('client');
        $sudahBayar = (float) $booking->transactions()->where('jenis', 'pemasukan')->sum('jumlah');
        $tgl = $tanggalBayar ?: Carbon::today()->toDateString();
        $klien = $booking->client?->nama ?? '-';

        if ($bayarAwal !== null && $bayarAwal > 0) {
            $lunas = $booking->status === 'lunas' || ($booking->total_biaya > 0 && ($sudahBayar + $bayarAwal) >= (float) $booking->total_biaya);
            Transaction::create([
                'booking_id' => $booking->id,
                'sumber' => 'event',
                'jenis' => 'pemasukan',
                'kategori' => $lunas ? 'Pelunasan' : 'DP Masuk',
                'keterangan' => ($lunas ? 'Pelunasan ' : 'DP ') . $booking->jenis_acara,
                'catatan' => "$klien • Dari form booking",
                'status_label' => $lunas ? 'Terverifikasi' : 'DP Masuk',
                'jumlah' => $bayarAwal,
                'tanggal' => $tgl,
            ]);
            return;
        }

        // Jika status diubah menjadi lunas dan belum lunas di pembukuan, catat sisa pelunasan otomatis
        if ($booking->status === 'lunas' && (float) $booking->total_biaya > $sudahBayar) {
            $selisih = (float) $booking->total_biaya - $sudahBayar;
            Transaction::create([
                'booking_id' => $booking->id,
                'sumber' => 'event',
                'jenis' => 'pemasukan',
                'kategori' => 'Pelunasan',
                'keterangan' => 'Pelunasan ' . $booking->jenis_acara,
                'catatan' => "$klien • Otomatis saat status lunas",
                'status_label' => 'Terverifikasi',
                'jumlah' => $selisih,
                'tanggal' => $tgl,
            ]);
        }
    }

    private function bentrok(string $tanggal, ?int $exceptId = null): array
    {
        return Booking::with('client')
            ->whereDate('tanggal', $tanggal)
            ->where('status', '!=', 'batal')
            ->when($exceptId, fn ($q) => $q->where('id', '!=', $exceptId))
            ->get()
            ->map(fn ($b) => $b->jenis_acara . ' (' . ($b->client->nama ?? '-') . ')')
            ->all();
    }

    public function index()
    {
        return Booking::with(['client', 'dances'])
            ->withSum(['transactions as dibayar' => fn ($q) => $q->where('jenis', 'pemasukan')], 'jumlah')
            ->orderBy('tanggal', 'desc')
            ->get();
    }

    public function store(Request $request)
    {
        $validated = $request->validate($this->rules());
        $bayarAwal = isset($validated['bayar_awal']) ? (float) $validated['bayar_awal'] : null;
        $tglBayar = $validated['tanggal_bayar'] ?? null;

        $data = $this->siapkan($validated);
        $booking = Booking::create(collect($data)->except(['dance_ids', 'bayar_awal', 'tanggal_bayar'])->toArray());
        $booking->dances()->sync($data['dance_ids'] ?? []);

        $this->sinkronPembayaran($booking, $bayarAwal, $tglBayar);

        $booking->load(['client', 'dances']);
        $booking->setAttribute('dibayar', (float) $booking->transactions()->where('jenis', 'pemasukan')->sum('jumlah'));
        $booking->setAttribute('bentrok', $this->bentrok($data['tanggal'], $booking->id));

        return response()->json($booking, 201);
    }

    public function show(Booking $booking)
    {
        return $booking->load(['client', 'dances']);
    }

    public function update(Request $request, Booking $booking)
    {
        $validated = $request->validate($this->rules());
        $bayarAwal = isset($validated['bayar_awal']) ? (float) $validated['bayar_awal'] : null;
        $tglBayar = $validated['tanggal_bayar'] ?? null;

        $data = $this->siapkan($validated);
        $booking->update(collect($data)->except(['dance_ids', 'bayar_awal', 'tanggal_bayar'])->toArray());
        if ($request->has('dance_ids')) {
            $booking->dances()->sync($data['dance_ids']);
        }

        $this->sinkronPembayaran($booking, $bayarAwal, $tglBayar);

        $booking->load(['client', 'dances']);
        $booking->setAttribute('dibayar', (float) $booking->transactions()->where('jenis', 'pemasukan')->sum('jumlah'));
        $booking->setAttribute('bentrok', $this->bentrok($data['tanggal'], $booking->id));

        return $booking;
    }

    public function destroy(Booking $booking)
    {
        if (\DB::table('transactions')->where('booking_id', $booking->id)->exists()) {
            return response()->json(
                ['message' => 'Booking sudah punya catatan keuangan. Ubah statusnya menjadi batal saja.'],
                422
            );
        }

        $booking->delete();

        return response()->json(null, 204);
    }
}
