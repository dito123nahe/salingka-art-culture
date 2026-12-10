import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../models/role.dart';
import '../providers/role_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/error_state.dart';
import '../widgets/icon_badge.dart';
import '../widgets/shimmer_loading.dart';

class RoleListScreen extends StatefulWidget {
  const RoleListScreen({super.key});

  @override
  State<RoleListScreen> createState() => _RoleListScreenState();
}

class _RoleListScreenState extends State<RoleListScreen> {
  static const kategori = ['Penari', 'Musisi', 'Produksi', 'Lainnya'];
  final _searchCtrl = TextEditingController();
  String _cari = '';
  String _filter = 'Semua';

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) context.read<RoleProvider>().fetchRoles();
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  IconData _ikonKategori(String kat) {
    switch (kat) {
      case 'Penari':
        return Icons.theater_comedy;
      case 'Musisi':
        return LucideIcons.music;
      case 'Produksi':
        return LucideIcons.clapperboard;
      default:
        return LucideIcons.sparkles;
    }
  }

  Color _warnaKategori(String kat) {
    switch (kat) {
      case 'Penari':
        return AppTheme.marun;
      case 'Musisi':
        return AppTheme.emas;
      case 'Produksi':
        return AppTheme.tersier;
      default:
        return const Color(0xFF2E7D32);
    }
  }

  Future<void> _tambah() async {
    final c = TextEditingController();
    String kat = 'Penari';
    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
            left: 16,
            right: 16,
            top: 4,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Tambah Peran Baru',
                style: Theme.of(ctx).textTheme.titleLarge,
              ),
              const SizedBox(height: 4),
              Text(
                'Contoh: Penari Piring, Pemain Talempong, Penata Rias',
                style: Theme.of(ctx).textTheme.bodySmall,
              ),
              const SizedBox(height: 14),
              TextField(
                controller: c,
                autofocus: true,
                decoration: const InputDecoration(
                  labelText: 'Nama peran',
                  prefixIcon: Icon(LucideIcons.badgeCheck, size: 18),
                ),
              ),
              const SizedBox(height: 14),
              Text('Kategori', style: Theme.of(ctx).textTheme.labelLarge),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final k in kategori)
                    ChoiceChip(
                      avatar: Icon(
                        _ikonKategori(k),
                        size: 15,
                        color: _warnaKategori(k),
                      ),
                      label: Text(k),
                      selected: kat == k,
                      onSelected: (_) => setD(() => kat = k),
                    ),
                ],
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
                  label: const Text('Simpan Peran'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (ok == true && c.text.trim().isNotEmpty && mounted) {
      await context.read<RoleProvider>().addRole(c.text.trim(), kat);
    }
  }

  Future<void> _konfirmasiHapus(Role r, RoleProvider p) async {
    if (r.id == null) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Peran?'),
        content: Text('Peran "${r.namaPeran}" akan dihapus permanen.'),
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
      await p.deleteRole(r.id!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<RoleProvider>();
    final dark = AppTheme.isDark(context);
    final daftar = p.roles.where((r) {
      final cocokCari =
          _cari.isEmpty ||
          r.namaPeran.toLowerCase().contains(_cari.toLowerCase());
      final cocokFilter = _filter == 'Semua' || r.kategori == _filter;
      return cocokCari && cocokFilter;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Peran & Posisi'),
            Text(
              '${p.roles.length} peran terdaftar di sanggar',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab_peran',
        onPressed: _tambah,
        icon: const Icon(LucideIcons.plus),
        label: const Text('Tambah Peran'),
      ),
      body: p.loading
          ? const ListShimmer()
          : p.error != null
          ? ErrorState(pesan: p.error!, onRetry: p.fetchRoles)
          : RefreshIndicator(
              onRefresh: p.fetchRoles,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 96),
                children: [
                  TextField(
                    controller: _searchCtrl,
                    decoration: InputDecoration(
                      prefixIcon: const Icon(LucideIcons.search, size: 18),
                      hintText: 'Cari nama peran...',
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
                  const SizedBox(height: 8),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (final f in ['Semua', ...kategori])
                          Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: ChoiceChip(
                              label: Text(f),
                              selected: _filter == f,
                              onSelected: (_) => setState(() => _filter = f),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (daftar.isEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 40),
                      child: EmptyState(
                        icon: LucideIcons.badgeCheck,
                        judul: 'Belum ada peran',
                        pesan:
                            'Tambahkan peran penari, pemusik, atau kru produksi.',
                        aksiLabel: _cari.isEmpty && _filter == 'Semua'
                            ? 'Tambah Peran'
                            : null,
                        onAksi: _cari.isEmpty && _filter == 'Semua'
                            ? _tambah
                            : null,
                      ),
                    ),
                  for (var i = 0; i < daftar.length; i++)
                    _kartuPeran(daftar[i], p, dark, i),
                ],
              ),
            ),
    );
  }

  Widget _kartuPeran(Role r, RoleProvider p, bool dark, int index) {
    final warna = _warnaKategori(r.kategori);
    final fg = dark ? Color.lerp(warna, Colors.white, 0.32)! : warna;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            IconBadge(_ikonKategori(r.kategori), color: warna, size: 42),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    r.namaPeran,
                    style: const TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: warna.withValues(alpha: dark ? 0.22 : 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      r.kategori,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: fg,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              icon: Icon(
                LucideIcons.trash2,
                size: 18,
                color: Colors.red.shade400,
              ),
              tooltip: 'Hapus',
              onPressed: () => _konfirmasiHapus(r, p),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(delay: (index * 30).ms, duration: 240.ms);
  }
}
