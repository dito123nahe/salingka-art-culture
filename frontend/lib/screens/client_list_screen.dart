import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/client.dart';
import '../providers/client_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/error_state.dart';
import '../widgets/name_avatar.dart';
import '../widgets/shimmer_loading.dart';
import 'client_form_screen.dart';

class ClientListScreen extends StatefulWidget {
  const ClientListScreen({super.key});

  @override
  State<ClientListScreen> createState() => _ClientListScreenState();
}

class _ClientListScreenState extends State<ClientListScreen> {
  final _searchCtrl = TextEditingController();
  String _cari = '';
  String _filter = 'Semua';

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) context.read<ClientProvider>().fetchClients();
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _bukaWa(String? no) async {
    var s = (no ?? '').replaceAll(RegExp(r'[^0-9]'), '');
    if (s.startsWith('0')) s = '62${s.substring(1)}';
    if (s.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Klien belum memiliki nomor WhatsApp')),
        );
      }
      return;
    }
    await launchUrl(
      Uri.parse('https://wa.me/$s'),
      mode: LaunchMode.externalApplication,
    );
  }

  Future<void> _konfirmasiHapus(Client c, ClientProvider p) async {
    if (c.id == null) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Klien?'),
        content: Text('Data klien "${c.nama}" akan dihapus permanen.'),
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
      final msg = await p.deleteClient(c.id!);
      if (msg != null && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
      }
    }
  }

  Widget _ringkas(String label, String nilai, Color warna, IconData icon) {
    final dark = AppTheme.isDark(context);
    final fg = dark ? Color.lerp(warna, Colors.white, 0.3)! : warna;

    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, size: 15, color: fg),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: fg,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                nilai,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _kartu(Client c, ClientProvider p, int index) {
    final dark = AppTheme.isDark(context);
    final sumber = c.sumber ?? 'WhatsApp';
    final isIg = sumber.toLowerCase() == 'instagram';
    final warnaSumber = isIg
        ? const Color(0xFFC13584)
        : const Color(0xFF2E7D32);
    final fgSumber = dark
        ? Color.lerp(warnaSumber, Colors.white, 0.3)!
        : warnaSumber;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => ClientFormScreen(client: c)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              NameAvatar(c.nama, radius: 24),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      c.nama,
                      style: const TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        Icon(
                          LucideIcons.phone,
                          size: 13,
                          color: AppTheme.mutedText(context),
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            c.noHpOrWa(c),
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: warnaSumber.withValues(
                          alpha: dark ? 0.22 : 0.12,
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isIg
                                ? LucideIcons.camera
                                : LucideIcons.messageCircle,
                            size: 11.5,
                            color: fgSumber,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            sumber,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: fgSumber,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              IconButton.filledTonal(
                icon: const Icon(LucideIcons.messageCircle, size: 17),
                tooltip: 'Hubungi WhatsApp',
                visualDensity: VisualDensity.compact,
                onPressed: () => _bukaWa(c.noWa),
              ),
              const SizedBox(width: 4),
              IconButton(
                icon: Icon(
                  LucideIcons.trash2,
                  size: 18,
                  color: Colors.red.shade400,
                ),
                tooltip: 'Hapus',
                visualDensity: VisualDensity.compact,
                onPressed: () => _konfirmasiHapus(c, p),
              ),
            ],
          ),
        ),
      ),
    ).animate().fadeIn(delay: (index * 30).ms, duration: 240.ms);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<ClientProvider>();
    final semua = p.clients;
    final jmlWa = semua.where((c) => (c.sumber ?? 'WhatsApp') == 'WhatsApp').length;
    final jmlIg = semua.where((c) => c.sumber == 'Instagram').length;

    final daftar = semua.where((c) {
      final q = _cari.trim().toLowerCase();
      final cocokCari =
          q.isEmpty ||
          c.nama.toLowerCase().contains(q) ||
          (c.noWa ?? '').contains(q);
      final cocokFilter =
          _filter == 'Semua' || (c.sumber ?? 'WhatsApp') == _filter;
      return cocokCari && cocokFilter;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Daftar Klien'),
            Text(
              '${semua.length} pemesan terdaftar',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab_klien',
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const ClientFormScreen()),
        ),
        icon: const Icon(LucideIcons.userPlus),
        label: const Text('Tambah Klien'),
      ),
      body: p.loading
          ? const ListShimmer()
          : p.error != null
          ? ErrorState(pesan: p.error!, onRetry: p.fetchClients)
          : RefreshIndicator(
              onRefresh: p.fetchClients,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 96),
                children: [
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _ringkas(
                          'Total',
                          '${semua.length}',
                          AppTheme.marun,
                          LucideIcons.users,
                        ),
                        const SizedBox(width: 6),
                        _ringkas(
                          'WhatsApp',
                          '$jmlWa',
                          const Color(0xFF2E7D32),
                          LucideIcons.messageCircle,
                        ),
                        const SizedBox(width: 6),
                        _ringkas(
                          'Instagram',
                          '$jmlIg',
                          const Color(0xFFC13584),
                          LucideIcons.camera,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _searchCtrl,
                    decoration: InputDecoration(
                      prefixIcon: const Icon(LucideIcons.search, size: 18),
                      hintText: 'Cari nama atau no. WhatsApp...',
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
                      for (final f in ['Semua', 'WhatsApp', 'Instagram'])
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
                  const SizedBox(height: 8),
                  if (daftar.isEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 40),
                      child: EmptyState(
                        icon: LucideIcons.contact,
                        judul: 'Belum ada klien',
                        pesan:
                            'Tambahkan data pemesan lewat tombol Tambah Klien.',
                        aksiLabel: _cari.isEmpty && _filter == 'Semua'
                            ? 'Tambah Klien'
                            : null,
                        onAksi: _cari.isEmpty && _filter == 'Semua'
                            ? () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const ClientFormScreen(),
                                ),
                              )
                            : null,
                      ),
                    ),
                  for (var i = 0; i < daftar.length; i++)
                    _kartu(daftar[i], p, i),
                ],
              ),
            ),
    );
  }
}

extension on Client {
  String noHpOrWa(Client c) =>
      (c.noWa == null || c.noWa!.trim().isEmpty) ? 'Belum ada nomor WA' : c.noWa!;
}
