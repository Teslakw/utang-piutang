class Kontak {
  const Kontak({
    required this.id,
    required this.nama,
    this.telepon = '',
    this.favorit = false,
  });

  final int id;
  final String nama;
  final String telepon;
  final bool favorit;

  String get inisial {
    final bagian = nama.trim().split(RegExp(r'\s+'));
    if (bagian.length == 1) {
      return bagian.first.isEmpty ? '?' : bagian.first[0].toUpperCase();
    }
    return (bagian[0][0] + bagian[1][0]).toUpperCase();
  }

  factory Kontak.fromMap(Map<String, Object?> map) {
    return Kontak(
      id: map['id'] as int,
      nama: map['nama'] as String,
      telepon: (map['telepon'] as String?) ?? '',
      favorit: ((map['favorit'] as int?) ?? 0) == 1,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'nama': nama,
      'telepon': telepon,
      'favorit': favorit ? 1 : 0,
    };
  }

  Kontak copyWith({String? nama, String? telepon, bool? favorit}) {
    return Kontak(
      id: id,
      nama: nama ?? this.nama,
      telepon: telepon ?? this.telepon,
      favorit: favorit ?? this.favorit,
    );
  }
}
