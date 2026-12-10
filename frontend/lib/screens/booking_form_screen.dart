import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../models/booking.dart';
import '../providers/booking_provider.dart';
import '../providers/client_provider.dart';
import '../providers/dance_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/icon_badge.dart';
import '../widgets/status_chip.dart';

class BookingFormScreen extends StatefulWidget {
  final Booking? booking;
  const BookingFormScreen({super.key, this.booking});

  @override
  State<BookingFormScreen> createState() => _BookingFormScreenState();
}

class _BookingFormScreenState extends State<BookingFormScreen> {
  static const int _baru = -1;
  static const _statuses = ['dp', 'lunas', 'selesai', 'batal'];

  final _rupiah = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _acara;
  late final TextEditingController _lokasi;
  late final TextEditingController _maps;
  late final TextEditingController _biaya;
  late final TextEditingController _catatan;
  final _bayarAwal = TextEditingController();
  final _klienNama = TextEditingController();
  final _klienWa = TextEditingController();
  int? _clientId;
  String? _tanggal;
  String? _jamMulai;
  String? _jamSelesai;
  String _status = 'dp';
  DateTime _tanggalBayar = DateTime.now();
  final Set<int> _danceIds = {};
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final b = widget.booking;
    _acara = TextEditingController(text: b?.jenisAcara ?? '');
    _lokasi = TextEditingController(text: b?.lokasi ?? '');
    _maps = TextEditingController(text: b?.linkMaps ?? '');
    _biaya = TextEditingController(
      text: b != null ? b.totalBiaya.toStringAsFixed(0) : '',
    );
    _catatan = TextEditingController(text: b?.catatan ?? '');
    _clientId = b?.clientId;
    _tanggal = b?.tanggal;
    _jamMulai = b?.jamMulai;
    _jamSelesai = b?.jamSelesai;
    final st = b?.status ?? 'dp';
    _status = _statuses.contains(st) ? st : 'dp';
    for (final d in b?.dances ?? []) {
      if (d.id != null) _danceIds.add(d.id!);
    }
    Future.microtask(() {
      if (!mounted) return;
      context.read<ClientProvider>().fetchClients();
      context.read<DanceProvider>().fetchDances();
    });
  }

  @override
  void dispose() {
    _acara.dispose();
    _lokasi.dispose();
    _maps.dispose();
    _biaya.dispose();
    _catatan.dispose();
    _bayarAwal.dispose();
    _klienNama.dispose();
    _klienWa.dispose();
    super.dispose();
  }

  Future<void> _pilihTanggal() async {
    final now = DateTime.now();
    final d = await showDatePicker(
      context: context,
      initialDate: _tanggal != null ? DateTime.parse(_tanggal!) : now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 3),
    );
    if (d != null) {
      setState(
        () => _tanggal =
            '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}',
      );
    }
  }

  Future<void> _pilihJam(bool mulai) async {
    final awalStr = mulai ? _jamMulai : _jamSelesai;
    TimeOfDay init = const TimeOfDay(hour: 19, minute: 0);
    if (awalStr != null && awalStr.contains(':')) {
      final parts = awalStr.split(':');
      final h = int.tryParse(parts[0]);
      final m = int.tryParse(parts[1]);
      if (h != null && m != null) init = TimeOfDay(hour: h, minute: m);
    }
    final t = await showTimePicker(context: context, initialTime: init);
    if (t != null) {
      final s =
          '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
      setState(() {
        if (mulai) {
          _jamMulai = s;
        } else {
          _jamSelesai = s;
        }
      });
    }
  }

  String? _n(TextEditingController c) =>
      c.text.trim().isEmpty ? null : c.text.trim();

  Future<void> _save() async {
    if (_saving) return;
    if (!_formKey.currentState!.validate()) return;
    if (_tanggal == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tanggal acara wajib dipilih')),
      );
      return;
    }
    setState(() => _saving = true);
    final baru = _clientId == _baru;
    final allDances = context.read<DanceProvider>().dances;
    final bayarAwal = double.tryParse(_bayarAwal.text.trim());
    final tglBayarIso =
        '${_tanggalBayar.year}-${_tanggalBayar.month.toString().padLeft(2, '0')}-${_tanggalBayar.day.toString().padLeft(2, '0')}';

    final b = Booking(
      id: widget.booking?.id,
      clientId: baru ? null : _clientId,
      klienBaru: baru
          ? {
              'nama': _klienNama.text.trim(),
              'no_wa': _n(_klienWa),
              'sumber': 'WhatsApp',
            }
          : null,
      jenisAcara: _acara.text.trim(),
      tanggal: _tanggal!,
      jamMulai: _jamMulai,
      jamSelesai: _jamSelesai,
      lokasi: _n(_lokasi),
      linkMaps: _n(_maps),
      totalBiaya: double.tryParse(_biaya.text.trim()) ?? 0,
      status: _status,
      catatan: _n(_catatan),
      dances: allDances.where((d) => _danceIds.contains(d.id)).toList(),
      bayarAwal: bayarAwal != null && bayarAwal > 0 ? bayarAwal : null,
      tanggalBayar: (bayarAwal != null && bayarAwal > 0) || _status == 'lunas'
          ? tglBayarIso
          : null,
    );
    final p = context.read<BookingProvider>();
    final cp = context.read<ClientProvider>();
    final nav = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final bentrok = widget.booking == null
          ? await p.addBooking(b)
          : await p.updateBooking(b);
      if (baru) cp.fetchClients();
      nav.pop();
      if (bentrok > 0) {
        messenger.showSnackBar(
          SnackBar(
            content: Text(
              'Tersimpan. Peringatan: ada $bentrok booking lain di tanggal ini.',
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) setState(() => _saving = false);
      messenger.showSnackBar(
        const SnackBar(content: Text('Gagal menyimpan booking')),
      );
    }
  }

  Widget _sectionCard({
    required IconData icon,
    required Color color,
    required String title,
    required List<Widget> children,
    Widget? trailing,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                IconBadge(icon, color: color, size: 36),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                ?trailing,
              ],
            ),
            const SizedBox(height: 14),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _timeTile({
    required String label,
    required String? value,
    required VoidCallback onTap,
  }) {
    final filled = value != null;
    final dark = AppTheme.isDark(context);
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            color: AppTheme.softSurface(context),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: filled
                  ? AppTheme.marun.withValues(alpha: 0.45)
                  : AppTheme.cardBorder(context),
            ),
          ),
          child: Row(
            children: [
              Icon(
                LucideIcons.clock,
                size: 16,
                color: filled
                    ? (dark ? AppTheme.emasTerang : AppTheme.marun)
                    : AppTheme.mutedText(context),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                    Text(
                      value ?? '--:--',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                        color: filled ? null : AppTheme.mutedText(context),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.booking != null;
    final dark = AppTheme.isDark(context);
    final clients = context.watch<ClientProvider>().clients;
    final dances = context
        .watch<DanceProvider>()
        .dances
        .where((d) => d.statusAktif || _danceIds.contains(d.id))
        .toList();
    final int? nilaiKlien =
        (_clientId == _baru || clients.any((c) => c.id == _clientId))
        ? _clientId
        : null;

    final estimasiTari = dances
        .where((d) => _danceIds.contains(d.id))
        .fold<double>(0, (s, d) => s + d.hargaDasar);

    final tglLabel = _tanggal != null
        ? DateFormat(
            'EEEE, dd MMMM yyyy',
            'id_ID',
          ).format(DateTime.parse(_tanggal!))
        : 'Pilih tanggal acara';

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(isEdit ? 'Ubah Booking' : 'Tambah Booking'),
            Text(
              isEdit
                  ? 'Perbarui detail pementasan & tarif'
                  : 'Catat jadwal acara baru sanggar',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            _sectionCard(
              icon: LucideIcons.userCheck,
              color: AppTheme.marun,
              title: 'Klien & Jenis Acara',
              children: [
                DropdownButtonFormField<int>(
                  key: ValueKey('klien-$nilaiKlien-${clients.length}'),
                  initialValue: nilaiKlien,
                  decoration: const InputDecoration(
                    labelText: 'Klien / Pemesan',
                    prefixIcon: Icon(LucideIcons.user, size: 18),
                  ),
                  items: [
                    const DropdownMenuItem<int>(
                      value: _baru,
                      child: Text('+ Tambah klien baru'),
                    ),
                    ...clients.map(
                      (c) => DropdownMenuItem<int>(
                        value: c.id,
                        child: Text(c.nama),
                      ),
                    ),
                  ],
                  onChanged: (v) => setState(() => _clientId = v),
                  validator: (v) =>
                      v == null ? 'Pilih klien atau klien baru' : null,
                ),
                if (_clientId == _baru) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.softSurface(context),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppTheme.cardBorder(context)),
                    ),
                    child: Column(
                      children: [
                        TextFormField(
                          controller: _klienNama,
                          decoration: const InputDecoration(
                            labelText: 'Nama klien baru',
                            prefixIcon: Icon(LucideIcons.userPlus, size: 18),
                          ),
                          validator: (v) => v == null || v.trim().isEmpty
                              ? 'Nama wajib diisi'
                              : null,
                        ),
                        const SizedBox(height: 10),
                        TextFormField(
                          controller: _klienWa,
                          decoration: const InputDecoration(
                            labelText: 'No. WhatsApp (opsional)',
                            hintText: '6281234567890',
                            prefixIcon: Icon(
                              LucideIcons.messageCircle,
                              size: 18,
                            ),
                          ),
                          keyboardType: TextInputType.phone,
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                TextFormField(
                  controller: _acara,
                  decoration: const InputDecoration(
                    labelText: 'Jenis acara',
                    hintText: 'Contoh: Baralek Pernikahan, Wisuda, Gala Dinner',
                    prefixIcon: Icon(LucideIcons.sparkles, size: 18),
                  ),
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? 'Wajib diisi' : null,
                ),
              ],
            ).animate().fadeIn(duration: 240.ms),
            const SizedBox(height: 8),
            _sectionCard(
              icon: LucideIcons.calendarClock,
              color: AppTheme.emas,
              title: 'Waktu & Lokasi Acara',
              children: [
                InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: _pilihTanggal,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 13,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.softSurface(context),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: _tanggal != null
                            ? AppTheme.marun.withValues(alpha: 0.45)
                            : AppTheme.cardBorder(context),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          LucideIcons.calendarDays,
                          size: 18,
                          color: _tanggal != null
                              ? (dark ? AppTheme.emasTerang : AppTheme.marun)
                              : AppTheme.mutedText(context),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Tanggal Acara',
                                style: Theme.of(context).textTheme.labelSmall,
                              ),
                              Text(
                                tglLabel,
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                  color: _tanggal != null
                                      ? null
                                      : AppTheme.mutedText(context),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          LucideIcons.chevronRight,
                          size: 16,
                          color: AppTheme.mutedText(context),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    _timeTile(
                      label: 'Jam Mulai',
                      value: _jamMulai,
                      onTap: () => _pilihJam(true),
                    ),
                    const SizedBox(width: 10),
                    _timeTile(
                      label: 'Jam Selesai',
                      value: _jamSelesai,
                      onTap: () => _pilihJam(false),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _lokasi,
                  decoration: const InputDecoration(
                    labelText: 'Lokasi / Gedung',
                    prefixIcon: Icon(LucideIcons.mapPin, size: 18),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _maps,
                  decoration: const InputDecoration(
                    labelText: 'Link Google Maps (opsional)',
                    hintText: 'https://maps.app.goo.gl/...',
                    prefixIcon: Icon(LucideIcons.map, size: 18),
                  ),
                  keyboardType: TextInputType.url,
                  validator: (v) {
                    final s = v?.trim() ?? '';
                    if (s.isEmpty) return null;
                    return s.startsWith('http')
                        ? null
                        : 'Harus diawali https://';
                  },
                ),
              ],
            ).animate().fadeIn(delay: 60.ms, duration: 240.ms),
            const SizedBox(height: 8),
            _sectionCard(
              icon: LucideIcons.wallet,
              color: const Color(0xFF2E7D32),
              title: 'Biaya, Status & Catatan',
              children: [
                TextFormField(
                  controller: _biaya,
                  decoration: InputDecoration(
                    labelText: 'Total biaya (Rp)',
                    prefixIcon: const Icon(LucideIcons.banknote, size: 18),
                    helperText: estimasiTari > 0
                        ? 'Estimasi tarif dasar tari terpilih: ${_rupiah.format(estimasiTari)}'
                        : null,
                    suffixIcon: estimasiTari > 0
                        ? TextButton(
                            onPressed: () => setState(
                              () => _biaya.text = estimasiTari.toStringAsFixed(0),
                            ),
                            child: const Text('Pakai'),
                          )
                        : null,
                  ),
                  keyboardType: TextInputType.number,
                  validator: (v) =>
                      double.tryParse(v ?? '') == null ? 'Isi angka' : null,
                ),
                const SizedBox(height: 14),
                Text(
                  'Status Pembayaran / Acara',
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final s in _statuses)
                      ChoiceChip(
                        avatar: Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: StatusChip.warna(s),
                            shape: BoxShape.circle,
                          ),
                        ),
                        label: Text(StatusChip.label(s)),
                        selected: _status == s,
                        onSelected: (_) => setState(() => _status = s),
                      ),
                  ],
                ),
                if (_status == 'dp' || _status == 'lunas') ...[
                  const SizedBox(height: 14),
                  Container(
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
                            const Icon(
                              LucideIcons.arrowDownLeft,
                              size: 15,
                              color: Color(0xFF2E7D32),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Catat Uang Masuk ke Pembukuan',
                              style: Theme.of(context).textTheme.labelLarge,
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _bayarAwal,
                                keyboardType: TextInputType.number,
                                decoration: InputDecoration(
                                  labelText: _status == 'lunas'
                                      ? 'Nominal masuk (opsional)'
                                      : 'Nominal DP masuk (Rp)',
                                  hintText: _status == 'lunas'
                                      ? 'Kosong = lunas penuh'
                                      : 'Contoh: 1500000',
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: InkWell(
                                borderRadius: BorderRadius.circular(14),
                                onTap: () async {
                                  final p = await showDatePicker(
                                    context: context,
                                    initialDate: _tanggalBayar,
                                    firstDate: DateTime(2023),
                                    lastDate: DateTime(2030),
                                  );
                                  if (p != null) {
                                    setState(() => _tanggalBayar = p);
                                  }
                                },
                                child: InputDecorator(
                                  decoration: const InputDecoration(
                                    labelText: 'Tanggal masuk',
                                    suffixIcon: Icon(
                                      LucideIcons.calendar,
                                      size: 16,
                                    ),
                                  ),
                                  child: Text(
                                    DateFormat(
                                      'dd MMM yy',
                                      'id_ID',
                                    ).format(_tanggalBayar),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                TextFormField(
                  controller: _catatan,
                  decoration: const InputDecoration(
                    labelText: 'Catatan tambahan (opsional)',
                    prefixIcon: Icon(LucideIcons.stickyNote, size: 18),
                  ),
                  maxLines: 2,
                ),
              ],
            ).animate().fadeIn(delay: 120.ms, duration: 240.ms),
            const SizedBox(height: 8),
            _sectionCard(
              icon: Icons.theater_comedy,
              color: AppTheme.tersier,
              title: 'Tari yang Dipesan',
              trailing: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.marun.withValues(alpha: dark ? 0.28 : 0.1),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  '${_danceIds.length} dipilih',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: dark ? AppTheme.emasTerang : AppTheme.marun,
                  ),
                ),
              ),
              children: [
                if (dances.isEmpty)
                  Text(
                    'Belum ada repertoar tari aktif.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                for (final d in dances) ...[
                  InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => setState(() {
                      if (_danceIds.contains(d.id)) {
                        _danceIds.remove(d.id);
                      } else {
                        _danceIds.add(d.id!);
                      }
                    }),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: _danceIds.contains(d.id)
                            ? AppTheme.marun.withValues(
                                alpha: dark ? 0.22 : 0.08,
                              )
                            : AppTheme.softSurface(context),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: _danceIds.contains(d.id)
                              ? AppTheme.marun.withValues(alpha: 0.5)
                              : AppTheme.cardBorder(context),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            _danceIds.contains(d.id)
                                ? LucideIcons.circleCheck
                                : LucideIcons.circle,
                            size: 20,
                            color: _danceIds.contains(d.id)
                                ? (dark ? AppTheme.emasTerang : AppTheme.marun)
                                : AppTheme.mutedText(context),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  d.namaTari,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14,
                                  ),
                                ),
                                Text(
                                  '${d.kategori}${d.durasiMenit != null ? ' • ${d.durasiMenit} mnt' : ''}',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          Text(
                            _rupiah.format(d.hargaDasar),
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 12.5,
                              color: dark
                                  ? AppTheme.emasTerang
                                  : AppTheme.marun,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ).animate().fadeIn(delay: 180.ms, duration: 240.ms),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: _saving ? null : _save,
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
                  _saving
                      ? 'Menyimpan...'
                      : (isEdit ? 'Simpan Perubahan' : 'Simpan Booking'),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
