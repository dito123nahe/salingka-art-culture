import 'package:flutter/material.dart';

import '../services/api_service.dart';

class TemplateScreen extends StatefulWidget {
  const TemplateScreen({super.key});

  @override
  State<TemplateScreen> createState() => _TemplateScreenState();
}

class _TemplateScreenState extends State<TemplateScreen> {
  final _latihan = TextEditingController();
  final _event = TextEditingController();
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final res = await ApiService.dio.get('/templates');
      _latihan.text = res.data['latihan'];
      _event.text = res.data['event'];
    } catch (_) {}
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _simpan(String kode, String isi) async {
    try {
      await ApiService.dio.put('/templates/$kode', data: {'isi': isi});
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Template tersimpan')));
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Gagal menyimpan')));
      }
    }
  }

  Widget _editor(
    String judul,
    String kode,
    TextEditingController c,
    String hint,
  ) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Penanda: $hint', style: const TextStyle(fontSize: 12)),
        const SizedBox(height: 8),
        TextField(
          controller: c,
          maxLines: 18,
          minLines: 10,
          decoration: const InputDecoration(border: OutlineInputBorder()),
        ),
        const SizedBox(height: 12),
        ElevatedButton(
          onPressed: () => _simpan(kode, c.text),
          child: Text('Simpan $judul'),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Template Pesan'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Latihan'),
              Tab(text: 'Event'),
            ],
          ),
        ),
        body: _loading
            ? const Center(child: CircularProgressIndicator())
            : TabBarView(
                children: [
                  _editor(
                    'latihan',
                    'latihan',
                    _latihan,
                    '{hari_tanggal} {waktu} {tempat} {maps}',
                  ),
                  _editor(
                    'event',
                    'event',
                    _event,
                    '{acara} {klien} {hari_tanggal} {waktu} {tempat} {maps} {tari}',
                  ),
                ],
              ),
      ),
    );
  }
}
