import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../models/dance.dart';
import '../providers/dance_provider.dart';
import '../providers/role_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/icon_badge.dart';

class DanceFormScreen extends StatefulWidget {
  final Dance? dance;
  const DanceFormScreen({super.key, this.dance});

  @override
  State<DanceFormScreen> createState() => _DanceFormScreenState();
}

class _DanceFormScreenState extends State<DanceFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nama;
  late TextEditingController _deskripsi;
  late TextEditingController _durasi;
  late TextEditingController _harga;
  String _kategori = 'Tradisional';
  late bool _aktif;
  final Map<int, int> _counts = {}; // role_id -> jumlah
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final d = widget.dance;
    _nama = TextEditingController(text: d?.namaTari ?? '');
    _deskripsi = TextEditingController(text: d?.deskripsi ?? '');
    _durasi = TextEditingController(text: d?.durasiMenit?.toString() ?? '');
    _harga = TextEditingController(
      text: d != null ? d.hargaDasar.toStringAsFixed(0) : '',
    );
    _kategori = d?.kategori ?? 'Tradisional';
    _aktif = d?.statusAktif ?? true;
    for (final r in d?.roles ?? <DanceRole>[]) {
      _counts[r.role.id!] = r.jumlah;
    }
    Future.microtask(() {
      if (mounted) context.read<RoleProvider>().fetchRoles();
    });
  }

  @override
  void dispose() {
    _nama.dispose();
    _deskripsi.dispose();
    _durasi.dispose();
    _harga.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final roles = context.read<RoleProvider>().roles;
    final chosen = roles
        .where((r) => (_counts[r.id] ?? 0) > 0)
        .map((r) => DanceRole(role: r, jumlah: _counts[r.id]!))
        .toList();
    final d = Dance(
      id: widget.dance?.id,
      namaTari: _nama.text.trim(),
      kategori: _kategori,
      durasiMenit: int.tryParse(_durasi.text.trim()),
      hargaDasar: double.tryParse(_harga.text.trim()) ?? 0,
      deskripsi: _deskripsi.text.trim().isEmpty ? null : _deskripsi.text.trim(),
      statusAktif: _aktif,
      roles: chosen,
    );
    final p = context.read<DanceProvider>();
    try {
      if (widget.dance == null) {
        await p.addDance(d);
      } else {
        await p.updateDance(d);
      }
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Gagal menyimpan tari')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.dance != null;
    final dark = AppTheme.isDark(context);
    final roles = context.watch<RoleProvider>().roles;
    final totalPemain = roles.fold<int>(
      0,
      (s, r) => s + (_counts[r.id] ?? 0),
    );

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(isEdit ? 'Ubah Tari' : 'Tambah Tari'),
            Text(
              isEdit
                  ? 'Perbarui detail repertoar & kebutuhan pemain'
                  : 'Tambahkan repertoar baru ke katalog sanggar',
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
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const IconBadge(
                          Icons.festival,
                          color: AppTheme.marun,
                          size: 36,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          'Informasi Repertoar',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _nama,
                      decoration: const InputDecoration(
                        labelText: 'Nama tari',
                        hintText: 'Contoh: Tari Piring, Tari Pasambahan',
                        prefixIcon: Icon(LucideIcons.sparkles, size: 18),
                      ),
                      validator: (v) => v == null || v.trim().isEmpty
                          ? 'Nama wajib diisi'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _deskripsi,
                      decoration: const InputDecoration(
                        labelText: 'Deskripsi singkat (opsional)',
                        prefixIcon: Icon(LucideIcons.fileText, size: 18),
                      ),
                      maxLines: 2,
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Kategori Tari',
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: SegmentedButton<String>(
                        segments: const [
                          ButtonSegment(
                            value: 'Tradisional',
                            icon: Icon(Icons.festival, size: 16),
                            label: Text('Tradisional'),
                          ),
                          ButtonSegment(
                            value: 'Kreasi',
                            icon: Icon(LucideIcons.wandSparkles, size: 16),
                            label: Text('Kreasi'),
                          ),
                        ],
                        selected: {_kategori},
                        onSelectionChanged: (s) =>
                            setState(() => _kategori = s.first),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _durasi,
                            decoration: const InputDecoration(
                              labelText: 'Durasi (menit)',
                              prefixIcon: Icon(LucideIcons.clock, size: 18),
                            ),
                            keyboardType: TextInputType.number,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextFormField(
                            controller: _harga,
                            decoration: const InputDecoration(
                              labelText: 'Harga dasar (Rp)',
                              prefixIcon: Icon(LucideIcons.banknote, size: 18),
                            ),
                            keyboardType: TextInputType.number,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Container(
                      decoration: BoxDecoration(
                        color: AppTheme.softSurface(context),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: AppTheme.cardBorder(context),
                        ),
                      ),
                      child: SwitchListTile(
                        title: const Text(
                          'Tari Aktif',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                        subtitle: Text(
                          'Tampil sebagai pilihan saat membuat booking',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        value: _aktif,
                        onChanged: (v) => setState(() => _aktif = v),
                      ),
                    ),
                  ],
                ),
              ),
            ).animate().fadeIn(duration: 240.ms),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const IconBadge(
                          LucideIcons.users,
                          color: AppTheme.emas,
                          size: 36,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Kebutuhan Pemain',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.marun.withValues(
                              alpha: dark ? 0.28 : 0.1,
                            ),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Text(
                            'Total: $totalPemain org',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: dark
                                  ? AppTheme.emasTerang
                                  : AppTheme.marun,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (roles.isEmpty)
                      Text(
                        'Belum ada peran terdaftar. Tambahkan melalui menu Peran.',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    for (final r in roles) ...[
                      Builder(
                        builder: (_) {
                          final n = _counts[r.id] ?? 0;
                          final active = n > 0;
                          return Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: active
                                  ? AppTheme.marun.withValues(
                                      alpha: dark ? 0.2 : 0.06,
                                    )
                                  : AppTheme.softSurface(context),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: active
                                    ? AppTheme.marun.withValues(alpha: 0.45)
                                    : AppTheme.cardBorder(context),
                              ),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        r.namaPeran,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 14,
                                        ),
                                      ),
                                      Text(
                                        r.kategori,
                                        style: Theme.of(
                                          context,
                                        ).textTheme.bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton.filledTonal(
                                  visualDensity: VisualDensity.compact,
                                  icon: const Icon(LucideIcons.minus, size: 16),
                                  onPressed: n > 0
                                      ? () => setState(
                                          () => _counts[r.id!] = n - 1,
                                        )
                                      : null,
                                ),
                                SizedBox(
                                  width: 30,
                                  child: Text(
                                    '$n',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 15.5,
                                      fontWeight: FontWeight.w700,
                                      color: active
                                          ? (dark
                                                ? AppTheme.emasTerang
                                                : AppTheme.marun)
                                          : null,
                                    ),
                                  ),
                                ),
                                IconButton.filledTonal(
                                  visualDensity: VisualDensity.compact,
                                  icon: const Icon(LucideIcons.plus, size: 16),
                                  onPressed: () =>
                                      setState(() => _counts[r.id!] = n + 1),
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
            ).animate().fadeIn(delay: 80.ms, duration: 240.ms),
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
                      : (isEdit ? 'Simpan Perubahan' : 'Simpan Tari'),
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
