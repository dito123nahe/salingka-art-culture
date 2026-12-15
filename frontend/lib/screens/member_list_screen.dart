import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/member.dart';
import '../providers/member_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/curved_header.dart';
import '../widgets/empty_state.dart';
import '../widgets/error_state.dart';
import '../widgets/name_avatar.dart';
import '../widgets/shimmer_loading.dart';
import 'member_form_screen.dart';

class MemberListScreen extends StatefulWidget {
  const MemberListScreen({super.key});

  @override
  State<MemberListScreen> createState() => _MemberListScreenState();
}

class _MemberListScreenState extends State<MemberListScreen> {
  final _searchCtrl = TextEditingController();
  String _cari = '';
  String _filter = 'Semua';

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) context.read<MemberProvider>().fetchMembers();
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _wa(String? no) async {
    var s = (no ?? '').replaceAll(RegExp(r'[^0-9]'), '');
    if (s.startsWith('0')) s = '62${s.substring(1)}';
    if (s.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Anggota belum memiliki nomor WhatsApp')),
        );
      }
      return;
    }
    await launchUrl(
      Uri.parse('https://wa.me/$s'),
      mode: LaunchMode.externalApplication,
    );
  }

  Future<void> _konfirmasiHapus(Member m, MemberProvider p) async {
    if (m.id == null) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Anggota?'),
        content: Text('Data anggota "${m.nama}" akan dihapus permanen.'),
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
      final err = await p.deleteMember(m.id!);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(err ?? 'Anggota "${m.nama}" berhasil dihapus'),
          ),
        );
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
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _kartu(Member m, MemberProvider p, int index) {
    final dark = AppTheme.isDark(context);
    final sub = [
      if (m.tahunMasuk != null) 'Angkatan ${m.tahunMasuk}',
      if (m.kampus != null) m.kampus!,
    ].join(' • ');
    final warnaStatus = m.statusAktif ? const Color(0xFF2E7D32) : Colors.grey;
    final statusFg = dark
        ? Color.lerp(warnaStatus, Colors.white, 0.35)!
        : warnaStatus;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => MemberFormScreen(member: m)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Stack(
                    children: [
                      NameAvatar(m.nama, radius: 24),
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            color: warnaStatus,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Theme.of(context).cardTheme.color!,
                              width: 2,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          m.nama,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (m.gelarAdat != null &&
                            m.gelarAdat!.trim().isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Text(
                              m.gelarAdat!,
                              style: TextStyle(
                                color: dark
                                    ? AppTheme.emasTerang
                                    : AppTheme.marun,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        if (sub.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Text(
                              sub,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: warnaStatus.withValues(alpha: dark ? 0.22 : 0.12),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: warnaStatus.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Text(
                      m.statusAktif
                          ? 'Siap tampil'
                          : (m.statusKeterangan ?? 'Cuti'),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: statusFg,
                      ),
                    ),
                  ),
                ],
              ),
              if (m.roles.isNotEmpty) ...[
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final r in m.roles)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.softSurface(context),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: AppTheme.cardBorder(context),
                          ),
                        ),
                        child: Text(
                          r.namaPeran,
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
              const Divider(height: 20),
              Row(
                children: [
                  Icon(
                    LucideIcons.phone,
                    size: 15,
                    color: statusFg,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      m.noHp ?? '-',
                      style: const TextStyle(fontSize: 13),
                    ),
                  ),
                  IconButton.filledTonal(
                    icon: const Icon(LucideIcons.messageCircle, size: 17),
                    tooltip: 'WhatsApp',
                    visualDensity: VisualDensity.compact,
                    onPressed: () => _wa(m.noHp),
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
                    onPressed: () => _konfirmasiHapus(m, p),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ).animate().fadeIn(delay: (index * 30).ms, duration: 250.ms);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<MemberProvider>();
    final semua = p.members;
    final aktif = semua.where((m) => m.statusAktif).length;
    final namaPeran = <String>{
      for (final m in semua) ...m.roles.map((r) => r.namaPeran),
    }.toList()..sort();

    final daftar = semua.where((m) {
      final q = _cari.toLowerCase();
      final cocokCari =
          q.isEmpty ||
          m.nama.toLowerCase().contains(q) ||
          (m.noHp ?? '').contains(q) ||
          (m.kampus ?? '').toLowerCase().contains(q) ||
          (m.gelarAdat ?? '').toLowerCase().contains(q) ||
          (m.tahunMasuk?.toString() ?? '').contains(q);
      final cocokFilter = _filter == 'Semua'
          ? true
          : _filter == 'Siap tampil'
          ? m.statusAktif
          : _filter == 'Cuti'
          ? !m.statusAktif
          : m.roles.any((r) => r.namaPeran == _filter);
      return cocokCari && cocokFilter;
    }).toList();

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab_anggota',
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const MemberFormScreen()),
        ),
        icon: const Icon(LucideIcons.userPlus),
        label: const Text('Tambah Anggota'),
      ),
      body: Column(
        children: [
          CurvedHeader(
            judul: 'Direktori Anggota',
            subjudul: '${semua.length} anggota • $aktif siap tampil',
          ),
          Expanded(
            child: p.loading
                ? const ListShimmer()
                : p.error != null
                ? ErrorState(pesan: p.error!, onRetry: p.fetchMembers)
                : RefreshIndicator(
                    onRefresh: p.fetchMembers,
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(12, 10, 12, 96),
                      children: [
                        Row(
                          children: [
                            _ringkas(
                              'Total',
                              '${semua.length}',
                              AppTheme.marun,
                              LucideIcons.users,
                            ),
                            const SizedBox(width: 6),
                            _ringkas(
                              'Siap tampil',
                              '$aktif',
                              const Color(0xFF2E7D32),
                              LucideIcons.circleCheck,
                            ),
                            const SizedBox(width: 6),
                            _ringkas(
                              'Cuti/rehat',
                              '${semua.length - aktif}',
                              AppTheme.emas,
                              LucideIcons.coffee,
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: _searchCtrl,
                          decoration: InputDecoration(
                            prefixIcon: const Icon(LucideIcons.search, size: 18),
                            hintText: 'Cari nama, gelar, angkatan, kampus...',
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
                              for (final f in [
                                'Semua',
                                'Siap tampil',
                                'Cuti',
                                ...namaPeran,
                              ])
                                Padding(
                                  padding: const EdgeInsets.only(right: 6),
                                  child: ChoiceChip(
                                    label: Text(f),
                                    selected: _filter == f,
                                    onSelected: (_) =>
                                        setState(() => _filter = f),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        if (daftar.isEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 36),
                            child: EmptyState(
                              icon: LucideIcons.users,
                              judul: 'Tidak ada anggota',
                              pesan:
                                  'Coba ubah pencarian atau tambahkan anggota baru.',
                              aksiLabel: _cari.isEmpty && _filter == 'Semua'
                                  ? 'Tambah Anggota'
                                  : null,
                              onAksi: _cari.isEmpty && _filter == 'Semua'
                                  ? () => Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => const MemberFormScreen(),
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
          ),
        ],
      ),
    );
  }
}
