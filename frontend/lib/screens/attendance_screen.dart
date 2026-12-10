import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/error_state.dart';
import '../widgets/icon_badge.dart';
import '../widgets/name_avatar.dart';
import '../widgets/salingka_loading.dart';

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  DateTime _tanggal = DateTime.now();
  List<Map<String, dynamic>> _rows = [];
  bool _loading = true;
  bool _saving = false;
  String? _error;

  String get _tglStr =>
      '${_tanggal.year}-${_tanggal.month.toString().padLeft(2, '0')}-${_tanggal.day.toString().padLeft(2, '0')}';

  int get _jumlahHadir => _rows.where((r) => r['status'] == 'hadir').length;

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
      final res = await ApiService.dio.get(
        '/attendances',
        queryParameters: {'tanggal': _tglStr},
      );
      _rows = (res.data as List)
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    } catch (e) {
      _error = 'Gagal memuat absensi. Pastikan server berjalan.';
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _pilihTanggal() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _tanggal,
      firstDate: DateTime(DateTime.now().year - 1),
      lastDate: DateTime(DateTime.now().year + 1),
    );
    if (d != null) {
      _tanggal = d;
      await _load();
    }
  }

  void _setSemua(bool hadir) {
    setState(() {
      for (final r in _rows) {
        r['status'] = hadir ? 'hadir' : 'tidak';
      }
    });
  }

  Future<void> _simpan() async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      await ApiService.dio.post(
        '/attendances',
        data: {
          'tanggal': _tglStr,
          'items': _rows
              .map(
                (r) => {
                  'member_id': r['member_id'],
                  'status': r['status'] == 'hadir' ? 'hadir' : 'tidak',
                },
              )
              .toList(),
        },
      );
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Absensi tersimpan')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Gagal menyimpan absensi')));
      }
    }
    if (mounted) setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    final tglIndo = DateFormat('EEEE, dd MMM yyyy', 'id_ID').format(_tanggal);
    final dark = AppTheme.isDark(context);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Absensi Latihan'),
            Text(
              '$_jumlahHadir dari ${_rows.length} anggota hadir',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(LucideIcons.barChart3),
            tooltip: 'Rekap kehadiran',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AttendanceRekapScreen()),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Card(
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: _pilihTanggal,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      const IconBadge(
                        LucideIcons.calendarDays,
                        color: AppTheme.marun,
                        size: 40,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Tanggal Latihan',
                              style: Theme.of(context).textTheme.labelSmall,
                            ),
                            Text(
                              tglIndo,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF2E7D32).withValues(
                            alpha: dark ? 0.25 : 0.12,
                          ),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(
                          '$_jumlahHadir/${_rows.length}',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: dark
                                ? const Color(0xFF81C784)
                                : const Color(0xFF2E7D32),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _loading ? null : () => _setSemua(true),
                    icon: const Icon(LucideIcons.checkCheck, size: 16),
                    label: const Text('Semua Hadir'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _loading ? null : () => _setSemua(false),
                    icon: const Icon(LucideIcons.rotateCcw, size: 16),
                    label: const Text('Kosongkan'),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _loading
                ? const SalingkaLoading(pesan: 'Memuat daftar absensi...')
                : _error != null
                ? ErrorState(pesan: _error!, onRetry: _load)
                : _rows.isEmpty
                ? const EmptyState(
                    icon: LucideIcons.users,
                    judul: 'Belum ada anggota aktif',
                    pesan: 'Tambahkan anggota aktif di menu Anggota.',
                  )
                : RefreshIndicator(
                    onRefresh: _load,
                    child: ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                      itemCount: _rows.length,
                      itemBuilder: (_, i) {
                        final r = _rows[i];
                        final hadir = r['status'] == 'hadir';
                        return Card(
                          clipBehavior: Clip.antiAlias,
                          child: CheckboxListTile(
                            secondary: NameAvatar('${r['nama']}', radius: 20),
                            title: Text(
                              '${r['nama']}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 14.5,
                              ),
                            ),
                            subtitle: Text(
                              hadir ? 'Hadir latihan' : 'Belum / tidak hadir',
                              style: TextStyle(
                                fontSize: 12,
                                color: hadir
                                    ? const Color(0xFF2E7D32)
                                    : AppTheme.mutedText(context),
                              ),
                            ),
                            value: hadir,
                            activeColor: const Color(0xFF2E7D32),
                            onChanged: (v) => setState(
                              () => r['status'] = v == true ? 'hadir' : 'tidak',
                            ),
                          ),
                        ).animate().fadeIn(delay: (i * 25).ms, duration: 220.ms);
                      },
                    ),
                  ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
          child: FilledButton.icon(
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            onPressed: (_loading || _saving) ? null : _simpan,
            icon: _saving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(LucideIcons.check, size: 18),
            label: Text(
              _saving ? 'Menyimpan...' : 'Simpan Absensi',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ),
    );
  }
}

class AttendanceRekapScreen extends StatefulWidget {
  const AttendanceRekapScreen({super.key});

  @override
  State<AttendanceRekapScreen> createState() => _AttendanceRekapScreenState();
}

class _AttendanceRekapScreenState extends State<AttendanceRekapScreen> {
  List<dynamic> _data = [];
  int _total = 0;
  bool _loading = true;
  String? _error;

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
      final res = await ApiService.dio.get('/attendances/rekap');
      _data = res.data['data'];
      _total = res.data['total_sesi'];
    } catch (e) {
      _error = 'Gagal memuat rekap.';
    }
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Rekap Kehadiran')),
      body: _loading
          ? const SalingkaLoading(pesan: 'Memuat rekap kehadiran...')
          : _error != null
          ? ErrorState(pesan: _error!, onRetry: _load)
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          const IconBadge(
                            LucideIcons.calendarCheck2,
                            color: AppTheme.emas,
                            size: 38,
                          ),
                          const SizedBox(width: 12),
                          Text(
                            'Total sesi latihan tercatat: $_total sesi',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    itemCount: _data.length,
                    itemBuilder: (_, i) {
                      final d = _data[i];
                      final pct = ((d['persen'] as num?) ?? 0).toDouble();
                      return Card(
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            children: [
                              NameAvatar('${d['nama']}', radius: 20),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            '${d['nama']}',
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                        Text(
                                          '${d['hadir']}/${d['total_sesi']} (${d['persen']}%)',
                                          style: Theme.of(
                                            context,
                                          ).textTheme.bodySmall,
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(6),
                                      child: LinearProgressIndicator(
                                        value: (pct / 100).clamp(0.0, 1.0),
                                        minHeight: 7,
                                        color: const Color(0xFF2E7D32),
                                        backgroundColor: const Color(
                                          0xFF2E7D32,
                                        ).withValues(alpha: 0.15),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ).animate().fadeIn(delay: (i * 25).ms, duration: 220.ms);
                    },
                  ),
                ),
              ],
            ),
    );
  }
}
