import 'catatan.dart';

enum JenisAktivitas { catatPiutang, catatUtang, terimaPembayaran, bayarUtang }

class Aktivitas {
  const Aktivitas({
    required this.id,
    required this.jenis,
    required this.kontakId,
    required this.namaKontak,
    required this.keterangan,
    required this.jumlah,
    required this.tanggal,
    this.lunas = false,
  });

  final int id;
  final JenisAktivitas jenis;
  final int kontakId;
  final String namaKontak;
  final String keterangan;
  final int jumlah;
  final DateTime tanggal;

  /// Untuk baris catatan: true kalau sisanya sudah 0.
  final bool lunas;

  TipeCatatan get tipe {
    return switch (jenis) {
      JenisAktivitas.catatPiutang ||
      JenisAktivitas.terimaPembayaran => TipeCatatan.piutang,
      JenisAktivitas.catatUtang ||
      JenisAktivitas.bayarUtang => TipeCatatan.utang,
    };
  }
}
