import '../models/catatan.dart';
import 'format.dart';

class TitikGrafik {
  const TitikGrafik({required this.tanggal, required this.nilai});

  final DateTime tanggal;
  final int nilai;
}

/// Saldo berjalan dihitung dari catatan dan pembayaran yang benar-benar ada.
List<TitikGrafik> seriSaldoKontak({
  required List<Catatan> catatan,
  required DateTime mulai,
  required DateTime sampai,
}) {
  final perubahan = <DateTime, int>{};

  for (final item in catatan) {
    final tanda = item.tipe == TipeCatatan.piutang ? 1 : -1;
    final tanggalCatatan = tanpaJam(item.tanggal);
    perubahan[tanggalCatatan] =
        (perubahan[tanggalCatatan] ?? 0) + tanda * item.jumlah;

    for (final bayar in item.pembayaran) {
      final tanggalBayar = tanpaJam(bayar.tanggal);
      perubahan[tanggalBayar] =
          (perubahan[tanggalBayar] ?? 0) - tanda * bayar.jumlah;
    }
  }

  final urut = perubahan.keys.toList()..sort();
  var saldo = 0;
  for (final tanggal in urut) {
    if (tanggal.isBefore(mulai)) saldo += perubahan[tanggal]!;
  }

  final titik = <TitikGrafik>[TitikGrafik(tanggal: mulai, nilai: saldo)];

  for (final tanggal in urut) {
    if (tanggal.isBefore(mulai) || tanggal.isAfter(sampai)) continue;
    saldo += perubahan[tanggal]!;
    titik.add(TitikGrafik(tanggal: tanggal, nilai: saldo));
  }

  if (titik.last.tanggal != sampai) {
    titik.add(TitikGrafik(tanggal: sampai, nilai: saldo));
  }

  return titik;
}

DateTime mulaiRentang(String rentang, DateTime hariIni) {
  final hari = switch (rentang) {
    '1D' => 1,
    '1W' => 7,
    '1M' => 30,
    '3M' => 90,
    '6M' => 180,
    _ => 365,
  };
  return tanpaJam(hariIni).subtract(Duration(days: hari));
}
