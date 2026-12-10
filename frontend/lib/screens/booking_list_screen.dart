import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/booking.dart';
import '../providers/booking_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/curved_header.dart';
import '../widgets/empty_state.dart';
import '../widgets/error_state.dart';
import '../widgets/shimmer_loading.dart';
import '../widgets/status_chip.dart';
import 'assignment_screen.dart';
import 'booking_form_screen.dart';
import 'honor_screen.dart';

class BookingListScreen extends StatefulWidget {
  const BookingListScreen({super.key});

  @override
  State<BookingListScreen> createState() => _BookingListScreenState();
}

class _BookingListScreenState extends State<BookingListScreen> {
  final _rupiah = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );
  final _searchCtrl = TextEditingController();
  String _cari = '';
  String _statusFilter = 'semua';

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) context.read<BookingProvider>().fetchBookings();
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _pesan(String s) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s)));
  }

  bool _lewat(Booking b) {
    final t = DateTime.parse(b.tanggal);
    final now = DateTime.now();
    return t.isBefore(DateTime(now.year, now.month, now.day));
  }

  bool _riwayat(Booking b) =>
      _lewat(b) || b.status == 'selesai' || b.status == 'batal';

  int _selisihHari(Booking b) {
    final t = DateTime.parse(b.tanggal);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return DateTime(t.year, t.month, t.day).difference(today).inDays;
  }

  Future<void> _bukaPeta(String url) async {
    final ok = await launchUrl(
      Uri.parse(url),
      mode: LaunchMode.externalApplication,
    );
    if (!ok) _pesan('Tidak bisa membuka peta');
  }

  Future<void> _kirimWa(Booking b) async {
    var no = (b.client?.noWa ?? '').replaceAll(RegExp(r'[^0-9]'), '');
    if (no.startsWith('0')) no = '62${no.substring(1)}';
    if (no.isEmpty) {
      _pesan('Klien belum punya nomor WhatsApp');
      return;
    }
    final tari = b.dances.isEmpty
        ? '-'
        : b.dances.map((d) => d.namaTari).join(', ');
    final tgl = DateFormat(
      'd MMMM yyyy',
      'id_ID',
    ).format(DateTime.parse(b.tanggal));
    final jam = b.jamMulai != null ? ' pukul ${b.jamMulai}' : '';
    final peta = b.linkMaps != null ? 'Peta: ${b.linkMaps}\n' : '';
    final pesan =
        'Halo ${b.client?.nama ?? ''}, konfirmasi pesanan '
        'Salingka Art & Culture:\n'
        'Acara: ${b.jenisAcara}\n'
        'Tanggal: $tgl$jam\n'
        'Lokasi: ${b.lokasi ?? '-'}\n'
        '$peta'
        'Tari: $tari\n'
        'Total biaya: ${_rupiah.format(b.totalBiaya)}\n'
        'Status: ${b.status.toUpperCase()}\n'
        'Terima kasih.';
    final ok = await launchUrl(
      Uri.parse('https://wa.me/$no?text=${Uri.encodeComponent(pesan)}'),
      mode: LaunchMode.externalApplication,
    );
    if (!ok) _pesan('Tidak bisa membuka WhatsApp');
  }

  Future<void> _konfirmasiHapus(Booking b, BookingProvider p) async {
    if (b.id == null) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Booking?'),
        content: Text(
          'Pesanan "${b.jenisAcara}" (${b.client?.nama ?? '-'}) akan dihapus permanen.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red.shade700),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (ok == true) {
      final msg = await p.deleteBooking(b.id!);
      if (msg != null) _pesan(msg);
    }
  }

  Widget _aksiChip(
    IconData icon,
    String label,
    VoidCallback onTap, {
    Color? color,
  }) {
    final dark = AppTheme.isDark(context);
    final fg = color ?? (dark ? AppTheme.teksGelap : AppTheme.netral);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: (color ?? AppTheme.tersier).withValues(alpha: dark ? 0.16 : 0.08),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15, color: fg),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: fg,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _kartu(Booking b, BookingProvider p, int index) {
    final warna = StatusChip.warna(b.status);
    final dark = AppTheme.isDark(context);
    final persen = b.totalBiaya > 0
        ? (b.dibayar / b.totalBiaya).clamp(0.0, 1.0).toDouble()
        : 0.0;
    final persenAngka = (persen * 100).round();
    final perluSelesai =
        _lewat(b) && b.status != 'selesai' && b.status != 'batal';
    final selisih = _selisihHari(b);
    final countdown = selisih == 0
        ? 'Hari ini'
        : selisih == 1
        ? 'Besok'
        : selisih > 1
        ? 'H-$selisih'
        : null;
    final tglIndo = DateFormat(
      'd MMM yyyy',
      'id_ID',
    ).format(DateTime.parse(b.tanggal));

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => BookingFormScreen(booking: b)),
        ),
        child: Container(
          decoration: BoxDecoration(
            border: Border(left: BorderSide(color: warna, width: 5)),
          ),
          padding: const EdgeInsets.all(15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  StatusChip(b.status),
                  if (countdown != null && !_riwayat(b)) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.marun.withValues(
                          alpha: dark ? 0.3 : 0.1,
                        ),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        countdown,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: dark ? AppTheme.emasTerang : AppTheme.marun,
                        ),
                      ),
                    ),
                  ],
                  const Spacer(),
                  Icon(
                    LucideIcons.calendar,
                    size: 13,
                    color: AppTheme.mutedText(context),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    tglIndo,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
              if (perluSelesai) ...[
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.red.withValues(alpha: dark ? 0.22 : 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        LucideIcons.triangleAlert,
                        size: 14,
                        color: dark ? Colors.red.shade300 : Colors.red.shade700,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Perlu diselesaikan: acara sudah lewat',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: dark
                              ? Colors.red.shade300
                              : Colors.red.shade700,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 10),
              Text(
                b.jenisAcara,
                style: const TextStyle(
                  fontSize: 16.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Row(
                children: [
                  Icon(
                    LucideIcons.user,
                    size: 13,
                    color: AppTheme.mutedText(context),
                  ),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      '${b.client?.nama ?? '-'}'
                      '${b.jamMulai != null ? ' • ${b.jamMulai}' : ''}',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
              if (b.lokasi != null && b.lokasi!.trim().isNotEmpty) ...[
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(
                      LucideIcons.mapPin,
                      size: 13,
                      color: AppTheme.mutedText(context),
                    ),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        b.lokasi!,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 10),
              if (b.dances.isEmpty)
                Text(
                  'Belum ada tari dipilih',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontStyle: FontStyle.italic,
                  ),
                )
              else
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final d in b.dances)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.marun.withValues(
                            alpha: dark ? 0.24 : 0.08,
                          ),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          d.namaTari,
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
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${_rupiah.format(b.dibayar)} / ${_rupiah.format(b.totalBiaya)}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    '$persenAngka%',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: dark ? Color.lerp(warna, Colors.white, 0.3) : warna,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 5),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: persen,
                  minHeight: 7,
                  color: warna,
                  backgroundColor: warna.withValues(alpha: 0.16),
                ),
              ),
              const Divider(height: 20),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  _aksiChip(LucideIcons.users, 'Pemain', () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => AssignmentScreen(booking: b),
                      ),
                    );
                  }),
                  _aksiChip(LucideIcons.banknote, 'Honor', () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => HonorScreen(booking: b),
                      ),
                    );
                  }),
                  if (b.linkMaps != null)
                    _aksiChip(
                      LucideIcons.mapPin,
                      'Peta',
                      () => _bukaPeta(b.linkMaps!),
                      color: AppTheme.tersier,
                    ),
                  _aksiChip(
                    LucideIcons.messageCircle,
                    'WA',
                    () => _kirimWa(b),
                    color: const Color(0xFF2E7D32),
                  ),
                  _aksiChip(
                    LucideIcons.trash2,
                    'Hapus',
                    () => _konfirmasiHapus(b, p),
                    color: Colors.red.shade600,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ).animate().fadeIn(delay: (index * 35).ms, duration: 260.ms);
  }

  List<Booking> _saring(List<Booking> sumber) {
    final q = _cari.trim().toLowerCase();
    return sumber.where((b) {
      final cocokStatus =
          _statusFilter == 'semua' || b.status == _statusFilter;
      final cocokCari =
          q.isEmpty ||
          b.jenisAcara.toLowerCase().contains(q) ||
          (b.client?.nama.toLowerCase().contains(q) ?? false) ||
          (b.lokasi?.toLowerCase().contains(q) ?? false) ||
          b.dances.any((d) => d.namaTari.toLowerCase().contains(q));
      return cocokStatus && cocokCari;
    }).toList();
  }

  Widget _ringkasanAktif(List<Booking> aktif) {
    final totalTagihan = aktif.fold<double>(0, (s, b) => s + b.totalBiaya);
    final totalMasuk = aktif.fold<double>(0, (s, b) => s + b.dibayar);
    final sisa = (totalTagihan - totalMasuk).clamp(0.0, double.infinity);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppTheme.softSurface(context),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.cardBorder(context)),
      ),
      child: Row(
        children: [
          const Icon(LucideIcons.receipt, size: 18, color: AppTheme.marun),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${aktif.length} Acara Aktif',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
                Text(
                  'Terbayar ${_rupiah.format(totalMasuk)} • Sisa ${_rupiah.format(sisa)}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _daftar(
    List<Booking> data,
    BookingProvider p,
    String kosong, {
    bool tampilRingkasan = false,
  }) {
    final hasil = _saring(data);
    if (hasil.isEmpty) {
      return EmptyState(
        icon: LucideIcons.calendarX,
        judul: _cari.isNotEmpty || _statusFilter != 'semua'
            ? 'Tidak ada hasil yang cocok'
            : kosong,
        pesan: _cari.isNotEmpty || _statusFilter != 'semua'
            ? 'Coba ubah kata kunci pencarian atau filter status.'
            : 'Ketuk tombol + untuk menambah pesanan acara.',
        aksiLabel: _cari.isEmpty && _statusFilter == 'semua'
            ? 'Tambah Booking'
            : null,
        onAksi: _cari.isEmpty && _statusFilter == 'semua'
            ? () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const BookingFormScreen()),
              )
            : null,
      );
    }
    return RefreshIndicator(
      onRefresh: p.fetchBookings,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 96),
        itemCount: hasil.length + (tampilRingkasan ? 1 : 0),
        itemBuilder: (_, i) {
          if (tampilRingkasan && i == 0) {
            return _ringkasanAktif(hasil);
          }
          final idx = tampilRingkasan ? i - 1 : i;
          return _kartu(hasil[idx], p, idx);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<BookingProvider>();

    final aktif = p.bookings.where((b) => !_riwayat(b)).toList()
      ..sort((a, b) => a.tanggal.compareTo(b.tanggal));
    final riwayat = p.bookings.where(_riwayat).toList()
      ..sort((a, b) => b.tanggal.compareTo(a.tanggal));

    const filterItems = [
      ('semua', 'Semua'),
      ('dp', 'DP'),
      ('lunas', 'Lunas'),
      ('selesai', 'Selesai'),
      ('batal', 'Batal'),
    ];

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        floatingActionButton: FloatingActionButton.extended(
          heroTag: 'fab_booking',
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const BookingFormScreen()),
          ),
          icon: const Icon(LucideIcons.plus),
          label: const Text('Booking Baru'),
        ),
        body: Column(
          children: [
            CurvedHeader(
              judul: 'Booking Acara',
              subjudul: '${aktif.length} aktif • ${riwayat.length} riwayat',
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
              child: TextField(
                controller: _searchCtrl,
                decoration: InputDecoration(
                  prefixIcon: const Icon(LucideIcons.search, size: 18),
                  hintText: 'Cari acara, klien, lokasi, atau tari...',
                  suffixIcon: _cari.isNotEmpty
                      ? IconButton(
                          icon: const Icon(LucideIcons.x, size: 18),
                          onPressed: () {
                            _searchCtrl.clear();
                            setState(() => _cari = '');
                          },
                        )
                      : null,
                ),
                onChanged: (v) => setState(() => _cari = v),
              ),
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
              child: Row(
                children: [
                  for (final item in filterItems)
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: ChoiceChip(
                        label: Text(item.$2),
                        selected: _statusFilter == item.$1,
                        onSelected: (_) =>
                            setState(() => _statusFilter = item.$1),
                      ),
                    ),
                ],
              ),
            ),
            const TabBar(
              tabs: [
                Tab(text: 'Aktif'),
                Tab(text: 'Riwayat'),
              ],
            ),
            Expanded(
              child: p.loading
                  ? const ListShimmer()
                  : p.error != null
                  ? ErrorState(pesan: p.error!, onRetry: p.fetchBookings)
                  : TabBarView(
                      children: [
                        _daftar(
                          aktif,
                          p,
                          'Tidak ada booking aktif',
                          tampilRingkasan: true,
                        ),
                        _daftar(riwayat, p, 'Belum ada riwayat'),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
