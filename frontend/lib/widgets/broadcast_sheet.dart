import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

import '../theme/app_theme.dart';

Future<void> tampilBroadcast(BuildContext context, String judul, String pesan) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: Theme.of(context).scaffoldBackgroundColor,
    builder: (_) => _BroadcastSheet(judul: judul, pesan: pesan),
  );
}

class _BroadcastSheet extends StatefulWidget {
  final String judul;
  final String pesan;
  const _BroadcastSheet({required this.judul, required this.pesan});

  @override
  State<_BroadcastSheet> createState() => _BroadcastSheetState();
}

class _BroadcastSheetState extends State<_BroadcastSheet> {
  late final TextEditingController _c;
  bool _edit = false;

  static const _emoji = [
    '🌷',
    '💃',
    '🎶',
    '🥁',
    '📅',
    '⏰',
    '📍',
    '✨',
    '🔥',
    '🤗',
    '💗',
    '🌸',
    '🙏',
    '🎭',
    '📢',
    '👏',
  ];

  @override
  void initState() {
    super.initState();
    _c = TextEditingController(text: widget.pesan);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _sisipEmoji(String e) {
    final sel = _c.selection;
    final pos = sel.isValid ? sel.start : _c.text.length;
    final akhir = sel.isValid ? sel.end : _c.text.length;
    _c.value = TextEditingValue(
      text: _c.text.replaceRange(pos, akhir, e),
      selection: TextSelection.collapsed(offset: pos + e.length),
    );
    setState(() {});
  }

  void _bungkus(String tanda) {
    final sel = _c.selection;
    if (!sel.isValid || sel.isCollapsed) return;
    final teks = _c.text.substring(sel.start, sel.end);
    _c.value = TextEditingValue(
      text: _c.text.replaceRange(sel.start, sel.end, '$tanda$teks$tanda'),
      selection: TextSelection.collapsed(
        offset: sel.start + teks.length + tanda.length * 2,
      ),
    );
    setState(() {});
  }

  // Ubah *tebal* dan _miring_ menjadi gaya teks seperti di WhatsApp
  List<InlineSpan> _gaya(String teks, TextStyle dasar) {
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

  Widget _pratinjau() {
    final dasar = GoogleFonts.inter(
      fontSize: 14,
      height: 1.45,
      color: const Color(0xFF1B1B1B),
    );
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFECE5DD),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Align(
        alignment: Alignment.centerRight,
        child: Container(
          constraints: const BoxConstraints(maxWidth: 340),
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
          decoration: const BoxDecoration(
            color: Color(0xFFDCF8C6),
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(14),
              topRight: Radius.circular(4),
              bottomLeft: Radius.circular(14),
              bottomRight: Radius.circular(14),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: Text.rich(TextSpan(children: _gaya(_c.text, dasar))),
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Pratinjau',
                    style: GoogleFonts.inter(
                      fontSize: 10,
                      color: Colors.black45,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(
                    Icons.done_all,
                    size: 14,
                    color: Color(0xFF34B7F1),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tinggi = MediaQuery.of(context).size.height * 0.45;
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 16,
        right: 16,
        top: 4,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.campaign, color: AppTheme.marun),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  widget.judul,
                  style: GoogleFonts.epilogue(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.marun,
                  ),
                ),
              ),
              SegmentedButton<bool>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(value: false, label: Text('Pratinjau')),
                  ButtonSegment(value: true, label: Text('Edit')),
                ],
                selected: {_edit},
                onSelectionChanged: (s) => setState(() => _edit = s.first),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: tinggi,
            child: _edit
                ? TextField(
                    controller: _c,
                    maxLines: null,
                    expands: true,
                    textAlignVertical: TextAlignVertical.top,
                    onChanged: (_) => setState(() {}),
                    style: GoogleFonts.inter(fontSize: 14, height: 1.4),
                  )
                : SingleChildScrollView(child: _pratinjau()),
          ),
          if (_edit) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                OutlinedButton(
                  onPressed: () => _bungkus('*'),
                  child: const Text(
                    'Tebal',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                const SizedBox(width: 8),
                OutlinedButton(
                  onPressed: () => _bungkus('_'),
                  child: const Text(
                    'Miring',
                    style: TextStyle(fontStyle: FontStyle.italic),
                  ),
                ),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'Blok teks lalu tekan tombol',
                    style: TextStyle(fontSize: 11),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  for (final e in _emoji)
                    InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: () => _sisipEmoji(e),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Center(
                          child: Text(e, style: const TextStyle(fontSize: 24)),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.copy),
                  label: const Text('Salin'),
                  onPressed: () async {
                    await Clipboard.setData(ClipboardData(text: _c.text));
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Tersalin, tempel ke grup WhatsApp'),
                        ),
                      );
                    }
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FilledButton.icon(
                  icon: const Icon(Icons.send),
                  label: const Text('WhatsApp'),
                  onPressed: () => launchUrl(
                    Uri.parse(
                      'https://wa.me/?text=${Uri.encodeComponent(_c.text)}',
                    ),
                    mode: LaunchMode.externalApplication,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
