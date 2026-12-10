import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../providers/theme_provider.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/curved_header.dart';
import '../widgets/icon_badge.dart';
import '../widgets/section_header.dart';
import 'attendance_screen.dart';
import 'client_list_screen.dart';
import 'dance_list_screen.dart';
import 'finance_screen.dart';
import 'lock_screen.dart';
import 'role_list_screen.dart';
import 'template_screen.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  Future<void> _ubahPassword(BuildContext context) async {
    final lama = TextEditingController();
    final baru = TextEditingController();
    final konf = TextEditingController();
    bool obsLama = true;
    bool obsBaru = true;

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
                  'Ubah Password Manager',
                  style: Theme.of(ctx).textTheme.titleLarge,
                ),
                const SizedBox(height: 4),
                Text(
                  'Password melindungi aplikasi agar tidak dibuka sembarang orang.',
                  style: Theme.of(ctx).textTheme.bodySmall,
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: lama,
                  obscureText: obsLama,
                  decoration: InputDecoration(
                    labelText: 'Password saat ini',
                    prefixIcon: const Icon(LucideIcons.lock, size: 18),
                    suffixIcon: IconButton(
                      icon: Icon(
                        obsLama ? LucideIcons.eye : LucideIcons.eyeOff,
                        size: 18,
                      ),
                      onPressed: () => setS(() => obsLama = !obsLama),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: baru,
                  obscureText: obsBaru,
                  decoration: InputDecoration(
                    labelText: 'Password baru (min. 4 karakter)',
                    prefixIcon: const Icon(LucideIcons.keyRound, size: 18),
                    suffixIcon: IconButton(
                      icon: Icon(
                        obsBaru ? LucideIcons.eye : LucideIcons.eyeOff,
                        size: 18,
                      ),
                      onPressed: () => setS(() => obsBaru = !obsBaru),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: konf,
                  obscureText: obsBaru,
                  decoration: const InputDecoration(
                    labelText: 'Konfirmasi password baru',
                    prefixIcon: Icon(LucideIcons.shieldCheck, size: 18),
                  ),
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
                    label: const Text('Simpan Password'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (ok != true) return;
    if (baru.text.length < 4 || baru.text != konf.text) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Password baru minimal 4 karakter dan harus sama dengan konfirmasi',
            ),
          ),
        );
      }
      return;
    }

    try {
      await ApiService.dio.put(
        '/auth/password',
        data: {
          'current_password': lama.text,
          'new_password': baru.text,
          'new_password_confirmation': konf.text,
        },
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Password aplikasi berhasil diubah')),
        );
      }
    } on DioException catch (e) {
      final msg =
          e.response?.data?['message']?.toString() ??
          'Gagal mengubah password';
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(msg)));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProv = context.watch<ThemeProvider>();

    Widget item(
      IconData ikon,
      Color warna,
      String judul,
      String sub,
      VoidCallback onTap,
      int idx,
    ) {
      return Card(
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 8,
          ),
          leading: IconBadge(ikon, color: warna),
          title: Text(
            judul,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
              letterSpacing: 0.25,
            ),
          ),
          subtitle: Text(sub, style: Theme.of(context).textTheme.bodySmall),
          trailing: Icon(
            LucideIcons.chevronRight,
            color: AppTheme.mutedText(context),
          ),
          onTap: onTap,
        ),
      ).animate().fadeIn(delay: (idx * 45).ms, duration: 260.ms).slideX(
        begin: 0.03,
      );
    }

    Widget pageItem(
      IconData ikon,
      Color warna,
      String judul,
      String sub,
      Widget page,
      int idx,
    ) => item(
      ikon,
      warna,
      judul,
      sub,
      () => Navigator.push(context, MaterialPageRoute(builder: (_) => page)),
      idx,
    );

    return Scaffold(
      body: Column(
        children: [
          const CurvedHeader(
            judul: 'Menu & Pengaturan',
            subjudul: 'Kelola data sanggar, keamanan & tampilan',
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            IconBadge(
                              themeProv.isDark
                                  ? LucideIcons.moonStar
                                  : LucideIcons.sunMedium,
                              color: AppTheme.emas,
                              size: 40,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Tema Tampilan',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 15,
                                    ),
                                  ),
                                  Text(
                                    'Pilih mode terang, gelap, atau ikuti sistem',
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: SegmentedButton<ThemeMode>(
                            segments: const [
                              ButtonSegment(
                                value: ThemeMode.light,
                                icon: Icon(LucideIcons.sun, size: 16),
                                label: Text('Terang'),
                              ),
                              ButtonSegment(
                                value: ThemeMode.dark,
                                icon: Icon(LucideIcons.moon, size: 16),
                                label: Text('Gelap'),
                              ),
                              ButtonSegment(
                                value: ThemeMode.system,
                                icon: Icon(LucideIcons.smartphone, size: 16),
                                label: Text('Sistem'),
                              ),
                            ],
                            selected: {themeProv.mode},
                            onSelectionChanged: (s) =>
                                themeProv.setMode(s.first),
                          ),
                        ),
                      ],
                    ),
                  ),
                ).animate().fadeIn(duration: 240.ms),
                const SectionHeader('Master Data Sanggar'),
                pageItem(
                  Icons.theater_comedy,
                  AppTheme.marun,
                  'Repertoar Tari',
                  'Katalog tari, tarif dasar, dan kebutuhan pemain',
                  const DanceListScreen(),
                  1,
                ),
                pageItem(
                  LucideIcons.badgeCheck,
                  AppTheme.tersier,
                  'Peran',
                  'Penari, talempong, gendang, dan posisi lain',
                  const RoleListScreen(),
                  2,
                ),
                pageItem(
                  LucideIcons.contact,
                  AppTheme.emas,
                  'Daftar Klien',
                  'Kontak pemesan & penyelenggara acara',
                  const ClientListScreen(),
                  3,
                ),
                const SectionHeader('Keuangan & Komunikasi'),
                pageItem(
                  LucideIcons.wallet,
                  AppTheme.emas,
                  'Pembukuan & Kas Sanggar',
                  'Arus kas masuk/keluar, event & bagi hasil honor',
                  const FinanceScreen(),
                  4,
                ),
                pageItem(
                  LucideIcons.squareCheck,
                  const Color(0xFF2E7D32),
                  'Absensi Latihan',
                  'Catat kehadiran dan rekap keaktifan anggota',
                  const AttendanceScreen(),
                  5,
                ),
                pageItem(
                  LucideIcons.megaphone,
                  AppTheme.marun,
                  'Template Pesan',
                  'Atur format pesan broadcast latihan dan event',
                  const TemplateScreen(),
                  6,
                ),
                const SectionHeader('Keamanan Manager'),
                item(
                  LucideIcons.keyRound,
                  AppTheme.tersier,
                  'Ubah Password Aplikasi',
                  'Atur password masuk agar akses tetap aman',
                  () => _ubahPassword(context),
                  7,
                ),
                item(
                  LucideIcons.lock,
                  AppTheme.marun,
                  'Kunci Aplikasi Sekarang',
                  'Kunci layar sebelum ponsel dipinjamkan',
                  () => Navigator.of(context).pushReplacement(
                    MaterialPageRoute(builder: (_) => const LockScreen()),
                  ),
                  8,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
