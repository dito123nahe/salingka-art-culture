<?php

namespace App\Http\Controllers;

use App\Models\AppSetting;
use App\Models\Booking;
use App\Models\MessageTemplate;
use Illuminate\Http\Request;

class ScheduleController extends Controller
{
    private const DEFAULT_LATIHAN = [
        'hari' => '6', // 0=Minggu ... 6=Sabtu
        'waktu' => '19.00 WIB - selesai',
        'jam_mulai' => '19:00',
        'tempat' => 'Rumah Gadang Gebu Minang',
        'maps' => 'https://maps.app.goo.gl/KmFsnURarUzkJCHH6',
    ];

    private const TPL_LATIHAN = "*REMINDER*\n\n*[LATIHAN RUTIN SALINGKA ART & CULTURE]*\n\n🌷 *Halo, Dunsanak Salingka Art & Culture* 💃🏻✨\n\nKami beritahukan bahwa *Latihan Rutin Sanggar* akan dilaksanakan pada :\n\n📅 *Hari:* {hari_tanggal}\n⏰ *Waktu:* {waktu}\n📍 *Tempat:* {tempat} ({maps})\n\nSemoga teman-teman bisa hadir semuanya, yaa! Kita latihan bareng, tingkatkan kemampuan, dan jaga kekompakan sesama dunsanak salingka 🤗💗\n\nSampai ketemu, teman-teman! Semangat terus untuk kedepannya! 🌸🔥\n\nDepartemen Seni dan Olahraga\n===================\n#IMAMISURABAYA\n#SALINGKAART&CULTURE\n#MAHASISWAMINANG";

    private const TPL_EVENT = "*REMINDER*\n\n*[EVENT SALINGKA ART & CULTURE]*\n\n🌷 *Halo, Dunsanak Salingka Art & Culture* 💃🏻✨\n\nKami beritahukan bahwa akan ada *{acara}* pada :\n\n📅 *Hari:* {hari_tanggal}\n⏰ *Waktu:* {waktu}\n📍 *Tempat:* {tempat} ({maps})\n💃 *Tari:* {tari}\n\nMohon yang bertugas hadir tepat waktu dan mempersiapkan diri ya! 🤗💗\n\nDepartemen Seni dan Olahraga\n===================\n#IMAMISURABAYA\n#SALINGKAART&CULTURE\n#MAHASISWAMINANG";

    private function setting(string $k, $default = null)
    {
        return AppSetting::where('kunci', $k)->value('nilai') ?? $default;
    }

    private function latihan(): array
    {
        return [
            'hari' => (string) $this->setting('latihan_hari', self::DEFAULT_LATIHAN['hari']),
            'jam_mulai' => $this->setting('latihan_jam_mulai', self::DEFAULT_LATIHAN['jam_mulai']),
            'waktu' => $this->setting('latihan_waktu', self::DEFAULT_LATIHAN['waktu']),
            'tempat' => $this->setting('latihan_tempat', self::DEFAULT_LATIHAN['tempat']),
            'maps' => $this->setting('latihan_maps', self::DEFAULT_LATIHAN['maps']),
        ];
    }

    // Kalender: pengaturan latihan + event booking (bulan tertentu)
    public function kalender(Request $request)
    {
        $request->validate(['bulan' => 'required|date_format:Y-m']);
        [$y, $m] = explode('-', $request->query('bulan'));

        $events = Booking::with(['client', 'dances'])
            ->whereYear('tanggal', $y)->whereMonth('tanggal', $m)
            ->where('status', '!=', 'batal')
            ->orderBy('tanggal')->get();

        return response()->json([
            'latihan' => $this->latihan(),
            'events' => $events,
        ]);
    }

    public function updateLatihan(Request $request)
    {
        $data = $request->validate([
            'hari' => 'required|integer|between:0,6',
            'jam_mulai' => 'required|date_format:H:i',
            'waktu' => 'required|string|max:100',
            'tempat' => 'required|string|max:255',
            'maps' => 'nullable|url|max:500',
        ]);
        foreach ($data as $k => $v) {
            AppSetting::updateOrCreate(['kunci' => "latihan_$k"], ['nilai' => $v]);
        }

        return response()->json($this->latihan());
    }

    public function templates()
    {
        return [
            'latihan' => MessageTemplate::where('kode', 'latihan')->value('isi') ?? self::TPL_LATIHAN,
            'event' => MessageTemplate::where('kode', 'event')->value('isi') ?? self::TPL_EVENT,
        ];
    }

    public function updateTemplate(Request $request, string $kode)
    {
        if (!in_array($kode, ['latihan', 'event'])) {
            return response()->json(['message' => 'Template tidak dikenal.'], 404);
        }
        $data = $request->validate(['isi' => 'required|string|max:5000']);
        MessageTemplate::updateOrCreate(['kode' => $kode], ['isi' => $data['isi']]);

        return response()->json($this->templates());
    }
}