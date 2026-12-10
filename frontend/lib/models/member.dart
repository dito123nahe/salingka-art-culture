import 'role.dart';

class Member {
  final int? id;
  final String nama;
  final String? gelarAdat;
  final String? noHp;
  final String? kampus;
  final int? tahunMasuk;
  final bool statusAktif;
  final String? statusKeterangan;
  final String? bank;
  final String? noRekening;
  final String? atasNama;
  final List<Role> roles;

  Member({
    this.id,
    required this.nama,
    this.gelarAdat,
    this.noHp,
    this.kampus,
    this.tahunMasuk,
    this.statusAktif = true,
    this.statusKeterangan,
    this.bank,
    this.noRekening,
    this.atasNama,
    this.roles = const [],
  });

  factory Member.fromJson(Map<String, dynamic> json) => Member(
    id: json['id'],
    nama: '${json['nama'] ?? ''}',
    gelarAdat: json['gelar_adat'],
    noHp: json['no_hp'],
    kampus: json['kampus'],
    tahunMasuk: json['tahun_masuk'],
    statusAktif: json['status_aktif'] == true || json['status_aktif'] == 1,
    statusKeterangan: json['status_keterangan'],
    bank: json['bank'],
    noRekening: json['no_rekening'],
    atasNama: json['atas_nama'],
    roles: (json['roles'] as List? ?? []).map((e) => Role.fromJson(e)).toList(),
  );

  Map<String, dynamic> toJson() => {
    'nama': nama,
    'gelar_adat': gelarAdat,
    'no_hp': noHp,
    'kampus': kampus,
    'tahun_masuk': tahunMasuk,
    'status_aktif': statusAktif,
    'status_keterangan': statusKeterangan,
    'bank': bank,
    'no_rekening': noRekening,
    'atas_nama': atasNama,
    'role_ids': roles.map((r) => r.id).toList(),
  };
}
