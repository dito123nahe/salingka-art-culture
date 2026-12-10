import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/error_state.dart';
import '../widgets/icon_badge.dart';
import '../widgets/minang_pattern.dart';
import '../widgets/shimmer_loading.dart';
import '../widgets/status_chip.dart';

class FinanceScreen extends StatefulWidget {
  const FinanceScreen({super.key});

  @override
  State<FinanceScreen> createState() => _FinanceScreenState();
}

class _FinanceScreenState extends State<FinanceScreen> {
  final _rupiah = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  DateTime _bulan = DateTime(DateTime.now().year, DateTime.now().month);
  String _filter = 'semua';
  bool _lihatSemua = false;

  Map<String, dynamic> _ringkasan = {};
  List<dynamic> _profitPerEvent = [];
  List<dynamic> _transaksi = [];
  List<dynamic> _rincianMasuk = [];
  List<dynamic> _rincianKeluar = [];
  List<dynamic> _bookingsBulan = [];
  bool _loading = true;
  String? _error;

  String get _bulanStr =>
      '${_bulan.year}-${_bulan.month.toString().padLeft(2, '0')}';

  @override
  void initState() {
    super.initState();
    _load();
  }

  double _n(String k) => double.tryParse('${_ringkasan[k] ?? 0}') ?? 0;

