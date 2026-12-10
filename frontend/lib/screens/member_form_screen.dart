import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/member.dart';
import '../providers/member_provider.dart';
import '../providers/role_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/name_avatar.dart';

class MemberFormScreen extends StatefulWidget {
  final Member? member;
  const MemberFormScreen({super.key, this.member});

  @override
  State<MemberFormScreen> createState() => _MemberFormScreenState();
}

class _MemberFormScreenState extends State<MemberFormScreen> {
  static const _kampus = [
    'ITS Surabaya',
    'UNAIR',
    'UNESA',
    'UPN Veteran Jatim',
    'UINSA',
    'Universitas Ciputra',
    'Lainnya',
  ];
  static const _bank = [
    'Bank Nagari (Sumbar)',
    'BRI',
    'BCA',
    'Mandiri',
    'BNI',
    'BSI',
    'Lainnya',
  ];
  static const _urutKategori = ['Penari', 'Musisi', 'Produksi', 'Lainnya'];

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nama, _gelar, _wa, _ket, _rek, _atasNama;
  String? _kampusV;
  String? _bankV;
  int? _tahun;
  late bool _aktif;
  late Set<int> _roleIds;

  @override
  void initState() {
    super.initState();
    final m = widget.member;
    _nama = TextEditingController(text: m?.nama ?? '');
    _gelar = TextEditingController(text: m?.gelarAdat ?? '');
    var wa = (m?.noHp ?? '').replaceAll(RegExp(r'[^0-9]'), '');
    if (wa.startsWith('62')) wa = wa.substring(2);
    if (wa.startsWith('0')) wa = wa.substring(1);
    _wa = TextEditingController(text: wa);
    _ket = TextEditingController(text: m?.statusKeterangan ?? '');
    _rek = TextEditingController(text: m?.noRekening ?? '');
    _atasNama = TextEditingController(text: m?.atasNama ?? '');
    _kampusV = m?.kampus;
    _bankV = m?.bank;
    _tahun = m?.tahunMasuk ?? DateTime.now().year;
    _aktif = m?.statusAktif ?? true;
    _roleIds = (m?.roles ?? []).map((r) => r.id!).toSet();
    Future.microtask(() {
      if (mounted) context.read<RoleProvider>().fetchRoles();
    });
  }

  @override
  void dispose() {
    _nama.dispose();
    _gelar.dispose();
    _wa.dispose();
    _ket.dispose();
    _rek.dispose();
    _atasNama.dispose();
    super.dispose();
  }

  String? _n(TextEditingController c) =>
      c.text.trim().isEmpty ? null : c.text.trim();

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    var wa = _wa.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (wa.startsWith('0')) wa = wa.substring(1);
    if (wa.startsWith('62')) wa = wa.substring(2);

