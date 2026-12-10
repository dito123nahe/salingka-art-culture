import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/error_state.dart';
import '../widgets/icon_badge.dart';
import '../widgets/shimmer_loading.dart';

class TemplateScreen extends StatefulWidget {
  const TemplateScreen({super.key});

  @override
  State<TemplateScreen> createState() => _TemplateScreenState();
}

class _TemplateScreenState extends State<TemplateScreen> {
  final _latihan = TextEditingController();
  final _event = TextEditingController();
  bool _loading = true;
  String? _error;
  String? _savingKode;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _latihan.dispose();
    _event.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final res = await ApiService.dio.get('/templates');
      _latihan.text = '${res.data['latihan'] ?? ''}';
      _event.text = '${res.data['event'] ?? ''}';
    } catch (_) {
      _error = 'Gagal memuat template pesan. Pastikan server berjalan.';
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _simpan(String kode, String isi) async {
    setState(() => _savingKode = kode);
    try {
      await ApiService.dio.put('/templates/$kode', data: {'isi': isi});
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Template tersimpan')));
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Gagal menyimpan')));
      }
    }
    if (mounted) setState(() => _savingKode = null);
  }

  void _sisipToken(TextEditingController c, String token) {
    final sel = c.selection;
    final start = sel.isValid ? sel.start : c.text.length;
    final end = sel.isValid ? sel.end : c.text.length;
    c.value = TextEditingValue(
      text: c.text.replaceRange(start, end, token),
      selection: TextSelection.collapsed(offset: start + token.length),
    );
    setState(() {});
  }

  List<InlineSpan> _gayaWa(String teks, TextStyle dasar) {
    final spans = <InlineSpan>[];
    final re = RegExp(r'\*([^*\n]+)\*|_([^_\n]+)_');
    var idx = 0;
    for (final m in re.allMatches(teks)) {
      if (m.start > idx) {
        spans.add(TextSpan(text: teks.substring(idx, m.start), style: dasar));
      }
      if (m.group(1) != null) {
        spans.add(
          TextSpan(
            text: m.group(1),
            style: dasar.copyWith(fontWeight: FontWeight.w700),
          ),
        );
      } else {
        spans.add(
          TextSpan(
            text: m.group(2),
            style: dasar.copyWith(fontStyle: FontStyle.italic),
          ),
        );
      }
      idx = m.end;
    }
    if (idx < teks.length) {
      spans.add(TextSpan(text: teks.substring(idx), style: dasar));
    }
    return spans;
  }

  String _contohIsi(String kode, String raw) {
    final contoh = kode == 'latihan'
        ? {
            '{hari_tanggal}': 'Sabtu, 05 Desember 2026',
            '{waktu}': '19.00 WIB - selesai',
            '{tempat}': 'Rumah Gadang Gebu Minang',
            '{maps}': 'https://maps.app.goo.gl/salingka',
          }
        : {
            '{acara}': 'Baralek Pernikahan',
            '{klien}': 'Dr. Erman Sutan',
            '{hari_tanggal}': 'Minggu, 13 Desember 2026',
            '{waktu}': '10.00 WIB - selesai',
            '{tempat}': 'Gedung Wanita Surabaya',
            '{maps}': 'https://maps.app.goo.gl/salingka',
            '{tari}': 'Tari Pasambahan, Tari Piring',
          };
    var out = raw;
    contoh.forEach((k, v) => out = out.replaceAll(k, v));
    return out;
  }

  Widget _editor({
    required String judul,
    required String kode,
    required TextEditingController c,
    required List<String> tokens,
  }) {
    final saving = _savingKode == kode;
    final waStyle = GoogleFonts.inter(
      fontSize: 13.5,
      height: 1.45,
      color: const Color(0xFF1B1B1B),
    );
    final previewText = _contohIsi(kode, c.text);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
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
                      LucideIcons.braces,
                      color: AppTheme.emas,
                      size: 34,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Sisipkan Penanda Otomatis',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                          Text(
                            'Ketuk tag di bawah untuk menyisipkan ke teks pesan',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final t in tokens)
                      ActionChip(
                        avatar: const Icon(LucideIcons.plus, size: 13),
                        label: Text(t, style: const TextStyle(fontSize: 11.5)),
                        onPressed: () => _sisipToken(c, t),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ).animate().fadeIn(duration: 240.ms),
        const SizedBox(height: 8),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const IconBadge(
                      LucideIcons.pencilLine,
                      color: AppTheme.marun,
                      size: 34,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'Isi Template $judul',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14.5,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: c,
                  maxLines: 14,
                  minLines: 8,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    hintText: 'Tulis format pesan broadcast...',
                    helperText: 'Gunakan *tebal* atau _miring_ ala WhatsApp',
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    onPressed: saving ? null : () => _simpan(kode, c.text),
                    icon: saving
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(LucideIcons.save, size: 17),
                    label: Text(
                      saving ? 'Menyimpan...' : 'Simpan Template $judul',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ).animate().fadeIn(delay: 60.ms, duration: 240.ms),
        const SizedBox(height: 8),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    IconBadge(
                      LucideIcons.messageCircle,
                      color: Color(0xFF2E7D32),
                      size: 34,
                    ),
                    SizedBox(width: 10),
                    Text(
                      'Pratinjau di WhatsApp',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14.5,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFECE5DD),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: Container(
                      constraints: const BoxConstraints(maxWidth: 340),
                      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                      decoration: const BoxDecoration(
                        color: Color(0xFFDCF8C6),
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(14),
                          topRight: Radius.circular(4),
                          bottomLeft: Radius.circular(14),
                          bottomRight: Radius.circular(14),
                        ),
                      ),
                      child: RichText(
                        text: TextSpan(
                          children: _gayaWa(
                            previewText.isEmpty
                                ? 'Pratinjau pesan akan tampil di sini...'
                                : previewText,
                            waStyle,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ).animate().fadeIn(delay: 120.ms, duration: 240.ms),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Template Pesan'),
              Text(
                'Format pesan broadcast WhatsApp otomatis',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
          bottom: const TabBar(
            tabs: [
              Tab(
                icon: Icon(LucideIcons.calendarCheck, size: 17),
                text: 'Latihan',
              ),
              Tab(
                icon: Icon(LucideIcons.sparkles, size: 17),
                text: 'Event',
              ),
            ],
          ),
        ),
        body: _loading
            ? const ListShimmer(count: 3, itemHeight: 150)
            : _error != null
            ? ErrorState(pesan: _error!, onRetry: _load)
            : TabBarView(
                children: [
                  _editor(
                    judul: 'Latihan',
                    kode: 'latihan',
                    c: _latihan,
                    tokens: const [
                      '{hari_tanggal}',
                      '{waktu}',
                      '{tempat}',
                      '{maps}',
                    ],
                  ),
                  _editor(
                    judul: 'Event',
                    kode: 'event',
                    c: _event,
                    tokens: const [
                      '{acara}',
                      '{klien}',
                      '{hari_tanggal}',
                      '{waktu}',
                      '{tempat}',
                      '{maps}',
                      '{tari}',
                    ],
                  ),
                ],
              ),
      ),
    );
  }
}
