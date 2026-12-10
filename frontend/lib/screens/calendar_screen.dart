import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:table_calendar/table_calendar.dart';

import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/broadcast_sheet.dart';
import '../widgets/curved_header.dart';
import '../widgets/error_state.dart';
import '../widgets/icon_badge.dart';
import '../widgets/shimmer_loading.dart';
import '../widgets/status_chip.dart';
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

  String _fmt(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  String _hariTanggal(DateTime d) =>
      DateFormat('EEEE, dd MMMM yyyy', 'id_ID').format(d);

  @override
  void initState() {
    super.initState();
    _load();
  }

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
  bool _hariLatihan(DateTime d) =>
      (d.weekday % 7) == (int.tryParse('${_latihan['hari']}') ?? 6);

  List<dynamic> _eventsHari(DateTime d) => _events
      .where((e) => '${e['tanggal']}'.substring(0, 10) == _fmt(d))
      .toList();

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
                builder: (_, v, _) => DropdownButtonFormField<int>(
                  initialValue: v,
                  decoration: const InputDecoration(labelText: 'Hari'),
                  items: [
                    for (var i = 0; i < 7; i++)
                      DropdownMenuItem(value: i, child: Text(namaHari[i])),
                  ],
                  onChanged: (x) => hari.value = x!,
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: jam,
                decoration: const InputDecoration(
                  labelText: 'Jam mulai (HH:mm)',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: waktu,
                decoration: const InputDecoration(
                  labelText: 'Teks waktu di pesan',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: tempat,
                decoration: const InputDecoration(labelText: 'Tempat'),
              ),
              const SizedBox(height: 10),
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
          FilledButton(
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

  void _lompatHariIni() {
    final now = DateTime.now();
    final bedaBulan = now.year != _fokus.year || now.month != _fokus.month;
    setState(() {
      _fokus = now;
      _dipilih = now;
    });
    if (bedaBulan) _load();
  }

  Widget _titik(Color c) => Container(
    width: 6,
    height: 6,
    margin: const EdgeInsets.symmetric(horizontal: 1.5),
    decoration: BoxDecoration(color: c, shape: BoxShape.circle),
  );

  Widget _penanda(DateTime d) {
    final latihan = _hariLatihan(d);
    final event = _eventsHari(d).isNotEmpty;
    if (!latihan && !event) return const SizedBox();
    return Positioned(
      bottom: 4,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (latihan) _titik(AppTheme.marun),
          if (event) _titik(AppTheme.emas),
        ],
      ),
    );
  }

  Widget _legenda(Color c, String t) => Row(
    children: [
      Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(color: c, shape: BoxShape.circle),
      ),
      const SizedBox(width: 6),
      Text(t, style: const TextStyle(fontSize: 12)),
      const SizedBox(width: 14),
    ],
  );

  Widget _kartuAgenda({
    required IconData ikon,
    required Color warna,
    required String judul,
    required String sub,
    Widget? chip,
    required VoidCallback onBroadcast,
  }) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Container(
        decoration: BoxDecoration(
          border: Border(left: BorderSide(color: warna, width: 5)),
        ),
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            IconBadge(ikon, color: warna),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    judul,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(sub, style: Theme.of(context).textTheme.bodySmall),
                  if (chip != null) ...[const SizedBox(height: 6), chip],
                ],
              ),
            ),
            IconButton.filledTonal(
              icon: const Icon(LucideIcons.megaphone, size: 18),
              tooltip: 'Buat broadcast',
              onPressed: onBroadcast,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final events = _eventsHari(_dipilih);
    final latihanHariIni = _hariLatihan(_dipilih);
    final totalAgenda = events.length + (latihanHariIni ? 1 : 0);
    final dark = AppTheme.isDark(context);
    final headerColor = dark ? AppTheme.emasTerang : AppTheme.marun;

    return Scaffold(
      body: Column(
        children: [
          CurvedHeader(
            judul: 'Kalender Sanggar',
            subjudul: 'Latihan rutin dan jadwal pementasan',
            aksi: [
              IconButton(
                icon: const Icon(LucideIcons.calendarCheck2, color: Colors.white),
                tooltip: 'Kembali ke hari ini',
                onPressed: _lompatHariIni,
              ),
              IconButton(
                icon: const Icon(LucideIcons.calendarCog, color: Colors.white),
                tooltip: 'Atur jadwal latihan',
                onPressed: _loading ? null : _aturLatihan,
              ),
              IconButton(
                icon: const Icon(LucideIcons.fileText, color: Colors.white),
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
          Expanded(
            child: _loading
                ? const ListShimmer(count: 3, itemHeight: 140)
                : _error != null
                ? ErrorState(pesan: _error!, onRetry: _load)
                : RefreshIndicator(
                    onRefresh: _load,
                    child: ListView(
                      padding: const EdgeInsets.all(12),
                      children: [
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(8, 8, 8, 12),
                            child: Column(
                              children: [
                                TableCalendar(
                                  locale: 'id_ID',
                                  firstDay: DateTime(2024),
                                  lastDay: DateTime(2030),
                                  focusedDay: _fokus,
                                  startingDayOfWeek: StartingDayOfWeek.monday,
                                  selectedDayPredicate: (d) =>
                                      isSameDay(d, _dipilih),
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
                                  headerStyle: HeaderStyle(
                                    titleCentered: true,
                                    formatButtonVisible: false,
                                    titleTextStyle: TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w700,
                                      color: headerColor,
                                    ),
                                    leftChevronIcon: Icon(
                                      Icons.chevron_left,
                                      color: headerColor,
                                    ),
                                    rightChevronIcon: Icon(
                                      Icons.chevron_right,
                                      color: headerColor,
                                    ),
                                  ),
                                  daysOfWeekStyle: DaysOfWeekStyle(
                                    weekdayStyle: TextStyle(
                                      fontSize: 12,
                                      color: AppTheme.mutedText(context),
                                      fontWeight: FontWeight.w600,
                                    ),
                                    weekendStyle: TextStyle(
                                      fontSize: 12,
                                      color: headerColor,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  calendarStyle: CalendarStyle(
                                    outsideDaysVisible: false,
                                    defaultTextStyle: TextStyle(
                                      color: dark
                                          ? AppTheme.teksGelap
                                          : AppTheme.netral,
                                    ),
                                    todayDecoration: BoxDecoration(
                                      color: AppTheme.emas.withValues(
                                        alpha: 0.35,
                                      ),
                                      shape: BoxShape.circle,
                                    ),
                                    todayTextStyle: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: dark
                                          ? Colors.white
                                          : AppTheme.netral,
                                    ),
                                    selectedDecoration: const BoxDecoration(
                                      color: AppTheme.marun,
                                      shape: BoxShape.circle,
                                    ),
                                    weekendTextStyle: TextStyle(
                                      color: headerColor,
                                    ),
                                  ),
                                  calendarBuilders: CalendarBuilders(
                                    markerBuilder: (_, d, _) => _penanda(d),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    _legenda(AppTheme.marun, 'Latihan'),
                                    _legenda(AppTheme.emas, 'Event'),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ).animate().fadeIn(duration: 280.ms),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  _hariTanggal(_dipilih),
                                  style: Theme.of(context).textTheme.titleMedium,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: totalAgenda > 0
                                      ? AppTheme.marun.withValues(alpha: 0.14)
                                      : AppTheme.softSurface(context),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Text(
                                  totalAgenda > 0
                                      ? '$totalAgenda Agenda'
                                      : 'Kosong',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: totalAgenda > 0
                                        ? headerColor
                                        : AppTheme.mutedText(context),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        AnimatedSwitcher(
                          duration: 220.ms,
                          child: Column(
                            key: ValueKey(_fmt(_dipilih)),
                            children: [
                              if (latihanHariIni)
                                _kartuAgenda(
                                  ikon: Icons.self_improvement,
                                  warna: AppTheme.marun,
                                  judul: 'Latihan Rutin',
                                  sub:
                                      '${_latihan['waktu']}\n${_latihan['tempat']}',
                                  onBroadcast: () => tampilBroadcast(
                                    context,
                                    'Broadcast latihan',
                                    _pesanLatihan(_dipilih),
                                  ),
                                ),
                              for (final e in events)
                                _kartuAgenda(
                                  ikon: LucideIcons.sparkles,
                                  warna: AppTheme.emas,
                                  judul:
                                      '${e['jenis_acara']} - ${e['client']?['nama'] ?? '-'}',
                                  sub: '${e['lokasi'] ?? '-'}',
                                  chip: StatusChip('${e['status']}'),
                                  onBroadcast: () => tampilBroadcast(
                                    context,
                                    'Broadcast event',
                                    _pesanEvent(e, _dipilih),
                                  ),
                                ),
                              if (!latihanHariIni && events.isEmpty)
                                Card(
                                  child: Padding(
                                    padding: const EdgeInsets.all(24),
                                    child: Row(
                                      children: [
                                        const IconBadge(
                                          LucideIcons.calendarOff,
                                          size: 46,
                                          color: AppTheme.tersier,
                                        ),
                                        const SizedBox(width: 14),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              const Text(
                                                'Belum ada jadwal',
                                                style: TextStyle(
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                'Tidak ada latihan rutin atau acara pada tanggal ini.',
                                                style: Theme.of(
                                                  context,
                                                ).textTheme.bodySmall,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