    final roles = context
        .read<RoleProvider>()
        .roles
        .where((r) => _roleIds.contains(r.id))
        .toList();
    final m = Member(
      id: widget.member?.id,
      nama: _nama.text.trim(),
      gelarAdat: _n(_gelar),
      noHp: wa.isEmpty ? null : '62$wa',
      kampus: _kampusV,
      tahunMasuk: _tahun,
      statusAktif: _aktif,
      statusKeterangan: _aktif ? null : _n(_ket),
      bank: _bankV,
      noRekening: _n(_rek),
      atasNama: _n(_atasNama),
      roles: roles,
    );
    final p = context.read<MemberProvider>();
    final nav = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      if (widget.member == null) {
        await p.addMember(m);
      } else {
        await p.updateMember(m);
      }
      nav.pop();
    } catch (e) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Gagal menyimpan data')),
      );
    }
  }

  Widget _kartu(IconData ikon, String judul, List<Widget> isi, {String? tag}) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(ikon, color: AppTheme.marun, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    judul,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (tag != null)
                  Text(
                    tag,
                    style: const TextStyle(fontSize: 11, color: AppTheme.marun),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            ...isi,
          ],
        ),
      ),
    );
  }

  static const _gap = SizedBox(height: 14);

  List<String> _opsi(List<String> dasar, String? nilai) =>
      (nilai != null && !dasar.contains(nilai)) ? [...dasar, nilai] : dasar;

  @override
  Widget build(BuildContext context) {
    final roles = context.watch<RoleProvider>().roles;
    final grup = <String, List>{};
    for (final r in roles) {
      grup.putIfAbsent(r.kategori, () => []).add(r);
    }
    final kategoriAda = [
      ..._urutKategori.where(grup.containsKey),
      ...grup.keys.where((k) => !_urutKategori.contains(k)),
    ];
    final tahunNow = DateTime.now().year;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.member == null ? 'Tambah Anggota' : 'Ubah Anggota'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    NameAvatar(
                      _nama.text.trim().isEmpty ? '?' : _nama.text,
                      radius: 44,
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Foto profil',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const Text(
                      'Unggah foto akan tersedia di versi berikutnya.',
                      style: TextStyle(fontSize: 12),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
            _kartu(Icons.badge_outlined, 'Identitas & Kontak', [
              TextFormField(
                controller: _nama,
                decoration: const InputDecoration(
                  labelText: 'Nama lengkap *',
                  hintText: 'Contoh: Sarah Putri Maharani',
                ),
                onChanged: (_) => setState(() {}),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Nama wajib diisi' : null,
              ),
              _gap,
              TextFormField(
                controller: _gelar,
                decoration: const InputDecoration(
                  labelText: 'Gelar adat / sapaan akrab',
                  hintText: 'Contoh: Uni Sarah / Uda Ilham',
                ),
              ),
              _gap,
              TextFormField(
                controller: _wa,
                decoration: const InputDecoration(
                  labelText: 'Nomor WhatsApp aktif *',
                  prefixText: '+62  ',
                  hintText: '812-3456-7890',
                ),
                keyboardType: TextInputType.phone,
                validator: (v) {
                  final s = (v ?? '').replaceAll(RegExp(r'[^0-9]'), '');
                  return s.length < 8 ? 'Nomor WhatsApp wajib diisi' : null;
                },
              ),
              _gap,
              DropdownButtonFormField<String>(
                initialValue: _kampusV,
                decoration: const InputDecoration(
                  labelText: 'Kampus Surabaya / asal',
                ),
                items: _opsi(_kampus, _kampusV)
                    .map((k) => DropdownMenuItem(value: k, child: Text(k)))
                    .toList(),
                onChanged: (v) => setState(() => _kampusV = v),
              ),
              _gap,
              DropdownButtonFormField<int>(
                initialValue: _tahun,
                decoration: const InputDecoration(
                  labelText: 'Tahun masuk sanggar',
                ),
                items: [
                  for (var y = tahunNow; y >= 2012; y--)
                    DropdownMenuItem(value: y, child: Text('$y')),
                ],
                onChanged: (v) => setState(() => _tahun = v),
              ),
            ]),
            _kartu(Icons.toggle_on_outlined, 'Status Keaktifan Personil', [
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Aktif & siap tampil'),
                value: _aktif,
                onChanged: (v) => setState(() => _aktif = v),
              ),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF3E0),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Text(
                  'Bila dinonaktifkan, personil tidak akan muncul di '
                  'rekomendasi formasi pada Atur Pemain.',
                  style: TextStyle(fontSize: 12),
                ),
              ),
              if (!_aktif) ...[
                _gap,
                TextFormField(
                  controller: _ket,
                  decoration: const InputDecoration(
                    labelText: 'Keterangan (mis. Cuti skripsi)',
                  ),
                ),
              ],
            ]),
            _kartu(Icons.palette_outlined, 'Keahlian & Peran Pentas', [
              if (roles.isEmpty)
                const Text('Belum ada peran. Tambahkan di menu Lainnya.'),
              for (final k in kategoriAda) ...[
                Padding(
                  padding: const EdgeInsets.only(top: 6, bottom: 2),
                  child: Text(
                    'Kategori $k',
                    style: const TextStyle(
                      color: AppTheme.marun,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                ),
                for (final r in grup[k]!)
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.trailing,
                    title: Text(r.namaPeran),
                    value: _roleIds.contains(r.id),
                    onChanged: (v) => setState(() {
                      if (v == true) {
                        _roleIds.add(r.id!);
                      } else {
                        _roleIds.remove(r.id);
                      }
                    }),
                  ),
              ],
            ], tag: 'Pilih multi peran'),
            _kartu(
              Icons.account_balance_wallet_outlined,
              'Rekening Honor Pentas',
              [
                DropdownButtonFormField<String>(
                  initialValue: _bankV,
                  decoration: const InputDecoration(labelText: 'Bank penyalur'),
                  items: _opsi(_bank, _bankV)
                      .map((k) => DropdownMenuItem(value: k, child: Text(k)))
                      .toList(),
                  onChanged: (v) => setState(() => _bankV = v),
                ),
                _gap,
                TextFormField(
                  controller: _rek,
                  decoration: const InputDecoration(
                    labelText: 'Nomor rekening',
                    hintText: 'Misal: 2100.0210.38491.1',
                  ),
                  keyboardType: TextInputType.number,
                ),
                _gap,
                TextFormField(
                  controller: _atasNama,
                  decoration: const InputDecoration(
                    labelText: 'Atas nama pemilik (sesuai buku tabungan)',
                  ),
                ),
              ],
              tag: 'Dipakai untuk honor',
            ),
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.person_add),
              label: const Text('Simpan Anggota Baru'),
            ),
            TextButton.icon(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.close),
              label: const Text('Batal'),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
