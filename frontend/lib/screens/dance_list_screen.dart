import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../models/dance.dart';
import '../providers/dance_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/error_state.dart';
import '../widgets/icon_badge.dart';
import '../widgets/shimmer_loading.dart';
import 'dance_form_screen.dart';

class DanceListScreen extends StatefulWidget {
  const DanceListScreen({super.key});

  @override
  State<DanceListScreen> createState() => _DanceListScreenState();
}

class _DanceListScreenState extends State<DanceListScreen> {
  final _rupiah = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );
  final _searchCtrl = TextEditingController();
  String _cari = '';
  String _filter = 'Semua';

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) context.read<DanceProvider>().fetchDances();
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _konfirmasiHapus(Dance d, DanceProvider p) async {
    if (d.id == null) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Tari?'),
        content: Text('Repertoar "${d.namaTari}" akan dihapus permanen.'),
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
      final msg = await p.deleteDance(d.id!);
      if (msg != null && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<DanceProvider>();
    final dark = AppTheme.isDark(context);
    final daftar = p.dances.where((d) {
      final cocokCari =
          _cari.isEmpty ||
          d.namaTari.toLowerCase().contains(_cari.toLowerCase());
      final cocokFilter = _filter == 'Semua' || d.kategori == _filter;
      return cocokCari && cocokFilter;
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Katalog Repertoar')),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab_tari',
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const DanceFormScreen()),
        ),
        icon: const Icon(LucideIcons.plus),
        label: const Text('Tambah Tari'),
      ),
      body: p.loading
          ? const ListShimmer()
          : p.error != null
          ? ErrorState(pesan: p.error!, onRetry: p.fetchDances)
          : RefreshIndicator(
              onRefresh: p.fetchDances,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                children: [
                  TextField(
                    controller: _searchCtrl,
                    decoration: InputDecoration(
                      prefixIcon: const Icon(LucideIcons.search, size: 18),
                      hintText: 'Cari nama tari...',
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
                  Row(
                    children: [
                      for (final f in ['Semua', 'Tradisional', 'Kreasi'])
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(f),
                            selected: _filter == f,
                            onSelected: (_) => setState(() => _filter = f),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (daftar.isEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 40),
                      child: EmptyState(
                        icon: Icons.festival,
                        judul: 'Belum ada tari',
                        pesan: 'Tambahkan repertoar lewat tombol Tambah Tari.',
                        aksiLabel: 'Tambah Tari',
                        onAksi: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const DanceFormScreen(),
                          ),
                        ),
                      ),
                    ),
                  for (var i = 0; i < daftar.length; i++)
                    _kartuTari(daftar[i], p, dark, i),
                ],
              ),
            ),
    );
  }

  Widget _kartuTari(Dance d, DanceProvider p, bool dark, int i) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => DanceFormScreen(dance: d)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.emas.withValues(alpha: dark ? 0.22 : 0.14),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      d.kategori,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: dark
                            ? AppTheme.emasTerang
                            : const Color(0xFF8C6D10),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (d.durasiMenit != null)
                    Row(
                      children: [
                        Icon(
                          LucideIcons.clock,
                          size: 13,
                          color: AppTheme.mutedText(context),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${d.durasiMenit} mnt',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  const Spacer(),
                  Text(
                    _rupiah.format(d.hargaDasar),
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                      color: dark ? AppTheme.emasTerang : AppTheme.marun,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const IconBadge(
                    Icons.festival,
                    size: 40,
                    color: AppTheme.marun,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      d.namaTari,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Icon(
                    d.statusAktif ? Icons.check_circle : Icons.cancel,
                    color: d.statusAktif ? const Color(0xFF2E7D32) : Colors.grey,
                    size: 20,
                  ),
                ],
              ),
              if (d.deskripsi != null && d.deskripsi!.trim().isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  d.deskripsi!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                decoration: BoxDecoration(
                  color: AppTheme.softSurface(context),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    Icon(
                      LucideIcons.users,
                      size: 14,
                      color: AppTheme.mutedText(context),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        d.roles.isEmpty
                            ? 'Kebutuhan pemain belum diatur'
                            : 'Kebutuhan: ${d.roles.map((r) => '${r.jumlah} ${r.role.namaPeran}').join(', ')}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                    IconButton(
                      icon: Icon(
                        LucideIcons.trash2,
                        size: 18,
                        color: Colors.red.shade400,
                      ),
                      visualDensity: VisualDensity.compact,
                      tooltip: 'Hapus',
                      onPressed: () => _konfirmasiHapus(d, p),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ).animate().fadeIn(delay: (i * 35).ms, duration: 250.ms);
  }
}
