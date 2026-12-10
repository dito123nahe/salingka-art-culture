import 'role.dart';

class DanceRole {
  final Role role;
  final int jumlah;
  DanceRole({required this.role, required this.jumlah});
}

class Dance {
  final int? id;
  final String namaTari;
  final String kategori;
  final int? durasiMenit;
  final double hargaDasar;
  final String? deskripsi;
  final bool statusAktif;
  final List<DanceRole> roles;

  Dance({
    this.id,
    required this.namaTari,
    this.kategori = 'Tradisional',
    this.durasiMenit,
    this.hargaDasar = 0,
    this.deskripsi,
    this.statusAktif = true,
    this.roles = const [],
  });

  factory Dance.fromJson(Map<String, dynamic> json) => Dance(
    id: json['id'],
    namaTari: '${json['nama_tari'] ?? ''}',
    kategori: json['kategori'] ?? 'Tradisional',
    durasiMenit: json['durasi_menit'] == null
        ? null
        : int.tryParse('${json['durasi_menit']}'),
    hargaDasar: double.tryParse('${json['harga_dasar'] ?? 0}') ?? 0,
    deskripsi: json['deskripsi'],
    statusAktif:
        json['status_aktif'] == null ||
        json['status_aktif'] == true ||
        json['status_aktif'] == 1,
    roles: (json['roles'] as List? ?? []).map((e) {
      final pivot = e['pivot'];
      final jumlah = (pivot != null && pivot['jumlah_orang'] != null)
          ? int.tryParse('${pivot['jumlah_orang']}') ?? 1
          : 1;
      return DanceRole(role: Role.fromJson(e), jumlah: jumlah);
    }).toList(),
  );

  Map<String, dynamic> toJson() => {
    'nama_tari': namaTari,
    'kategori': kategori,
    'durasi_menit': durasiMenit,
    'harga_dasar': hargaDasar,
    'deskripsi': deskripsi,
    'status_aktif': statusAktif,
    'roles': roles
        .map((r) => {'role_id': r.role.id, 'jumlah_orang': r.jumlah})
        .toList(),
  };
}