  void _terapkan(Map data) {
    _ringkasan = Map<String, dynamic>.from(data['ringkasan'] ?? {});
    _profitPerEvent = (data['profit_per_event'] as List?) ?? [];
    _transaksi = (data['transaksi'] as List?) ?? [];
    _rincianMasuk = (data['rincian_masuk'] as List?) ?? [];
    _rincianKeluar = (data['rincian_keluar'] as List?) ?? [];
    _bookingsBulan = (data['bookings_bulan'] as List?) ?? [];
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final res = await ApiService.dio.get(
        '/pembukuan',
        queryParameters: {'bulan': _bulanStr, 'filter': _filter},
      );
      _terapkan(res.data);
    } catch (e) {
      _error = 'Gagal memuat pembukuan bulanan. Pastikan server berjalan.';
    }
    if (mounted) setState(() => _loading = false);
  }

  void _pesan(String s) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s)));
  }

  void _gantiBulan(int delta) {
    setState(() {
      _bulan = DateTime(_bulan.year, _bulan.month + delta);
    });
    _load();
  }

  Future<void> _pilihBulan() async {
    int tahun = _bulan.year;
    int bulan = _bulan.month;
    const namaBulan = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) => AlertDialog(
          title: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                onPressed: () => setD(() => tahun--),
                icon: const Icon(LucideIcons.chevronLeft),
              ),
              Text('$tahun', style: Theme.of(ctx).textTheme.titleLarge),
              IconButton(
                onPressed: () => setD(() => tahun++),
                icon: const Icon(LucideIcons.chevronRight),
              ),
            ],
          ),
          content: Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              for (var i = 1; i <= 12; i++)
                ChoiceChip(
                  label: Text(namaBulan[i - 1]),
                  selected: bulan == i,
                  onSelected: (_) => setD(() => bulan = i),
                ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Pilih'),
            ),
          ],
        ),
      ),
    );

    if (ok == true) {
      setState(() => _bulan = DateTime(tahun, bulan));
      _load();
    }
  }

  Future<void> _aturKasEvent(Map<String, dynamic> ev) async {
    String tipe = '${ev['kas_tipe'] ?? 'nominal'}';
    final nilaiAwal = double.tryParse('${ev['kas_nilai'] ?? 0}') ?? 0;
    final masuk = double.tryParse('${ev['masuk'] ?? 0}') ?? 0;
    final biayaEvent = double.tryParse('${ev['biaya_event'] ?? 0}') ?? 0;
    final labaEvent = (masuk - biayaEvent).clamp(0.0, double.infinity);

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
                    'Atur Profit Kas Event',
                    style: Theme.of(ctx).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${ev['jenis_acara']} • ${ev['klien']}',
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
                          'Simulasi Event Ini',
                          style: Theme.of(ctx).textTheme.labelLarge,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Uang Masuk: ${_rupiah.format(masuk)} • Biaya Event: ${_rupiah.format(biayaEvent)}',
                          style: Theme.of(ctx).textTheme.bodySmall,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Profit Kas Sanggar: ${_rupiah.format(previewKas)}',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.emas,
                          ),
                        ),
                        Text(
                          'Dana Honor Personil: ${_rupiah.format(previewHonor)}',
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
                      label: const Text('Simpan Kas Event'),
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
        '/pembukuan/bookings/${ev['id']}/kas',
        data: {
          'kas_tipe': tipe,
          'kas_nilai': val,
          'bulan': _bulanStr,
          'filter': _filter,
        },
      );
      setState(() => _terapkan(res.data));
      _pesan('Profit kas event berhasil diperbarui');
    } catch (e) {
      _pesan('Gagal menyimpan kas event');
    }
  }

  Future<void> _bukaFormTransaksi({Map<String, dynamic>? existing}) async {
    final isEdit = existing != null;
    String jenis = '${existing?['jenis'] ?? 'pemasukan'}';
    String sumber = '${existing?['sumber'] ?? 'event'}';
    int? bookingId = existing?['booking_id'] as int?;
    String kategori =
        '${existing?['kategori'] ?? (jenis == 'pemasukan' ? 'Kas Masuk' : 'Operasional')}';
    String statusLabel =
        '${existing?['status_label'] ?? (jenis == 'pemasukan' ? 'Terverifikasi' : 'Kas Operasional')}';
    DateTime tanggal = existing != null
        ? DateTime.parse('${existing['tanggal']}')
        : DateTime(_bulan.year, _bulan.month, DateTime.now().day.clamp(1, 28));

    final ketCtrl = TextEditingController(
      text: '${existing?['keterangan'] ?? ''}',
    );
    final catCtrl = TextEditingController(
      text: '${existing?['catatan'] ?? ''}',
    );
    final jmlCtrl = TextEditingController(
      text: existing != null
          ? (double.tryParse('${existing['jumlah']}') ?? 0).toStringAsFixed(0)
          : '',
    );

    const kategoriMasuk = [
      'Kas Masuk',
      'Setoran Kas',
      'DP Masuk',
      'Pelunasan',
      'Iuran Kas',
      'Lainnya',
    ];
    const kategoriKeluar = [
      'Bagi Hasil',
      'Logistik',
      'Aset Alat',
      'Operasional',
      'Konsumsi',
      'Lainnya',
    ];
    const statusOptions = [
      'Terverifikasi',
      'DP Masuk',
      'Disalurkan',
      'Kas Operasional',
      'Kas Sanggar',
    ];

    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) {
          final cats = jenis == 'pemasukan' ? kategoriMasuk : kategoriKeluar;
          if (!cats.contains(kategori)) {
            kategori = cats.first;
          }
          final tglStr = DateFormat('dd MMM yyyy', 'id_ID').format(tanggal);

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
                    isEdit ? 'Edit Transaksi' : 'Catat Transaksi Baru',
                    style: Theme.of(ctx).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: SegmentedButton<String>(
                      segments: const [
                        ButtonSegment(
                          value: 'pemasukan',
                          icon: Icon(LucideIcons.arrowDownLeft, size: 16),
                          label: Text('Pemasukan'),
                        ),
                        ButtonSegment(
                          value: 'pengeluaran',
                          icon: Icon(LucideIcons.arrowUpRight, size: 16),
                          label: Text('Pengeluaran'),
                        ),
                      ],
                      selected: {jenis},
                      onSelectionChanged: (s) => setS(() {
                        jenis = s.first;
                        kategori = jenis == 'pemasukan'
                            ? 'Kas Masuk'
                            : 'Logistik';
                        statusLabel = jenis == 'pemasukan'
                            ? 'Terverifikasi'
                            : 'Kas Operasional';
                      }),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: SegmentedButton<String>(
                      segments: const [
                        ButtonSegment(
                          value: 'event',
                          label: Text('Dari Event'),
                        ),
                        ButtonSegment(
                          value: 'operasional',
                          label: Text('Kas Operasional'),
                        ),
                      ],
                      selected: {sumber},
                      onSelectionChanged: (s) => setS(() {
                        sumber = s.first;
                        if (sumber == 'operasional') bookingId = null;
                      }),
                    ),
                  ),
                  if (sumber == 'event' && _bookingsBulan.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    DropdownButtonFormField<int?>(
                      initialValue:
                          _bookingsBulan.any((b) => b['id'] == bookingId)
                              ? bookingId
                              : null,
                      decoration: const InputDecoration(
                        labelText: 'Tautkan ke Event',
                      ),
                      items: [
                        const DropdownMenuItem<int?>(
                          value: null,
                          child: Text('Pilih event (opsional)'),
                        ),
                        for (final b in _bookingsBulan)
                          DropdownMenuItem<int?>(
                            value: b['id'] as int,
                            child: Text(
                              '${b['jenis_acara']} (${b['klien']})',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                      onChanged: (v) => setS(() => bookingId = v),
                    ),
                  ],
                  const SizedBox(height: 12),
                  Text('Kategori', style: Theme.of(ctx).textTheme.labelLarge),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final c in cats)
                        ChoiceChip(
                          label: Text(c),
                          selected: kategori == c,
                          onSelected: (_) => setS(() => kategori = c),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: ketCtrl,
                    decoration: InputDecoration(
                      labelText: 'Judul Transaksi',
                      hintText: jenis == 'pemasukan'
                          ? 'Contoh: Pelunasan Booking / DP 50%'
                          : 'Contoh: Honor Penari / Sewa Pick-up Alat',
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: catCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Keterangan Tambahan (opsional)',
                      hintText: 'Contoh: Dr. Erman Sutan • Transfer',
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: jmlCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Nominal (Rp)',
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () async {
                            final picked = await showDatePicker(
                              context: ctx,
                              initialDate: tanggal,
                              firstDate: DateTime(2023),
                              lastDate: DateTime(2030),
                            );
                            if (picked != null) {
                              setS(() => tanggal = picked);
                            }
                          },
                          child: InputDecorator(
                            decoration: const InputDecoration(
                              labelText: 'Tanggal',
                              suffixIcon: Icon(LucideIcons.calendar, size: 18),
                            ),
                            child: Text(tglStr),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: statusOptions.contains(statusLabel)
                        ? statusLabel
                        : statusOptions.first,
                    decoration: const InputDecoration(labelText: 'Label Status'),
                    items: [
                      for (final s in statusOptions)
                        DropdownMenuItem(value: s, child: Text(s)),
                    ],
                    onChanged: (v) {
                      if (v != null) setS(() => statusLabel = v);
                    },
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      onPressed: () => Navigator.pop(ctx, true),
                      icon: const Icon(LucideIcons.check, size: 18),
                      label: Text(
                        isEdit ? 'Simpan Perubahan' : 'Simpan Transaksi',
                      ),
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
    final nilai = double.tryParse(jmlCtrl.text.trim());
    if (ketCtrl.text.trim().isEmpty || nilai == null || nilai <= 0) {
      _pesan('Judul transaksi dan nominal wajib diisi dengan benar');
      return;
    }

    final tglIso =
        '${tanggal.year}-${tanggal.month.toString().padLeft(2, '0')}-${tanggal.day.toString().padLeft(2, '0')}';

    final payload = {
      'booking_id': sumber == 'event' ? bookingId : null,
      'sumber': sumber,
      'jenis': jenis,
      'kategori': kategori,
      'keterangan': ketCtrl.text.trim(),
      'catatan': catCtrl.text.trim().isEmpty ? null : catCtrl.text.trim(),
      'status_label': statusLabel,
      'jumlah': nilai,
      'tanggal': tglIso,
      'filter': _filter,
    };

    try {
      final res = isEdit
          ? await ApiService.dio.put(
              '/pembukuan/transactions/${existing['id']}',
              data: payload,
            )
          : await ApiService.dio.post(
              '/pembukuan/transactions',
              data: payload,
            );
      setState(() {
        _bulan = DateTime(tanggal.year, tanggal.month);
        _terapkan(res.data);
      });
      _pesan(isEdit ? 'Transaksi diperbarui' : 'Transaksi berhasil dicatat');
    } catch (e) {
      _pesan('Gagal menyimpan transaksi');
    }
  }

  Future<void> _hapusTransaksi(Map<String, dynamic> t) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Transaksi?'),
        content: Text('Transaksi "${t['keterangan'] ?? '-'}" akan dihapus.'),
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
    if (ok != true) return;
    try {
      final res = await ApiService.dio.delete(
        '/pembukuan/transactions/${t['id']}',
        queryParameters: {'filter': _filter},
      );
      setState(() => _terapkan(res.data));
      _pesan('Transaksi dihapus');
    } catch (e) {
      _pesan('Gagal menghapus transaksi');
    }
  }

  Future<void> _exportLaporan() async {
    final bulanJudul = DateFormat('MMMM yyyy', 'id_ID').format(_bulan);
    final buf = StringBuffer();
    buf.writeln('Laporan Keuangan Salingka Art & Culture - $bulanJudul');
    buf.writeln('Laba Bersih Bulan Ini,${_n('laba_bersih').toStringAsFixed(0)}');
    buf.writeln('Total Uang Masuk,${_n('pemasukan').toStringAsFixed(0)}');
    buf.writeln('Total Uang Keluar,${_n('pengeluaran').toStringAsFixed(0)}');
    buf.writeln('Total Tagihan Event,${_n('total_tagihan').toStringAsFixed(0)}');
    buf.writeln('Sisa Tagihan Event,${_n('sisa_tagihan').toStringAsFixed(0)}');
    buf.writeln('Profit Kas dari Event,${_n('kas_sanggar').toStringAsFixed(0)}');
    buf.writeln('Kas Bersih Bulan Ini,${_n('kas_bersih_bulan').toStringAsFixed(0)}');
    buf.writeln('Total Saldo Kas Terkumpul,${_n('saldo_kas_akumulasi').toStringAsFixed(0)}');
    buf.writeln('Honor Personil Disalurkan,${_n('honor_terbayar').toStringAsFixed(0)}');
    buf.writeln('');
    buf.writeln('Profit Kas Per Event');
    buf.writeln('Tanggal,Acara,Klien,Mode Kas,Nilai Kas,Masuk,Biaya Event,Honor Terbayar,Profit Kas Sanggar');
    for (final item in _profitPerEvent) {
      final e = Map<String, dynamic>.from(item);
      String esc(dynamic v) => '"${'${v ?? ''}'.replaceAll('"', '""')}"';
      buf.writeln(
        [
          esc(e['tanggal']),
          esc(e['jenis_acara']),
          esc(e['klien']),
          esc(e['kas_tipe']),
          e['kas_nilai'],
          e['masuk'],
          e['biaya_event'],
          e['honor_terbayar'],
          e['kas_sanggar'],
        ].join(','),
      );
    }
    buf.writeln('');
    buf.writeln('Tanggal,Sumber,Jenis,Kategori,Keterangan,Catatan,Status,Jumlah');
    for (final item in _transaksi) {
      final t = Map<String, dynamic>.from(item);
      String esc(dynamic v) => '"${'${v ?? ''}'.replaceAll('"', '""')}"';
      buf.writeln(
        [
          esc(t['tanggal']),
          esc(t['sumber']),
          esc(t['jenis']),
          esc(t['kategori']),
          esc(t['keterangan']),
          esc(t['catatan']),
          esc(t['status_label']),
          t['jumlah'],
        ].join(','),
      );
    }

    String? savedPath;
    try {
      final file = File(
        '${Directory.systemTemp.path}${Platform.pathSeparator}laporan_salingka_$_bulanStr.csv',
      );
      await file.writeAsString(buf.toString());
      savedPath = file.path;
    } catch (_) {
      savedPath = null;
    }

    if (!mounted) return;
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Laporan Keuangan • $bulanJudul',
              style: Theme.of(ctx).textTheme.titleLarge,
            ),
            const SizedBox(height: 6),
            Text(
              savedPath != null
                  ? 'File CSV tersimpan di: $savedPath'
                  : 'Laporan CSV siap disalin ke spreadsheet / Excel.',
              style: Theme.of(ctx).textTheme.bodySmall,
            ),
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              constraints: const BoxConstraints(maxHeight: 180),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.softSurface(ctx),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.cardBorder(ctx)),
              ),
              child: SingleChildScrollView(
                child: SelectableText(
                  buf.toString(),
                  style: const TextStyle(fontSize: 11.5, fontFamily: 'monospace'),
                ),
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: buf.toString()));
                  if (ctx.mounted) {
                    Navigator.pop(ctx);
                    _pesan('Laporan CSV berhasil disalin');
                  }
                },
                icon: const Icon(LucideIcons.copy, size: 17),
                label: const Text('Salin Data CSV'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _ringkasRp(double v) {
    if (v.abs() >= 1000000) {
      return '${(v / 1000000).toStringAsFixed(1)}M';
    }
    if (v.abs() >= 1000) {
      return '${(v / 1000).toStringAsFixed(0)}K';
    }
    return v.toStringAsFixed(0);
  }

  Widget _heroCard() {
    final labaBersih = _n('laba_bersih');
    final margin = _n('margin_persen');
    final pemasukan = _n('pemasukan');
    final sisaTagihan = _n('sisa_tagihan');
    final biayaKeluar = _n('pengeluaran');
    final kasSanggar = _n('kas_sanggar');
    final saldoKasSekarang = _n('saldo_kas_sekarang');
    final tglPosisiRaw = _ringkasan['tanggal_posisi_kas'] as String?;
    final tglPosisi = tglPosisiRaw != null
        ? DateFormat('dd MMM yy', 'id_ID').format(DateTime.parse(tglPosisiRaw))
        : 'hari ini';
    final honorTerbayar = _n('honor_terbayar');

    Widget miniMetric(String label, String val, Color accent) {
      return Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(13),
            border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: accent,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                val,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      );
    }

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
                spacing: 34,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: AppTheme.emasTerang,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 7),
                    const Expanded(
                      child: Text(
                        'LABA BERSIH BULAN INI',
                        style: TextStyle(
                          color: AppTheme.emasTerang,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.6,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        'Margin ${margin.toStringAsFixed(1)}%',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  _rupiah.format(labaBersih),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 30,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 2),
                const Text(
                  'Selisih total uang masuk dikurangi uang keluar bulan ini',
                  style: TextStyle(color: Colors.white70, fontSize: 11.5),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    miniMetric(
                      'Uang Masuk',
                      _rupiah.format(pemasukan),
                      AppTheme.emasTerang,
                    ),
                    const SizedBox(width: 8),
                    miniMetric(
                      'Uang Keluar',
                      _rupiah.format(biayaKeluar),
                      const Color(0xFFFFB4B4),
                    ),
                    const SizedBox(width: 8),
                    miniMetric(
                      'Sisa Tagihan',
                      _rupiah.format(sisaTagihan),
                      Colors.white70,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(13),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.22),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: AppTheme.emas.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Profit Kas Sanggar',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 11,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                _rupiah.format(kasSanggar),
                                style: const TextStyle(
                                  color: AppTheme.emasTerang,
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Kas Sekarang ($tglPosisi): ${_ringkasRp(saldoKasSekarang)}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white60,
                                  fontSize: 10,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Honor Disalurkan',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 11,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                _rupiah.format(honorTerbayar),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 2),
                              const Text(
                                'Dihitung per penampilan event',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: Colors.white60,
                                  fontSize: 10,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 300.ms).slideY(begin: 0.04);
  }

  Widget _kartuKasSanggar() {
    final kasEvent = _n('kas_sanggar');
    final kasLangsung = _n('kas_masuk_langsung');
    final kasKeluar = _n('kas_operasional_keluar');
    final kasBersih = _n('kas_bersih_bulan');
    final saldoTotal = _n('saldo_kas_akumulasi');
    final saldoSekarang = _n('saldo_kas_sekarang');
    final tglPosisiRaw = _ringkasan['tanggal_posisi_kas'] as String?;
    final tglPosisi = tglPosisiRaw != null
        ? DateFormat('dd MMM yyyy', 'id_ID').format(DateTime.parse(tglPosisiRaw))
        : 'hari ini';
    final dark = AppTheme.isDark(context);

    Widget baris(
      String label,
      String nilai, {
      Color? warna,
      bool tebal = false,
    }) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 3.5),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: tebal ? FontWeight.w700 : FontWeight.w400,
                ),
              ),
            ),
            Text(
              nilai,
              style: TextStyle(
                fontSize: tebal ? 13.5 : 12.5,
                fontWeight: tebal ? FontWeight.w700 : FontWeight.w600,
                color: warna,
              ),
            ),
          ],
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const IconBadge(
                  LucideIcons.piggyBank,
                  color: AppTheme.emas,
                  size: 34,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Posisi Kas Sanggar',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14.5,
                        ),
                      ),
                      Text(
                        'Akumulasi profit kas per event & operasional',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.emas.withValues(alpha: dark ? 0.25 : 0.16),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _rupiah.format(saldoSekarang),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: dark
                          ? AppTheme.emasTerang
                          : const Color(0xFF8C6D10),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            baris(
              '+ Profit Kas dari Event Bulan Ini',
              _rupiah.format(kasEvent),
              warna: const Color(0xFF2E7D32),
            ),
            if (kasLangsung > 0)
              baris(
                '+ Setoran Kas Langsung / Iuran',
                _rupiah.format(kasLangsung),
                warna: const Color(0xFF2E7D32),
              ),
            baris(
              '- Pemakaian Kas Operasional',
              '- ${_rupiah.format(kasKeluar)}',
              warna: Colors.red.shade400,
            ),
            const Divider(height: 14),
            baris(
              'Kas Bersih Bulan Ini',
              _rupiah.format(kasBersih),
              tebal: true,
              warna: dark ? AppTheme.emasTerang : AppTheme.marun,
            ),
            baris(
              'Saldo Kas s/d Akhir Bulan Ini',
              _rupiah.format(saldoTotal),
              tebal: true,
            ),
            baris(
              'Total Kas Tersedia Sekarang (per $tglPosisi)',
              _rupiah.format(saldoSekarang),
              tebal: true,
              warna: dark ? AppTheme.emasTerang : const Color(0xFF2E7D32),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(delay: 60.ms, duration: 240.ms);
  }

  Widget _kartuProfitPerEvent() {
    if (_profitPerEvent.isEmpty) return const SizedBox.shrink();
    final dark = AppTheme.isDark(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const IconBadge(
                  LucideIcons.calendarCheck2,
                  color: AppTheme.marun,
                  size: 34,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Profit Kas Per Event',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14.5,
                        ),
                      ),
                      Text(
                        'Atur nominal atau persen kas masing-masing event',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.softSurface(context),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${_profitPerEvent.length} Event',
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            for (final item in _profitPerEvent) ...[
              Builder(
                builder: (_) {
                  final ev = Map<String, dynamic>.from(item);
                  final tipe = '${ev['kas_tipe'] ?? 'nominal'}';
                  final nilai = double.tryParse('${ev['kas_nilai'] ?? 0}') ?? 0;
                  final masuk = double.tryParse('${ev['masuk'] ?? 0}') ?? 0;
                  final biaya =
                      (double.tryParse('${ev['biaya_event'] ?? 0}') ?? 0) +
                      (double.tryParse('${ev['honor_terbayar'] ?? 0}') ?? 0);
                  final profitKas =
                      double.tryParse('${ev['kas_sanggar'] ?? 0}') ?? 0;
                  final tgl = DateFormat(
                    'dd MMM',
                    'id_ID',
                  ).format(DateTime.parse('${ev['tanggal']}'));
                  final modeBadge = tipe == 'persen'
                      ? 'Persen ${nilai.toStringAsFixed(0)}%'
                      : 'Nominal Tetap';

                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.softSurface(context),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppTheme.cardBorder(context)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${ev['jenis_acara']}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    '${ev['klien']} • $tgl',
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            StatusChip('${ev['status']}'),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Masuk',
                                    style: Theme.of(
                                      context,
                                    ).textTheme.labelSmall,
                                  ),
                                  Text(
                                    _rupiah.format(masuk),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 12.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Biaya & Honor',
                                    style: Theme.of(
                                      context,
                                    ).textTheme.labelSmall,
                                  ),
                                  Text(
                                    _rupiah.format(biaya),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 12.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    'Profit Kas',
                                    style: Theme.of(
                                      context,
                                    ).textTheme.labelSmall,
                                  ),
                                  Text(
                                    _rupiah.format(profitKas),
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13,
                                      color: dark
                                          ? AppTheme.emasTerang
                                          : AppTheme.marun,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: AppTheme.emas.withValues(
                                  alpha: dark ? 0.24 : 0.14,
                                ),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                modeBadge,
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                  color: dark
                                      ? AppTheme.emasTerang
                                      : const Color(0xFF8C6D10),
                                ),
                              ),
                            ),
                            const Spacer(),
                            TextButton.icon(
                              style: TextButton.styleFrom(
                                visualDensity: VisualDensity.compact,
                              ),
                              onPressed: () => _aturKasEvent(ev),
                              icon: const Icon(LucideIcons.sliders, size: 14),
                              label: const Text('Atur Kas'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ],
        ),
      ),
    ).animate().fadeIn(delay: 90.ms, duration: 240.ms);
  }

  Widget _kartuRincianArus() {
    if (_rincianMasuk.isEmpty && _rincianKeluar.isEmpty) {
      return const SizedBox.shrink();
    }
    final dark = AppTheme.isDark(context);
    return Column(
      children: [
        if (_rincianMasuk.isNotEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const IconBadge(
                        LucideIcons.arrowDownLeft,
                        color: Color(0xFF2E7D32),
                        size: 34,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Sumber Uang Masuk',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 14.5,
                              ),
                            ),
                            Text(
                              'Asal dana & tanggal penerimaan bulan ini',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      Text(
                        _rupiah.format(_n('pemasukan')),
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13.5,
                          color: dark
                              ? const Color(0xFF81C784)
                              : const Color(0xFF2E7D32),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  for (final m in _rincianMasuk.take(4)) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${m['asal']}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13,
                                  ),
                                ),
                                Text(
                                  '${DateFormat('dd MMM yyyy', 'id_ID').format(DateTime.parse('${m['tanggal']}'))} • ${m['keterangan']}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '+ ${_rupiah.format((m['jumlah'] as num).toDouble())}',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 12.5,
                              color: dark
                                  ? AppTheme.emasTerang
                                  : const Color(0xFF8C6D10),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ).animate().fadeIn(duration: 240.ms),
        if (_rincianKeluar.isNotEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const IconBadge(
                        LucideIcons.arrowUpRight,
                        color: AppTheme.marun,
                        size: 34,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Alokasi Uang Keluar',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 14.5,
                              ),
                            ),
                            Text(
                              'Rincian penggunaan dana per keperluan',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      Text(
                        _rupiah.format(_n('pengeluaran')),
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13.5,
                          color: dark
                              ? const Color(0xFFFF9B9B)
                              : AppTheme.marun,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  for (final k in _rincianKeluar) ...[
                    Builder(
                      builder: (_) {
                        final pct = ((k['persen'] as num?) ?? 0).toDouble();
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      '${k['kategori']} (${k['jumlah_transaksi']}x)',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 12.5,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    '${_rupiah.format((k['total'] as num).toDouble())} • ${pct.toStringAsFixed(0)}%',
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(6),
                                child: LinearProgressIndicator(
                                  value: (pct / 100).clamp(0.0, 1.0),
                                  minHeight: 6,
                                  color: AppTheme.marun,
                                  backgroundColor: AppTheme.marun.withValues(
                                    alpha: 0.14,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                ],
              ),
            ),
          ).animate().fadeIn(delay: 60.ms, duration: 240.ms),
      ],
    );
  }

  IconData _ikonTransaksi(String jenis, String kategori) {
    final k = kategori.toLowerCase();
    if (k.contains('logistik')) return LucideIcons.truck;
    if (k.contains('aset') || k.contains('kostum')) return LucideIcons.shirt;
    if (jenis == 'pemasukan') return LucideIcons.arrowDown;
    return LucideIcons.arrowUp;
  }

  Color _warnaIkonTransaksi(String jenis, String kategori) {
    if (jenis == 'pemasukan') return const Color(0xFF9C7814);
    final k = kategori.toLowerCase();
    if (k.contains('logistik') || k.contains('aset')) {
      return AppTheme.tersier;
    }
    return AppTheme.marun;
  }

  Widget _kartuTransaksi(Map<String, dynamic> t, int index) {
    final dark = AppTheme.isDark(context);
    final jenis = '${t['jenis']}';
    final masuk = jenis == 'pemasukan';
    final kategori = '${t['kategori'] ?? (masuk ? 'Kas Masuk' : 'Operasional')}';
    final jumlah = double.tryParse('${t['jumlah'] ?? 0}') ?? 0;
    final tgl = DateFormat(
      'dd MMM yyyy',
      'id_ID',
    ).format(DateTime.parse('${t['tanggal']}'));

    final catatan = '${t['catatan'] ?? ''}'.trim();
    final bookingInfo = [
      if (t['booking_nama'] != null) '${t['booking_nama']}',
      if (t['client_nama'] != null) '${t['client_nama']}',
    ].join(' • ');
    final sub = catatan.isNotEmpty
        ? catatan
        : (bookingInfo.isNotEmpty
              ? bookingInfo
              : (t['sumber'] == 'operasional'
                    ? 'Kas Operasional Sanggar'
                    : 'Transaksi Event'));

    final statusLabel = '${t['status_label'] ?? ''}'.trim();
    final ikonColor = _warnaIkonTransaksi(jenis, kategori);
    final nominalColor = masuk
        ? (dark ? AppTheme.emasTerang : const Color(0xFF8C6D10))
        : (dark ? const Color(0xFFFF9B9B) : AppTheme.marun);

    Color tagBg;
    Color tagFg;
    if (statusLabel.toLowerCase().contains('dp')) {
      tagBg = AppTheme.emas.withValues(alpha: dark ? 0.28 : 0.22);
      tagFg = dark ? AppTheme.emasTerang : const Color(0xFF7A5D08);
    } else if (statusLabel.toLowerCase().contains('disalurkan')) {
      tagBg = AppTheme.marun.withValues(alpha: dark ? 0.28 : 0.12);
      tagFg = dark ? const Color(0xFFFFB4B4) : AppTheme.marun;
    } else {
      tagBg = AppTheme.softSurface(context);
      tagFg = AppTheme.mutedText(context);
    }

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _bukaFormTransaksi(existing: t),
        onLongPress: () => _hapusTransaksi(t),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IconBadge(
                _ikonTransaksi(jenis, kategori),
                color: ikonColor,
                size: 42,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            '${t['keterangan'] ?? kategori}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${masuk ? '+' : '-'} ${_rupiah.format(jumlah)}',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: nominalColor,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            sub,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          kategori,
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Text(
                          tgl,
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                        if (statusLabel.isNotEmpty) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: tagBg,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              statusLabel,
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w600,
                                color: tagFg,
                              ),
                            ),
                          ),
                        ],
                        const Spacer(),
                        InkWell(
                          onTap: () => _hapusTransaksi(t),
                          borderRadius: BorderRadius.circular(8),
                          child: Padding(
                            padding: const EdgeInsets.all(4),
                            child: Icon(
                              LucideIcons.trash2,
                              size: 15,
                              color: Colors.red.shade400,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ).animate().fadeIn(delay: (index * 30).ms, duration: 240.ms);
  }

  @override
  Widget build(BuildContext context) {
    final bulanJudul = DateFormat('MMMM yyyy', 'id_ID').format(_bulan);
    final daftarTampil = _lihatSemua
        ? _transaksi
        : _transaksi.take(5).toList();

    const filterItems = [
      ('semua', 'Semua'),
      ('masuk', 'Uang Masuk'),
      ('keluar', 'Uang Keluar'),
      ('operasional', 'Kas Operasional'),
    ];

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Pembukuan & Kas Sanggar'),
            Text(
              'Profit kas per event, operasional & arus kas',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 6),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              decoration: BoxDecoration(
                color: Theme.of(context).cardTheme.color,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.cardBorder(context)),
              ),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(LucideIcons.chevronLeft, size: 18),
                    onPressed: () => _gantiBulan(-1),
                  ),
                  Expanded(
                    child: InkWell(
                      onTap: _pilihBulan,
                      borderRadius: BorderRadius.circular(10),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              LucideIcons.calendar,
                              size: 16,
                              color: AppTheme.emas,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              bulanJudul,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                              ),
                            ),
                            const SizedBox(width: 4),
                            const Icon(LucideIcons.chevronDown, size: 15),
                          ],
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(LucideIcons.chevronRight, size: 18),
                    onPressed: () => _gantiBulan(1),
                  ),
                ],
              ),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 6),
            child: Row(
              children: [
                for (final f in filterItems)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(f.$2),
                      selected: _filter == f.$1,
                      selectedColor: AppTheme.marun,
                      labelStyle: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: _filter == f.$1 ? Colors.white : null,
                      ),
                      onSelected: (_) {
                        setState(() => _filter = f.$1);
                        _load();
                      },
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: _loading
                ? const ListShimmer(count: 4, itemHeight: 120)
                : _error != null
                ? ErrorState(pesan: _error!, onRetry: _load)
                : RefreshIndicator(
                    onRefresh: _load,
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(16, 6, 16, 32),
                      children: [
                        _heroCard(),
                        const SizedBox(height: 10),
                        _kartuKasSanggar(),
                        const SizedBox(height: 10),
                        _kartuProfitPerEvent(),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            style: FilledButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            onPressed: () => _bukaFormTransaksi(),
                            icon: const Icon(LucideIcons.circlePlus, size: 18),
                            label: const Text(
                              'Catat Transaksi Baru',
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 13),
                              side: BorderSide(
                                color: AppTheme.cardBorder(context),
                              ),
                              backgroundColor:
                                  Theme.of(context).cardTheme.color,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            onPressed: _exportLaporan,
                            icon: const Icon(LucideIcons.download, size: 17),
                            label: const Text(
                              'Download Laporan Keuangan (CSV)',
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        _kartuRincianArus(),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Text(
                              'Riwayat Transaksi',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: AppTheme.softSurface(context),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                '${_transaksi.length} Transaksi',
                                style: Theme.of(context).textTheme.labelSmall,
                              ),
                            ),
                            const Spacer(),
                            if (_transaksi.length > 5)
                              TextButton(
                                onPressed: () => setState(
                                  () => _lihatSemua = !_lihatSemua,
                                ),
                                child: Text(
                                  _lihatSemua ? 'Ringkas' : 'Lihat Semua ›',
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        if (_transaksi.isEmpty)
                          EmptyState(
                            icon: LucideIcons.receipt,
                            judul: 'Belum ada transaksi bulan ini',
                            pesan:
                                'Catat pemasukan event atau biaya operasional sanggar.',
                            aksiLabel: 'Catat Transaksi',
                            onAksi: () => _bukaFormTransaksi(),
                          ),
                        for (var i = 0; i < daftarTampil.length; i++)
                          _kartuTransaksi(
                            Map<String, dynamic>.from(daftarTampil[i]),
                            i,
                          ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppTheme.softSurface(context),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: AppTheme.cardBorder(context),
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(
                                LucideIcons.lightbulb,
                                size: 18,
                                color: AppTheme.emas,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Falsafah Barek Samo Dipikua',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 13,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      'Profit kas dari setiap event dikumpulkan untuk perawatan alat musik tradisional & biaya latihan bersama mahasiswa IMAMI Surabaya.',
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
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
