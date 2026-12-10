class Role {
  final int? id;
  final String namaPeran;
  final String kategori;

  Role({this.id, required this.namaPeran, this.kategori = 'Lainnya'});

  factory Role.fromJson(Map<String, dynamic> json) => Role(
    id: json['id'],
    namaPeran: '${json['nama_peran'] ?? ''}',
    kategori: json['kategori'] ?? 'Lainnya',
  );

  Map<String, dynamic> toJson() => {
    'nama_peran': namaPeran,
    'kategori': kategori,
  };
}
