import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../models/client.dart';
import '../providers/client_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/name_avatar.dart';

class ClientFormScreen extends StatefulWidget {
  final Client? client;
  const ClientFormScreen({super.key, this.client});

  @override
  State<ClientFormScreen> createState() => _ClientFormScreenState();
}

class _ClientFormScreenState extends State<ClientFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nama;
  late TextEditingController _noWa;
  String _sumber = 'WhatsApp';
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _nama = TextEditingController(text: widget.client?.nama ?? '');
    _noWa = TextEditingController(text: widget.client?.noWa ?? '');
    _sumber = widget.client?.sumber ?? 'WhatsApp';
  }

  @override
  void dispose() {
    _nama.dispose();
    _noWa.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final c = Client(
      id: widget.client?.id,
      nama: _nama.text.trim(),
      noWa: _noWa.text.trim().isEmpty ? null : _noWa.text.trim(),
      sumber: _sumber,
    );
    final p = context.read<ClientProvider>();
    try {
      if (widget.client == null) {
        await p.addClient(c);
      } else {
        await p.updateClient(c);
      }
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Gagal menyimpan klien')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.client != null;
    final previewNama = _nama.text.trim().isEmpty ? 'Klien Baru' : _nama.text;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(isEdit ? 'Ubah Klien' : 'Tambah Klien'),
            Text(
              isEdit
                  ? 'Perbarui data kontak pemesan'
                  : 'Simpan kontak pemesan untuk booking cepat',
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
                child: Row(
                  children: [
                    NameAvatar(previewNama, radius: 28),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            previewNama,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${_noWa.text.trim().isEmpty ? 'No. WA belum diisi' : _noWa.text.trim()} • $_sumber',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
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
                    TextFormField(
                      controller: _nama,
                      onChanged: (_) => setState(() {}),
                      decoration: const InputDecoration(
                        labelText: 'Nama pemesan',
                        hintText: 'Contoh: Ibu Dewi / Dr. Erman Sutan',
                        prefixIcon: Icon(LucideIcons.user, size: 18),
                      ),
                      validator: (v) => v == null || v.trim().isEmpty
                          ? 'Nama wajib diisi'
                          : null,
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _noWa,
                      onChanged: (_) => setState(() {}),
                      decoration: const InputDecoration(
                        labelText: 'No. WhatsApp',
                        helperText: 'Format: 6281234567890 (tanpa + dan 0)',
                        prefixIcon: Icon(LucideIcons.phone, size: 18),
                      ),
                      keyboardType: TextInputType.phone,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Sumber Pesanan',
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: SegmentedButton<String>(
                        segments: const [
                          ButtonSegment(
                            value: 'WhatsApp',
                            icon: Icon(LucideIcons.messageCircle, size: 16),
                            label: Text('WhatsApp'),
                          ),
                          ButtonSegment(
                            value: 'Instagram',
                            icon: Icon(LucideIcons.camera, size: 16),
                            label: Text('Instagram'),
                          ),
                        ],
                        selected: {_sumber},
                        onSelectionChanged: (s) =>
                            setState(() => _sumber = s.first),
                      ),
                    ),
                  ],
                ),
              ),
            ).animate().fadeIn(delay: 60.ms, duration: 240.ms),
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
                      : (isEdit ? 'Simpan Perubahan' : 'Simpan Klien'),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Center(
              child: Text(
                'Nomor WhatsApp yang valid memudahkan pengiriman konfirmasi pesanan.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppTheme.mutedText(context),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
