import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../models/assignment.dart';
import '../models/booking.dart';
import '../models/member.dart';
import '../providers/member_provider.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/error_state.dart';
import '../widgets/icon_badge.dart';
import '../widgets/name_avatar.dart';
import '../widgets/salingka_loading.dart';

class AssignmentScreen extends StatefulWidget {
  final Booking booking;
  const AssignmentScreen({super.key, required this.booking});

  @override
  State<AssignmentScreen> createState() => _AssignmentScreenState();
}

class _AssignmentScreenState extends State<AssignmentScreen> {
  List<DanceLineup> _lineups = [];
  // key: "bookingDanceId|roleId" -> daftar member_id terpilih
  final Map<String, List<int>> _pilihan = {};
  bool _loading = true;
  bool _saving = false;
  String? _error;

  String _key(int bd, int role) => '$bd|$role';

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
      await context.read<MemberProvider>().fetchMembers();
      final res = await ApiService.dio.get(
        '/bookings/${widget.booking.id}/assignments',
      );
      final lineups = (res.data as List)
          .map((e) => DanceLineup.fromJson(e))
          .toList();
      _pilihan.clear();
      for (final l in lineups) {
        for (final n in l.kebutuhan) {
          final terisi = l.assignments
              .where((a) => a.roleId == n.roleId)
              .take(n.jumlah)
              .map((a) => a.memberId)
              .toList();
          _pilihan[_key(l.bookingDanceId, n.roleId)] = terisi;
        }
      }
      if (mounted) {
        setState(() {
          _lineups = lineups;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Gagal memuat susunan pemain.';
          _loading = false;
        });
      }
    }
  }

  // Anggota yang sudah terpakai di peran lain dalam tari yang sama
  Set<int> _terpakaiDiPeranLain(DanceLineup l, int currentRoleId) {
    final s = <int>{};
    for (final n in l.kebutuhan) {
      if (n.roleId == currentRoleId) continue;
      s.addAll(_pilihan[_key(l.bookingDanceId, n.roleId)] ?? []);
    }
    return s;
  }

  void _isiOtomatis(List<Member> members) {
    var added = 0;
    setState(() {
      for (final l in _lineups) {
        final sudahDiTari = <int>{
          for (final n in l.kebutuhan)
            ...(_pilihan[_key(l.bookingDanceId, n.roleId)] ?? []),
        };
        for (final n in l.kebutuhan) {
          final k = _key(l.bookingDanceId, n.roleId);
          final list = List<int>.from(_pilihan[k] ?? []);
          if (list.length >= n.jumlah) continue;

          final kandidat = members.where(
            (m) =>
                m.id != null &&
                m.statusAktif &&
                m.roles.any((r) => r.id == n.roleId) &&
                !sudahDiTari.contains(m.id),
          );
          for (final m in kandidat) {
            if (list.length >= n.jumlah) break;
            list.add(m.id!);
            sudahDiTari.add(m.id!);
            added++;
          }
          _pilihan[k] = list;
        }
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          added > 0
              ? '$added slot pemain berhasil diisi otomatis'
              : 'Semua slot sudah terisi atau kandidat aktif tidak tersedia',
        ),
      ),
    );
  }

  void _kosongkanSemua() {
    setState(() {
      for (final k in _pilihan.keys) {
        _pilihan[k] = [];
      }
    });
  }

  Future<void> _pilihPemainSheet(
    DanceLineup l,
    NeedRole n,
    List<Member> members,
  ) async {
    final k = _key(l.bookingDanceId, n.roleId);
    final temp = List<int>.from(_pilihan[k] ?? []);
    final terpakaiLain = _terpakaiDiPeranLain(l, n.roleId);
    final kandidat = members
        .where(
          (m) =>
              m.id != null &&
              (m.statusAktif || temp.contains(m.id)) &&
              m.roles.any((r) => r.id == n.roleId),
        )
        .toList();

    final searchCtrl = TextEditingController();
    String cari = '';

    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) {
          final dark = AppTheme.isDark(ctx);
          final q = cari.trim().toLowerCase();
          final hasil = kandidat
              .where((m) => q.isEmpty || m.nama.toLowerCase().contains(q))
              .toList();

          return DraggableScrollableSheet(
            expand: false,
            initialChildSize: 0.72,
            minChildSize: 0.45,
            maxChildSize: 0.92,
            builder: (_, scrollCtrl) => Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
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
                              'Pilih ${n.namaPeran}',
                              style: Theme.of(ctx).textTheme.titleLarge,
                            ),
                            Text(
                              '${l.namaTari} • Terpilih ${temp.length} dari ${n.jumlah} slot',
                              style: Theme.of(ctx).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      if (temp.isNotEmpty)
                        TextButton(
                          onPressed: () => setS(() => temp.clear()),
                          child: const Text('Kosongkan'),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: searchCtrl,
                    decoration: InputDecoration(
                      prefixIcon: const Icon(LucideIcons.search, size: 18),
                      hintText: 'Cari nama ${n.namaPeran.toLowerCase()}...',
                      suffixIcon: cari.isNotEmpty
                          ? IconButton(
                              icon: const Icon(LucideIcons.x, size: 18),
                              onPressed: () {
                                searchCtrl.clear();
                                setS(() => cari = '');
                              },
                            )
                          : null,
                    ),
                    onChanged: (v) => setS(() => cari = v),
                  ),
                  const SizedBox(height: 10),
                  Expanded(
                    child: hasil.isEmpty
                        ? Center(
                            child: Text(
                              kandidat.isEmpty
                                  ? 'Belum ada anggota aktif dengan peran ${n.namaPeran}.'
                                  : 'Tidak ada anggota yang cocok.',
                              textAlign: TextAlign.center,
                              style: Theme.of(ctx).textTheme.bodySmall,
                            ),
                          )
                        : ListView.builder(
                            controller: scrollCtrl,
                            itemCount: hasil.length,
                            itemBuilder: (_, i) {
                              final m = hasil[i];
                              final id = m.id!;
                              final checked = temp.contains(id);
                              final bentrokPeran = terpakaiLain.contains(id);
                              final penuh = !checked && temp.length >= n.jumlah;
                              final disabled = bentrokPeran || penuh;

                              final sub = [
                                if (bentrokPeran) 'Sudah di peran lain',
                                if (!bentrokPeran && m.tahunMasuk != null)
                                  'Angkatan ${m.tahunMasuk}',
                                if (!bentrokPeran && m.kampus != null)
                                  m.kampus!,
                              ].join(' • ');

                              return Card(
                                margin: const EdgeInsets.symmetric(vertical: 3),
                                child: CheckboxListTile(
                                  secondary: NameAvatar(m.nama, radius: 19),
                                  title: Text(
                                    m.nama,
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 14,
                                      color: disabled
                                          ? AppTheme.mutedText(ctx)
                                          : null,
                                    ),
                                  ),
                                  subtitle: sub.isNotEmpty
                                      ? Text(
                                          sub,
                                          style: TextStyle(
                                            fontSize: 11.5,
                                            color: bentrokPeran
                                                ? Colors.orange.shade700
                                                : AppTheme.mutedText(ctx),
                                          ),
                                        )
                                      : null,
                                  value: checked,
                                  activeColor: dark
                                      ? AppTheme.emas
                                      : AppTheme.marun,
                                  onChanged: disabled
                                      ? null
                                      : (v) {
                                          setS(() {
                                            if (v == true) {
                                              if (temp.length < n.jumlah) {
                                                temp.add(id);
                                              }
                                            } else {
                                              temp.remove(id);
                                            }
                                          });
                                        },
                                ),
                              );
                            },
                          ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      onPressed: () => Navigator.pop(ctx, true),
                      icon: const Icon(LucideIcons.check, size: 18),
                      label: Text(
                        'Terapkan (${temp.length}/${n.jumlah})',
                        style: const TextStyle(fontWeight: FontWeight.w700),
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

    searchCtrl.dispose();
    if (ok == true && mounted) {
      setState(() => _pilihan[k] = temp);
    }
  }

  Future<void> _simpan() async {
    if (_saving) return;
    setState(() => _saving = true);

    final items = _lineups.map((l) {
      final list = <Map<String, int>>[];
      for (final n in l.kebutuhan) {
        final chosen = _pilihan[_key(l.bookingDanceId, n.roleId)] ?? [];
        for (final memberId in chosen.take(n.jumlah)) {
          list.add({'member_id': memberId, 'role_id': n.roleId});
        }
      }
      return {'booking_dance_id': l.bookingDanceId, 'assignments': list};
    }).toList();

    try {
      final res = await ApiService.dio.put(
        '/bookings/${widget.booking.id}/assignments',
        data: {'items': items},
      );
      final bentrok = (res.data['bentrok'] as List? ?? []).cast<String>();
      if (!mounted) return;
      Navigator.pop(context);
      if (bentrok.isNotEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Tersimpan. Peringatan: ${bentrok.join(', ')} juga bertugas di acara lain pada tanggal ini.',
            ),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Susunan pemain berhasil disimpan')),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal menyimpan susunan pemain')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final members = context.watch<MemberProvider>().members;
    final byId = {
      for (final m in members)
        if (m.id != null) m.id!: m,
    };

    var totalSlot = 0;
    var totalTerisi = 0;
    for (final l in _lineups) {
      for (final n in l.kebutuhan) {
        totalSlot += n.jumlah;
        totalTerisi +=
            (_pilihan[_key(l.bookingDanceId, n.roleId)]?.length ?? 0).clamp(
              0,
              n.jumlah,
            );
      }
    }
    final progres = totalSlot > 0 ? totalTerisi / totalSlot : 0.0;
    final dark = AppTheme.isDark(context);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Pemain - ${widget.booking.jenisAcara}'),
            Text(
              widget.booking.client?.nama ?? widget.booking.tanggal,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
      body: _loading
          ? const SalingkaLoading(pesan: 'Memuat susunan pemain...')
          : _error != null
          ? ErrorState(pesan: _error!, onRetry: _load)
          : _lineups.isEmpty
          ? const EmptyState(
              icon: Icons.theater_comedy,
              judul: 'Belum ada tari dipilih',
              pesan:
                  'Ubah booking dan pilih repertoar tari terlebih dahulu untuk mengatur pemain.',
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const IconBadge(
                              LucideIcons.users,
                              color: AppTheme.marun,
                              size: 38,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Kesiapan Susunan Pemain',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 14.5,
                                    ),
                                  ),
                                  Text(
                                    '$totalTerisi dari $totalSlot slot terisi',
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color:
                                    (totalSlot > 0 && totalTerisi == totalSlot
                                            ? const Color(0xFF2E7D32)
                                            : AppTheme.emas)
                                        .withValues(alpha: dark ? 0.24 : 0.16),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Text(
                                '${(progres * 100).round()}%',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color:
                                      totalSlot > 0 && totalTerisi == totalSlot
                                      ? const Color(0xFF2E7D32)
                                      : (dark
                                            ? AppTheme.emasTerang
                                            : const Color(0xFF8C6D10)),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: progres,
                            minHeight: 7,
                            color: totalSlot > 0 && totalTerisi == totalSlot
                                ? const Color(0xFF2E7D32)
                                : AppTheme.marun,
                            backgroundColor: AppTheme.marun.withValues(
                              alpha: 0.14,
                            ),
                          ),
                        ),
                        if (totalSlot > 0) ...[
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () => _isiOtomatis(members),
                                  icon: const Icon(
                                    LucideIcons.wandSparkles,
                                    size: 15,
                                  ),
                                  label: const Text('Isi Otomatis'),
                                ),
                              ),
                              if (totalTerisi > 0) ...[
                                const SizedBox(width: 8),
                                OutlinedButton.icon(
                                  onPressed: _kosongkanSemua,
                                  icon: const Icon(
                                    LucideIcons.rotateCcw,
                                    size: 15,
                                  ),
                                  label: const Text('Reset'),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ).animate().fadeIn(duration: 240.ms),
                const SizedBox(height: 6),
                for (var idx = 0; idx < _lineups.length; idx++)
                  _kartuTari(_lineups[idx], members, byId, idx),
              ],
            ),
      bottomNavigationBar: _lineups.isEmpty || _loading || _error != null
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: _saving ? null : _simpan,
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
                    _saving ? 'Menyimpan...' : 'Simpan Susunan Pemain',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ),
    );
  }

  Widget _kartuTari(
    DanceLineup l,
    List<Member> members,
    Map<int, Member> byId,
    int index,
  ) {
    final dark = AppTheme.isDark(context);
    final butuh = l.kebutuhan.fold<int>(0, (s, n) => s + n.jumlah);
    final terisi = l.kebutuhan.fold<int>(
      0,
      (s, n) =>
          s +
          (_pilihan[_key(l.bookingDanceId, n.roleId)]?.length ?? 0).clamp(
            0,
            n.jumlah,
          ),
    );
    final lengkap = butuh > 0 && terisi == butuh;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const IconBadge(Icons.festival, color: AppTheme.marun, size: 36),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    l.namaTari,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: (lengkap ? const Color(0xFF2E7D32) : AppTheme.emas)
                        .withValues(alpha: dark ? 0.24 : 0.14),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    '$terisi / $butuh terisi',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: lengkap
                          ? (dark
                                ? const Color(0xFF81C784)
                                : const Color(0xFF2E7D32))
                          : (dark
                                ? AppTheme.emasTerang
                                : const Color(0xFF8C6D10)),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (l.kebutuhan.isEmpty)
              Text(
                'Kebutuhan pemain tari ini belum diatur di Katalog Repertoar.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            for (final n in l.kebutuhan) ...[
              Builder(
                builder: (_) {
                  final k = _key(l.bookingDanceId, n.roleId);
                  final chosenIds = _pilihan[k] ?? [];
                  final sisa = (n.jumlah - chosenIds.length).clamp(0, n.jumlah);
                  final roleLengkap = chosenIds.length >= n.jumlah;

                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.softSurface(context),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: roleLengkap
                            ? const Color(0xFF2E7D32).withValues(alpha: 0.45)
                            : AppTheme.cardBorder(context),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Row(
                                children: [
                                  Text(
                                    n.namaPeran,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 14,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color:
                                          (roleLengkap
                                                  ? const Color(0xFF2E7D32)
                                                  : AppTheme.marun)
                                              .withValues(
                                                alpha: dark ? 0.25 : 0.1,
                                              ),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      '${chosenIds.length}/${n.jumlah}',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: roleLengkap
                                            ? (dark
                                                  ? const Color(0xFF81C784)
                                                  : const Color(0xFF2E7D32))
                                            : (dark
                                                  ? AppTheme.emasTerang
                                                  : AppTheme.marun),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            FilledButton.tonalIcon(
                              style: FilledButton.styleFrom(
                                visualDensity: VisualDensity.compact,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                              ),
                              onPressed: () =>
                                  _pilihPemainSheet(l, n, members),
                              icon: const Icon(LucideIcons.userPlus, size: 15),
                              label: Text(
                                chosenIds.isEmpty ? 'Pilih' : 'Ubah',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        if (chosenIds.isEmpty)
                          InkWell(
                            borderRadius: BorderRadius.circular(10),
                            onTap: () => _pilihPemainSheet(l, n, members),
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: Theme.of(context).cardTheme.color,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: AppTheme.cardBorder(context),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    LucideIcons.mousePointerClick,
                                    size: 15,
                                    color: AppTheme.mutedText(context),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Ketuk untuk memilih ${n.jumlah} ${n.namaPeran.toLowerCase()} sekaligus',
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                          )
                        else ...[
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              for (final id in chosenIds)
                                InputChip(
                                  avatar: NameAvatar(
                                    byId[id]?.nama ?? '?',
                                    radius: 11,
                                  ),
                                  label: Text(
                                    byId[id]?.nama ?? 'Anggota #$id',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  onDeleted: () => setState(() {
                                    _pilihan[k]?.remove(id);
                                  }),
                                  visualDensity: VisualDensity.compact,
                                ),
                              if (sisa > 0)
                                ActionChip(
                                  avatar: const Icon(
                                    LucideIcons.plus,
                                    size: 14,
                                  ),
                                  label: Text(
                                    '+$sisa lagi',
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                  onPressed: () =>
                                      _pilihPemainSheet(l, n, members),
                                  visualDensity: VisualDensity.compact,
                                ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  );
                },
              ),
            ],
          ],
        ),
      ),
    ).animate().fadeIn(delay: (index * 50).ms, duration: 250.ms);
  }
}
