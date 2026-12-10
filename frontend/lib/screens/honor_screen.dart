import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../models/booking.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/error_state.dart';
import '../widgets/icon_badge.dart';
import '../widgets/name_avatar.dart';
import '../widgets/salingka_loading.dart';

class HonorScreen extends StatefulWidget {
  final Booking booking;
  const HonorScreen({super.key, required this.booking});

  @override
  State<HonorScreen> createState() => _HonorScreenState();
}

class _HonorScreenState extends State<HonorScreen> {
  final _rupiah = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  Map<String, dynamic> _d = {};
  bool _loading = true;
  String? _error;

  String get _base => '/bookings/${widget.booking.id}/honor';

  List get _rows => (_d['data'] as List?) ?? [];
  double _n(String k) => double.tryParse('${_d[k] ?? 0}') ?? 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _pesan(String s) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s)));
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final res = await ApiService.dio.get(_base);
      _d = Map<String, dynamic>.from(res.data);
    } catch (e) {
      _error = 'Gagal memuat honor. Pastikan server berjalan.';
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _aturPembagianKas() async {
    String tipe = '${_d['kas_tipe'] ?? 'nominal'}';
    final nilaiAwal = _n('kas_nilai');
    final labaEvent = _n('laba_event').clamp(0.0, double.infinity);

    final c = TextEditingController(
      text: nilaiAwal > 0 ? nilaiAwal.toStringAsFixed(0) : '',
    );

    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) {
          final inputVal = double.tryParse(c.text.trim()) ?? 0;
          final previewKas = tipe == 'nominal'
              ? inputVal
              : labaEvent * (inputVal.clamp(0, 100) / 100);
          final previewHonor = (labaEvent - previewKas).clamp(
            0.0,
            double.infinity,
          );

          return Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
              left: 16,
              right: 16,
              top: 4,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Pembagian Kas & Dana Honor',
                    style: Theme.of(ctx).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Tentukan berapa bagian untuk Kas Sanggar pada acara ini; sisanya menjadi Dana Honor pemain.',
                    style: Theme.of(ctx).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: SegmentedButton<String>(
                      segments: const [
                        ButtonSegment(
                          value: 'nominal',
                          icon: Icon(LucideIcons.banknote, size: 16),
                          label: Text('Nominal Tetap (Rp)'),
                        ),
                        ButtonSegment(
                          value: 'persen',
                          icon: Icon(LucideIcons.percent, size: 16),
                          label: Text('Persentase (%)'),
                        ),
                      ],
                      selected: {tipe},
                      onSelectionChanged: (s) => setS(() {
                        tipe = s.first;
                        if (tipe == 'persen' &&
                            (double.tryParse(c.text) ?? 0) > 100) {
                          c.text = '20';
                        } else if (tipe == 'nominal' &&
                            (double.tryParse(c.text) ?? 0) <= 100) {
                          c.text = '';
                        }
                      }),
                    ),
                  ),
                  if (tipe == 'persen') ...[
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 6,
                      children: [
                        for (final p in [10, 15, 20, 25, 30])
                          ChoiceChip(
                            label: Text('$p%'),
                            selected: c.text.trim() == '$p',
                            onSelected: (_) => setS(() => c.text = '$p'),
                          ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 12),
                  TextField(
                    controller: c,
                    keyboardType: TextInputType.number,
                    onChanged: (_) => setS(() {}),
                    decoration: InputDecoration(
                      labelText: tipe == 'persen'
                          ? 'Persentase Kas Sanggar (%)'
                          : 'Nominal Kas Sanggar (Rp)',
                      hintText: tipe == 'persen'
                          ? 'Contoh: 20'
                          : 'Contoh: 500000',
                      prefixIcon: Icon(
                        tipe == 'persen'
                            ? LucideIcons.percent
                            : LucideIcons.wallet,
                        size: 18,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.softSurface(ctx),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppTheme.cardBorder(ctx)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Simulasi Pembagian',
                          style: Theme.of(ctx).textTheme.labelLarge,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Laba Event (Masuk - Biaya): ${_rupiah.format(labaEvent)}',
                          style: Theme.of(ctx).textTheme.bodySmall,
                        ),
                        Text(
                          'Kas Sanggar: ${_rupiah.format(previewKas)}',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.emas,
                          ),
                        ),
                        Text(
                          'Dana Honor Pemain: ${_rupiah.format(previewHonor)}',
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      onPressed: () => Navigator.pop(ctx, true),
                      icon: const Icon(LucideIcons.check, size: 18),
                      label: const Text('Simpan Pembagian'),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );

    if (ok != true) return;
    final val = double.tryParse(c.text.trim()) ?? 0;
    if (val < 0) {
      _pesan('Masukkan angka yang valid');
      return;
    }
    if (tipe == 'persen' && val > 100) {
      _pesan('Persentase maksimal 100%');
      return;
    }

    try {
      final res = await ApiService.dio.put(
        '$_base/kas',
        data: {'kas_tipe': tipe, 'kas_nilai': val},
      );
      setState(() => _d = Map<String, dynamic>.from(res.data));
      _pesan('Pembagian kas & dana honor diperbarui');
    } catch (e) {
      _pesan('Gagal menyimpan pembagian');
    }
  }

  Future<void> _ubah(int id, Map<String, dynamic> data) async {
    try {
      final res = await ApiService.dio.put('$_base/$id', data: data);
      setState(() => _d = Map<String, dynamic>.from(res.data));
    } catch (e) {
      _pesan('Gagal menyimpan perubahan');
    }
  }

  Future<void> _editNominal(Map h) async {
    final current = double.tryParse('${h['jumlah_honor']}') ?? 0;
    final c = TextEditingController(
      text: current > 0 ? current.toStringAsFixed(0) : '',
    );
    final sisaLain = _n('selisih') + current;

    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
            left: 16,
            right: 16,
            top: 4,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Atur Honor • ${h['nama']}',
                  style: Theme.of(ctx).textTheme.titleLarge,
                ),
                const SizedBox(height: 2),
                Text(
                  '${h['peran']} • ${h['jumlah_penampilan']}x tampil • Sisa dana tersedia: ${_rupiah.format(sisaLain)}',
                  style: Theme.of(ctx).textTheme.bodySmall,
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: c,
                  autofocus: true,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Nominal Honor (Rp)',
                    hintText: 'Masukkan nominal sesuai kebijakan manajer',
                    prefixIcon: Icon(LucideIcons.banknote, size: 18),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    onPressed: () => Navigator.pop(ctx, true),
                    icon: const Icon(LucideIcons.check, size: 18),
                    label: const Text('Simpan Nominal'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (ok != true) return;
    final v = double.tryParse(c.text.trim()) ?? 0;
    if (v < 0) {
      _pesan('Nominal harus berupa angka positif');
      return;
    }
    await _ubah(h['id'], {'jumlah_honor': v});
  }

  Widget _baris(
    String label,
    String nilai, {
    bool tebal = false,
    Color? warna,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: tebal ? FontWeight.w700 : FontWeight.w400,
              ),
            ),
          ),
          Text(
            nilai,
            style: TextStyle(
              fontSize: tebal ? 14 : 13,
              fontWeight: tebal ? FontWeight.w700 : FontWeight.w600,
              color: warna,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final selisih = _n('selisih');
    final jmlPemain = (_d['jumlah_pemain'] as num?)?.toInt() ?? _rows.length;
    final jmlDibayar = (_d['sudah_dibayar_count'] as num?)?.toInt() ?? 0;
    final kasTipe = '${_d['kas_tipe'] ?? 'nominal'}';
    final kasNilai = _n('kas_nilai');
    final dark = AppTheme.isDark(context);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Honor - ${widget.booking.jenisAcara}'),
            Text(
              widget.booking.client?.nama ?? widget.booking.tanggal,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
      body: _loading
          ? const SalingkaLoading(pesan: 'Memuat rincian honor...')
          : _error != null
          ? ErrorState(pesan: _error!, onRetry: _load)
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(15),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const IconBadge(
                                LucideIcons.wallet,
                                color: AppTheme.marun,
                                size: 36,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Pembagian Kas & Dana Honor',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 15,
                                      ),
                                    ),
                                    Text(
                                      kasTipe == 'persen'
                                          ? 'Mode: Persentase (${kasNilai.toStringAsFixed(0)}% Kas)'
                                          : 'Mode: Nominal Tetap (${_rupiah.format(kasNilai)})',
                                      style: Theme.of(
                                        context,
                                      ).textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                              FilledButton.tonalIcon(
                                style: FilledButton.styleFrom(
                                  visualDensity: VisualDensity.compact,
                                ),
                                onPressed: _aturPembagianKas,
                                icon: const Icon(LucideIcons.sliders, size: 15),
                                label: const Text('Atur'),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          _baris(
                            'Uang Masuk Event',
                            _rupiah.format(_n('pemasukan')),
                            warna: const Color(0xFF2E7D32),
                          ),
                          if (_n('biaya_event') > 0)
                            _baris(
                              'Biaya Event (Non-Honor)',
                              '- ${_rupiah.format(_n('biaya_event'))}',
                              warna: Colors.red.shade400,
                            ),
                          _baris(
                            'Alokasi Kas Sanggar',
                            _rupiah.format(_n('kas_sanggar')),
                            warna: dark
                                ? AppTheme.emasTerang
                                : const Color(0xFF8C6D10),
                            tebal: true,
                          ),
                          const Divider(height: 16),
                          _baris(
                            'Dana Honor Tersedia',
                            _rupiah.format(_n('dana_honor')),
                            tebal: true,
                          ),
                          _baris(
                            'Total Diatur ke Pemain',
                            _rupiah.format(_n('total_dibagikan')),
                          ),
                          _baris(
                            selisih >= 0
                                ? 'Sisa Dana Honor'
                                : 'Melebihi Dana Honor',
                            _rupiah.format(selisih.abs()),
                            tebal: true,
                            warna: selisih < 0
                                ? Colors.red.shade400
                                : (dark
                                      ? const Color(0xFF81C784)
                                      : const Color(0xFF2E7D32)),
                          ),
                        ],
                      ),
                    ),
                  ).animate().fadeIn(duration: 240.ms),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Text(
                        'Daftar Penerima Honor',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.marun.withValues(
                            alpha: dark ? 0.28 : 0.1,
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '$jmlPemain Pemain',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: dark ? AppTheme.emasTerang : AppTheme.marun,
                          ),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '$jmlDibayar/$jmlPemain dibayar',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Nominal honor diatur langsung oleh manajer untuk setiap pemain.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 10),
                  if (_rows.isEmpty)
                    const EmptyState(
                      icon: LucideIcons.users,
                      judul: 'Belum ada pemain ditugaskan',
                      pesan:
                          'Atur susunan pemain di halaman Pemain terlebih dahulu, lalu buka kembali halaman ini.',
                    ),
                  for (var i = 0; i < _rows.length; i++)
                    _kartuPemain(Map<String, dynamic>.from(_rows[i]), i, dark),
                ],
              ),
            ),
    );
  }

  Widget _kartuPemain(Map<String, dynamic> h, int index, bool dark) {
    final honor = double.tryParse('${h['jumlah_honor'] ?? 0}') ?? 0;
    final sudah = h['status_bayar'] == 'sudah';
    final bankInfo = [
      if (h['bank'] != null && '${h['bank']}'.isNotEmpty) '${h['bank']}',
      if (h['no_rekening'] != null && '${h['no_rekening']}'.isNotEmpty)
        '${h['no_rekening']}',
    ].join(' • ');

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: sudah ? null : () => _editNominal(h),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  NameAvatar('${h['nama']}', radius: 21),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${h['nama']}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                          ),
                        ),
                        Text(
                          '${h['peran'] ?? '-'} • ${h['jumlah_penampilan']}x tampil',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        honor > 0 ? _rupiah.format(honor) : 'Belum diatur',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14.5,
                          color: honor > 0
                              ? (dark ? AppTheme.emasTerang : AppTheme.marun)
                              : AppTheme.mutedText(context),
                        ),
                      ),
                      if (sudah)
                        Text(
                          'Dibayar',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: dark
                                ? const Color(0xFF81C784)
                                : const Color(0xFF2E7D32),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
              if (bankInfo.isNotEmpty) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.softSurface(context),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        LucideIcons.landmark,
                        size: 13,
                        color: AppTheme.mutedText(context),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          '$bankInfo${h['atas_nama'] != null ? ' (a.n. ${h['atas_nama']})' : ''}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const Divider(height: 16),
              Row(
                children: [
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                    ),
                    onPressed: sudah ? null : () => _editNominal(h),
                    icon: const Icon(LucideIcons.pencil, size: 14),
                    label: Text(honor > 0 ? 'Ubah Nominal' : 'Isi Honor'),
                  ),
                  const Spacer(),
                  Text(
                    sudah ? 'Sudah dibayar' : 'Tandai dibayar',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Switch(
                    value: sudah,
                    activeThumbColor: const Color(0xFF2E7D32),
                    onChanged: (v) {
                      if (v && honor <= 0) {
                        _pesan('Isi nominal honor terlebih dahulu');
                        return;
                      }
                      _ubah(h['id'], {'status_bayar': v ? 'sudah' : 'belum'});
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ).animate().fadeIn(delay: (index * 30).ms, duration: 240.ms);
  }
}
