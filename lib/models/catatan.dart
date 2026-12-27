import 'kontak.dart';

enum TipeCatatan { piutang, utang }

extension TipeCatatanLabel on TipeCatatan {
  String get label => this == TipeCatatan.piutang ? 'Piutang' : 'Utang';

  String get lawan => this == TipeCatatan.piutang ? 'Utang' : 'Piutang';
}

class Pembayaran {
  const Pembayaran({
    required this.id,
    required this.jumlah,
    required this.tanggal,
    this.keterangan = '',
  });

  final int id;
  final int jumlah;
  final DateTime tanggal;
  final String keterangan;

  factory Pembayaran.fromMap(Map<String, Object?> map) {
    return Pembayaran(
      id: map['id'] as int,
      jumlah: map['jumlah'] as int,
      tanggal: DateTime.parse(map['tanggal'] as String),
      keterangan: (map['keterangan'] as String?) ?? '',
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'jumlah': jumlah,
      'tanggal': tanggal.toIso8601String().split('T').first,
      'keterangan': keterangan,
    };
  }
}

class Catatan {
  const Catatan({
    required this.id,
    required this.kontakId,
    required this.tipe,
    required this.jumlah,
    required this.tanggal,
    this.jatuhTempo,
    this.keterangan = '',
    this.pembayaran = const [],
  });

  final int id;
  final int kontakId;
  final TipeCatatan tipe;
  final int jumlah;
  final DateTime tanggal;
  final DateTime? jatuhTempo;
  final String keterangan;
  final List<Pembayaran> pembayaran;

  int get terbayar =>
      pembayaran.fold(0, (total, bayar) => total + bayar.jumlah);

  int get sisa => jumlah - terbayar;

  bool get lunas => sisa <= 0;

  factory Catatan.fromMap(Map<String, Object?> map) {
    return Catatan(
      id: map['id'] as int,
      kontakId: map['kontak_id'] as int,
      tipe: TipeCatatan.values.byName(map['tipe'] as String),
      jumlah: map['jumlah'] as int,
      tanggal: DateTime.parse(map['tanggal'] as String),
      jatuhTempo: map['jatuh_tempo'] == null
          ? null
          : DateTime.parse(map['jatuh_tempo'] as String),
      keterangan: (map['keterangan'] as String?) ?? '',
      // Riwayat pembayaran ikut disimpan supaya sisa tetap benar
      // setelah aplikasi ditutup dan dibuka lagi.
      pembayaran: ((map['pembayaran'] as List?) ?? const [])
          .map(
            (item) =>
                Pembayaran.fromMap(Map<String, Object?>.from(item as Map)),
          )
          .toList(),
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'kontak_id': kontakId,
      'tipe': tipe.name,
      'jumlah': jumlah,
      'tanggal': tanggal.toIso8601String().split('T').first,
      'jatuh_tempo': jatuhTempo?.toIso8601String().split('T').first,
      'keterangan': keterangan,
      'pembayaran': pembayaran.map((bayar) => bayar.toMap()).toList(),
    };
  }

  /// [hapusJatuhTempo] dipakai saat jatuh tempo sengaja dikosongkan di form ubah.
  Catatan copyWith({
    int? jumlah,
    DateTime? tanggal,
    DateTime? jatuhTempo,
    bool hapusJatuhTempo = false,
    String? keterangan,
    List<Pembayaran>? pembayaran,
  }) {
    return Catatan(
      id: id,
      kontakId: kontakId,
      tipe: tipe,
      jumlah: jumlah ?? this.jumlah,
      tanggal: tanggal ?? this.tanggal,
      jatuhTempo: hapusJatuhTempo ? null : (jatuhTempo ?? this.jatuhTempo),
      keterangan: keterangan ?? this.keterangan,
      pembayaran: pembayaran ?? this.pembayaran,
    );
  }
}

class RingkasanKontak {
  const RingkasanKontak({
    required this.kontak,
    required this.saldo,
    required this.jumlahCatatan,
    required this.jumlahTerlambat,
  });

  final Kontak kontak;
  final int saldo;
  final int jumlahCatatan;
  final int jumlahTerlambat;
}
