import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:url_launcher/url_launcher.dart';

import '../services/api_service.dart';
import 'template_screen.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _fokus = DateTime.now();
  DateTime _dipilih = DateTime.now();
  Map<String, dynamic> _latihan = {};
  List<dynamic> _events = [];
  Map<String, dynamic> _tpl = {};
  bool _loading = true;
  String? _error;

  String _bulanStr(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}';

  @override
  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final k = await ApiService.dio.get(
        '/kalender',
        queryParameters: {'bulan': _bulanStr(_fokus)},
      );
      final t = await ApiService.dio.get('/templates');
      _latihan = Map<String, dynamic>.from(k.data['latihan']);
      _events = k.data['events'];
      _tpl = Map<String, dynamic>.from(t.data);
    } catch (e) {
      _error = 'Gagal memuat kalender. Pastikan server berjalan.';
    }
    if (mounted) setState(() => _loading = false);
  }

  // DateTime.weekday: Senin=1..Minggu=7 ; server: Minggu=0..Sabtu=6
  void initState() {
    super.initState();
    _load();
  }

  bool _hariLatihan(DateTime d) =>
      (d.weekday % 7) == (int.tryParse('${_latihan['hari']}') ?? 6);

  List<dynamic> _eventsHari(DateTime d) => _events
      .where((e) => '${e['tanggal']}'.substring(0, 10) == _fmt(d))
      .toList();

  String _fmt(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  String _hariTanggal(DateTime d) =>
      DateFormat('EEEE, dd MMMM yyyy', 'id_ID').format(d);

  String _isi(String tpl, Map<String, String> v) {
    var s = tpl;
    v.forEach((k, val) => s = s.replaceAll('{$k}', val));
    return s;
  }

  String _pesanLatihan(DateTime d) => _isi('${_tpl['latihan']}', {
    'hari_tanggal': _hariTanggal(d),
    'waktu': '${_latihan['waktu']}',
    'tempat': '${_latihan['tempat']}',
    'maps': '${_latihan['maps'] ?? ''}',
  });

  String _pesanEvent(Map e, DateTime d) {
    final tari = (e['dances'] as List? ?? [])
        .map((x) => x['nama_tari'])
        .join(', ');
    final jam = e['jam_mulai'] != null
        ? '${'${e['jam_mulai']}'.substring(0, 5)} WIB'
              '${e['jam_selesai'] != null ? ' - ${'${e['jam_selesai']}'.substring(0, 5)} WIB' : ' - selesai'}'
        : 'Menyusul';
    return _isi('${_tpl['event']}', {
      'acara': '${e['jenis_acara']}',
      'klien': '${e['client']?['nama'] ?? '-'}',
      'hari_tanggal': _hariTanggal(d),
      'waktu': jam,
      'tempat': '${e['lokasi'] ?? '-'}',
      'maps': '${e['link_maps'] ?? ''}',
      'tari': tari.isEmpty ? '-' : tari,
    });
  }

  void _tampilPesan(String judul, String pesan) {
    final c = TextEditingController(text: pesan);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(ctx).viewInsets.bottom,
          left: 16,
          right: 16,
          top: 16,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(judul, style: Theme.of(ctx).textTheme.titleMedium),
            const SizedBox(height: 8),
            TextField(
              controller: c,
              maxLines: 12,
              minLines: 8,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                helperText: 'Pesan boleh diedit sebelum dikirim',
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.copy),
                    label: const Text('Salin'),
                    onPressed: () async {
                      await Clipboard.setData(ClipboardData(text: c.text));
                      if (ctx.mounted) {
                        ScaffoldMessenger.of(ctx).showSnackBar(
                          const SnackBar(
                            content: Text('Tersalin, tempel ke grup WhatsApp'),
                          ),
                        );
                      }
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.send),
                    label: const Text('WhatsApp'),
                    onPressed: () => launchUrl(
                      Uri.parse(
                        'https://wa.me/?text=${Uri.encodeComponent(c.text)}',
                      ),
                      mode: LaunchMode.externalApplication,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Future<void> _aturLatihan() async {
    final hari = ValueNotifier<int>(int.tryParse('${_latihan['hari']}') ?? 6);
    final jam = TextEditingController(
      text: '${_latihan['jam_mulai'] ?? '19:00'}',
    );
    final waktu = TextEditingController(text: '${_latihan['waktu'] ?? ''}');
    final tempat = TextEditingController(text: '${_latihan['tempat'] ?? ''}');
    final maps = TextEditingController(text: '${_latihan['maps'] ?? ''}');
    const namaHari = [
      'Minggu',
      'Senin',
      'Selasa',
      'Rabu',
      'Kamis',
      'Jumat',
      'Sabtu',
    ];

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Jadwal latihan rutin'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ValueListenableBuilder<int>(
                valueListenable: hari,
                builder: (_, v, __) => DropdownButtonFormField<int>(
                  initialValue: v,
                  decoration: const InputDecoration(labelText: 'Hari'),
                  items: [
                    for (var i = 0; i < 7; i++)
                      DropdownMenuItem(value: i, child: Text(namaHari[i])),
                  ],
                  onChanged: (x) => hari.value = x!,
                ),
              ),
              TextField(
                controller: jam,
                decoration: const InputDecoration(
                  labelText: 'Jam mulai (HH:mm)',
                ),
              ),
              TextField(
                controller: waktu,
                decoration: const InputDecoration(
                  labelText: 'Teks waktu di pesan',
                ),
              ),
              TextField(
                controller: tempat,
                decoration: const InputDecoration(labelText: 'Tempat'),
              ),
              TextField(
                controller: maps,
                decoration: const InputDecoration(labelText: 'Link maps'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await ApiService.dio.put(
        '/kalender/latihan',
        data: {
          'hari': hari.value,
          'jam_mulai': jam.text.trim(),
          'waktu': waktu.text.trim(),
          'tempat': tempat.text.trim(),
          'maps': maps.text.trim().isEmpty ? null : maps.text.trim(),
        },
      );
      await _load();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Gagal menyimpan. Cek format jam (19:00) dan link maps (https://)',
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final events = _eventsHari(_dipilih);
    final latihanHariIni = _hariLatihan(_dipilih);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kalender Sanggar'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_calendar),
            tooltip: 'Atur jadwal latihan',
            onPressed: _loading ? null : _aturLatihan,
          ),
          IconButton(
            icon: const Icon(Icons.description),
            tooltip: 'Template pesan',
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const TemplateScreen()),
              );
              _load();
            },
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(child: Text(_error!))
          : ListView(
              children: [
                TableCalendar(
                  locale: 'id_ID',
                  firstDay: DateTime(2024),
                  lastDay: DateTime(2030),
                  focusedDay: _fokus,
                  selectedDayPredicate: (d) => isSameDay(d, _dipilih),
                  onDaySelected: (s, f) => setState(() {
                    _dipilih = s;
                    _fokus = f;
                  }),
                  onPageChanged: (f) {
                    _fokus = f;
                    _load();
                  },
                  calendarFormat: CalendarFormat.month,
                  availableCalendarFormats: const {
                    CalendarFormat.month: 'Bulan',
                  },
                  eventLoader: (d) => [
                    if (_hariLatihan(d)) 'latihan',
                    ..._eventsHari(d),
                  ],
                ),
                const Divider(),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    _hariTanggal(_dipilih),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                if (latihanHariIni)
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.self_improvement),
                      title: const Text('Latihan rutin'),
                      subtitle: Text(
                        '${_latihan['waktu']}\n${_latihan['tempat']}',
                      ),
                      isThreeLine: true,
                      trailing: IconButton(
                        icon: const Icon(Icons.campaign),
                        tooltip: 'Buat broadcast',
                        onPressed: () => _tampilPesan(
                          'Broadcast latihan',
                          _pesanLatihan(_dipilih),
                        ),
                      ),
                    ),
                  ),
                for (final e in events)
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.event),
                      title: Text(
                        '${e['jenis_acara']} - ${e['client']?['nama'] ?? '-'}',
                      ),
                      subtitle: Text(
                        '${e['lokasi'] ?? '-'}\nStatus: ${e['status']}',
                      ),
                      isThreeLine: true,
                      trailing: IconButton(
                        icon: const Icon(Icons.campaign),
                        tooltip: 'Buat broadcast',
                        onPressed: () => _tampilPesan(
                          'Broadcast event',
                          _pesanEvent(e, _dipilih),
                        ),
                      ),
                    ),
                  ),
                if (!latihanHariIni && events.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('Tidak ada jadwal di tanggal ini.'),
                  ),
              ],
            ),
    );
  }
}
