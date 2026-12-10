import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../providers/theme_provider.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/broadcast_sheet.dart';
import '../widgets/empty_state.dart';
import '../widgets/error_state.dart';
import '../widgets/icon_badge.dart';
import '../widgets/minang_pattern.dart';
import '../widgets/shimmer_loading.dart';
import '../widgets/status_chip.dart';
import 'attendance_screen.dart';
import 'booking_form_screen.dart';
import 'finance_screen.dart';
import 'lock_screen.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback onLihatSemua;
  final ValueChanged<int>? onNavigateTab;
  const HomeScreen({
    super.key,
    required this.onLihatSemua,
    this.onNavigateTab,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _rupiah = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  Map<String, dynamic> _d = {};
  String _tplLatihan = '';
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
      final r = await ApiService.dio.get('/beranda');
      final t = await ApiService.dio.get('/templates');
      _d = Map<String, dynamic>.from(r.data);
      _tplLatihan = '${t.data['latihan']}';
    } catch (e) {
      _error = 'Gagal memuat beranda. Pastikan server berjalan.';
    }
    if (mounted) setState(() => _loading = false);
  }

  String _sapaan() {
    final jam = DateTime.now().hour;
    if (jam < 11) return 'Selamat Pagi, Uda & Uni!';
    if (jam < 15) return 'Selamat Siang, Uda & Uni!';
    if (jam < 18) return 'Selamat Sore, Uda & Uni!';
    return 'Selamat Malam, Uda & Uni!';
  }

  String _hariTanggal(String iso) =>
      DateFormat('EEEE, dd MMMM yyyy', 'id_ID').format(DateTime.parse(iso));

  String _pesanLatihan() {
    final l = Map<String, dynamic>.from(_d['latihan'] ?? {});
    if (l.isEmpty) return _tplLatihan;
    return _tplLatihan
        .replaceAll('{hari_tanggal}', _hariTanggal(l['tanggal']))
        .replaceAll('{waktu}', '${l['waktu']}')
        .replaceAll('{tempat}', '${l['tempat']}')
        .replaceAll('{maps}', '${l['maps'] ?? ''}');
  }

  void _broadcast() {
    if (_d['latihan'] == null) return;
    tampilBroadcast(context, 'Broadcast Latihan Rutin', _pesanLatihan());
  }

  Future<void> _bukaMaps(String url) async {
    final ok = await launchUrl(
      Uri.parse(url),
      mode: LaunchMode.externalApplication,
    );
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tidak bisa membuka tautan peta')),
      );
    }
  }

  Widget _logo(double size) => Container(
    width: size + 8,
    height: size + 8,
    padding: const EdgeInsets.all(4),
    decoration: BoxDecoration(
      color: Colors.white,
      shape: BoxShape.circle,
      border: Border.all(
        color: AppTheme.emas.withValues(alpha: 0.7),
        width: 1.5,
      ),
      boxShadow: [
        BoxShadow(
          color: AppTheme.marun.withValues(alpha: 0.14),
          blurRadius: 8,
          offset: const Offset(0, 2),
        ),
      ],
    ),
    child: ClipOval(
      child: Image.asset(
        'assets/logo1.png',
        height: size,
        width: size,
        fit: BoxFit.contain,
        errorBuilder: (_, _, _) =>
            Icon(Icons.theater_comedy, color: AppTheme.marun, size: size * 0.75),
      ),
    ),
  );

  Widget _quickAction({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    final dark = AppTheme.isDark(context);
    return Expanded(
      child: Material(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.cardBorder(context)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: dark ? 0.22 : 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    icon,
                    color: dark ? Color.lerp(color, Colors.white, 0.25) : color,
                    size: 20,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _kartuLatihan() {
    final l = Map<String, dynamic>.from(_d['latihan']);
    final mapsUrl = '${l['maps'] ?? ''}'.trim();
    const putih = Colors.white;

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: AppTheme.headerGradient,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: AppTheme.emas.withValues(alpha: 0.45),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: AppTheme.marun.withValues(alpha: 0.28),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: SongketPatternPainter(
                color: AppTheme.emasTerang,
                spacing: 32,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.22),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: AppTheme.emas.withValues(alpha: 0.55),
                        ),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            LucideIcons.sparkles,
                            size: 12,
                            color: AppTheme.emasTerang,
                          ),
                          SizedBox(width: 5),
                          Text(
                            'JADWAL WAJIB MINGGUAN',
                            style: TextStyle(
                              color: AppTheme.emasTerang,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    if (mapsUrl.isNotEmpty)
                      InkWell(
                        onTap: () => _bukaMaps(mapsUrl),
                        borderRadius: BorderRadius.circular(20),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                LucideIcons.mapPin,
                                size: 12,
                                color: putih,
                              ),
                              SizedBox(width: 4),
                              Text(
                                'Peta',
                                style: TextStyle(
                                  color: putih,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  'Latihan Rutin Sanggar',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: putih,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.12),
                    ),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          const Icon(
                            LucideIcons.calendarDays,
                            color: AppTheme.emasTerang,
                            size: 16,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              '${_hariTanggal(l['tanggal'])} • ${l['waktu']}',
                              style: const TextStyle(
                                color: putih,
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(
                            LucideIcons.mapPin,
                            color: AppTheme.emasTerang,
                            size: 16,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              '${l['tempat']}',
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: AppTheme.emas,
                          foregroundColor: AppTheme.netral,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        onPressed: _broadcast,
                        icon: const Icon(LucideIcons.megaphone, size: 17),
                        label: const Text(
                          'Broadcast WA',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 2,
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: putih,
                          side: BorderSide(
                            color: Colors.white.withValues(alpha: 0.5),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const AttendanceScreen(),
                          ),
                        ),
                        icon: const Icon(LucideIcons.userCheck, size: 17),
                        label: const Text('Absensi'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _kartuAngka(
    IconData ikon,
    Color warna,
    String label,
    String nilai, {
    String? bawah,
    Color? bawahWarna,
    VoidCallback? onTap,
  }) {
    return Expanded(
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    IconBadge(ikon, color: warna, size: 38),
                    const Spacer(),
                    if (onTap != null)
                      Icon(
                        LucideIcons.chevronRight,
                        size: 16,
                        color: AppTheme.mutedText(context),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  label,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 2),
                Text(
                  nilai,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                if (bawah != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    bawah,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      color: bawahWarna ?? AppTheme.emas,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _kartuRingkasanKeuangan(
    double pemasukan,
    double kas,
    double saldoKasSekarang,
    String? tanggalPosisi,
  ) {
    final rasioKas = pemasukan > 0
        ? (kas / pemasukan).clamp(0.0, 1.0).toDouble()
        : 0.0;
    final persenKas = (rasioKas * 100).round();
    final tglLabel = tanggalPosisi != null
        ? DateFormat('dd MMM yyyy', 'id_ID').format(DateTime.parse(tanggalPosisi))
        : 'hari ini';

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const FinanceScreen()),
        ).then((_) => _load()),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    LucideIcons.piggyBank,
                    size: 16,
                    color: AppTheme.emas,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Total Kas Sanggar Tersedia',
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.emas.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'per $tglLabel',
                      style: const TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.emas,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                _rupiah.format(saldoKasSekarang),
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.isDark(context)
                      ? AppTheme.emasTerang
                      : AppTheme.marun,
                ),
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: rasioKas,
                  minHeight: 7,
                  color: AppTheme.emas,
                  backgroundColor: AppTheme.emas.withValues(alpha: 0.16),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Kas bulan ini: ${_rupiah.format(kas)} ($persenKas%)',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  Text(
                    'Lihat Pembukuan ›',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.isDark(context)
                          ? AppTheme.emasTerang
                          : AppTheme.marun,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _kartuEvent(Map e) {
    final hariLagi = (e['hari_lagi'] as num).toInt();
    final label = hariLagi == 0
        ? 'Hari ini'
        : hariLagi == 1
        ? 'Besok'
        : 'H-$hariLagi';
    final mendesak = hariLagi <= 3;
    final tari = (e['tari'] as List?)?.map((x) => '$x').toList() ?? [];
    final sisa = (e['sisa_tagihan'] as num).toDouble();
    final dark = AppTheme.isDark(context);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: widget.onLihatSemua,
        child: Container(
          decoration: BoxDecoration(
            border: Border(
              left: BorderSide(
                color: StatusChip.warna('${e['status']}'),
                width: 5,
              ),
            ),
          ),
          padding: const EdgeInsets.all(15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  StatusChip('${e['status']}'),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: mendesak
                          ? AppTheme.marun.withValues(alpha: dark ? 0.35 : 0.12)
                          : AppTheme.emas.withValues(alpha: dark ? 0.25 : 0.15),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      label,
                      style: TextStyle(
                        color: mendesak
                            ? (dark ? const Color(0xFFFF8A8A) : AppTheme.marun)
                            : (dark ? AppTheme.emasTerang : const Color(0xFF8C6D10)),
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    DateFormat(
                      'dd MMM yyyy',
                      'id_ID',
                    ).format(DateTime.parse(e['tanggal'])),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                '${e['jenis_acara']} - ${e['klien']}',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (tari.isNotEmpty) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final t in tari)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.marun.withValues(
                            alpha: dark ? 0.25 : 0.08,
                          ),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          t,
                          style: TextStyle(
                            color: dark
                                ? const Color(0xFFFFB4B4)
                                : AppTheme.marun,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(
                    LucideIcons.mapPin,
                    size: 14,
                    color: AppTheme.mutedText(context),
                  ),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      '${e['lokasi'] ?? '-'}',
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
              if (sisa > 0) ...[
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.softSurface(context),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        LucideIcons.wallet,
                        size: 14,
                        color: AppTheme.emas,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Sisa pelunasan: ${_rupiah.format(sisa)}',
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProv = context.watch<ThemeProvider>();
    final bulan = _d['bulan'] != null
        ? DateFormat(
            'MMMM yyyy',
            'id_ID',
          ).format(DateTime.parse('${_d['bulan']}-01'))
        : '';
    final pemasukan = ((_d['pemasukan'] ?? 0) as num).toDouble();
    final kas = ((_d['kas'] ?? 0) as num).toDouble();
    final saldoKasSekarang = ((_d['saldo_kas_sekarang'] ?? kas) as num)
        .toDouble();
    final tanggalPosisi = _d['tanggal_posisi_kas'] as String?;
    final events = (_d['events'] as List?) ?? [];

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: Row(
          children: [
            _logo(32),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Salingka Art & Culture',
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    'Sanggar Tari & Adat Minang',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(LucideIcons.lock, size: 20),
            tooltip: 'Kunci Aplikasi',
            onPressed: () => Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (_) => const LockScreen()),
            ),
          ),
          IconButton(
            icon: Icon(
              themeProv.isDark ? LucideIcons.sun : LucideIcons.moon,
              size: 20,
            ),
            tooltip: themeProv.isDark ? 'Mode Terang' : 'Mode Gelap',
            onPressed: themeProv.toggle,
          ),
          IconButton(
            icon: const Icon(LucideIcons.circlePlus, size: 22),
            tooltip: 'Booking baru',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const BookingFormScreen()),
            ).then((_) => _load()),
          ),
        ],
      ),
      body: _loading
          ? const HomeShimmer()
          : _error != null
          ? ErrorState(pesan: _error!, onRetry: _load)
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _sapaan(),
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Semangat menjaga adat & budaya Minang di bawah naungan IMAMI Surabaya!',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ).animate().fadeIn(duration: 300.ms).slideY(begin: 0.04),
                  const SizedBox(height: 16),
                  _kartuLatihan()
                      .animate()
                      .fadeIn(delay: 60.ms, duration: 340.ms)
                      .slideY(begin: 0.04),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      _quickAction(
                        icon: LucideIcons.calendarPlus,
                        label: 'Booking',
                        color: AppTheme.marun,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const BookingFormScreen(),
                          ),
                        ).then((_) => _load()),
                      ),
                      const SizedBox(width: 8),
                      _quickAction(
                        icon: LucideIcons.userCheck,
                        label: 'Absensi',
                        color: const Color(0xFF2E7D32),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const AttendanceScreen(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      _quickAction(
                        icon: LucideIcons.megaphone,
                        label: 'Broadcast',
                        color: AppTheme.emas,
                        onTap: _broadcast,
                      ),
                      const SizedBox(width: 8),
                      _quickAction(
                        icon: LucideIcons.wallet,
                        label: 'Pembukuan',
                        color: AppTheme.tersier,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const FinanceScreen(),
                          ),
                        ).then((_) => _load()),
                      ),
                    ],
                  ).animate().fadeIn(delay: 120.ms, duration: 320.ms),
                  const SizedBox(height: 22),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Ringkasan Bulan Ini',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.marun.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(
                          bulan,
                          style: TextStyle(
                            color: AppTheme.isDark(context)
                                ? AppTheme.emasTerang
                                : AppTheme.marun,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _kartuAngka(
                          LucideIcons.calendarCheck,
                          AppTheme.marun,
                          'Total Booking',
                          '${_d['total_booking']} Acara',
                          bawah: '${events.length} mendatang',
                          bawahWarna: AppTheme.isDark(context)
                              ? const Color(0xFFFFB4B4)
                              : AppTheme.marun,
                          onTap: widget.onLihatSemua,
                        ),
                        const SizedBox(width: 10),
                        _kartuAngka(
                          LucideIcons.wallet,
                          const Color(0xFF2E7D32),
                          'Pemasukan',
                          _rupiah.format(pemasukan),
                          bawah: 'Kas ${_rupiah.format(kas)}',
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const FinanceScreen(),
                            ),
                          ).then((_) => _load()),
                        ),
                      ],
                    ),
                  ).animate().fadeIn(delay: 160.ms, duration: 360.ms),
                  const SizedBox(height: 8),
                  _kartuRingkasanKeuangan(
                        pemasukan,
                        kas,
                        saldoKasSekarang,
                        tanggalPosisi,
                      )
                      .animate()
                      .fadeIn(delay: 200.ms, duration: 360.ms),
                  const SizedBox(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Event & Job Terdekat',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      TextButton.icon(
                        onPressed: widget.onLihatSemua,
                        icon: const Text('Lihat Semua'),
                        label: const Icon(LucideIcons.arrowRight, size: 15),
                      ),
                    ],
                  ),
                  if (events.isEmpty)
                    EmptyState(
                      icon: LucideIcons.calendarX,
                      judul: 'Belum ada event mendatang',
                      pesan: 'Jadwal acara terbaru akan tampil di sini.',
                      aksiLabel: 'Buat Booking',
                      onAksi: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const BookingFormScreen(),
                        ),
                      ).then((_) => _load()),
                    ),
                  for (var idx = 0; idx < events.length; idx++)
                    _kartuEvent(events[idx])
                        .animate()
                        .fadeIn(delay: (220 + idx * 50).ms, duration: 320.ms)
                        .slideY(begin: 0.04),
                ],
              ),
            ),
    );
  }
}
