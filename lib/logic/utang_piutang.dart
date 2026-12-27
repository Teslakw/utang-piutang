import '../models/catatan.dart';
import 'format.dart';

enum StatusCatatan { berjalan, lunas, terlambat }

// Nilai aturan yang gampang diubah saat demo. Ubah angkanya, lalu jalankan
// `flutter test` lagi.

/// Berapa hari setelah jatuh tempo catatan baru dianggap terlambat.
/// 0 berarti sehari setelah jatuh tempo langsung terlambat
/// (jatuh tempo hari ini masih dianggap berjalan).
const int toleransiTerlambatHari = 0;

int totalSisa(Iterable<Catatan> catatan, TipeCatatan tipe) {
  return catatan
      .where((item) => item.tipe == tipe && item.sisa > 0)
      .fold(0, (total, item) => total + item.sisa);
}

/// Aturan halaman 27: saldo bersih = sisa piutang dikurangi sisa utang.
int hitungSaldoBersih(Iterable<Catatan> catatan) {
  return totalSisa(catatan, TipeCatatan.piutang) -
      totalSisa(catatan, TipeCatatan.utang);
}

StatusCatatan tentukanStatus({
  required Catatan catatan,
  required DateTime hariIni,
}) {
  if (catatan.lunas) return StatusCatatan.lunas;

  final jatuhTempo = catatan.jatuhTempo;
  if (jatuhTempo != null) {
    final batasTerlambat = tanpaJam(jatuhTempo)
        .add(const Duration(days: toleransiTerlambatHari));
    if (batasTerlambat.isBefore(tanpaJam(hariIni))) {
      return StatusCatatan.terlambat;
    }
  }
  return StatusCatatan.berjalan;
}

class Alokasi {
  const Alokasi({required this.catatanId, required this.jumlah});

  final int catatanId;
  final int jumlah;
}

class HasilAlokasi {
  const HasilAlokasi.berhasil(this.alokasi) : pesanError = null;
  const HasilAlokasi.gagal(this.pesanError) : alokasi = const [];

  final List<Alokasi> alokasi;
  final String? pesanError;

  bool get berhasil => pesanError == null;
}

/// Aturan halaman 27: pembayaran dipakai untuk piutang paling lama lebih dulu.
HasilAlokasi alokasikanPembayaran({
  required int jumlahBayar,
  required List<Catatan> piutang,
  String label = 'piutang',
}) {
  if (jumlahBayar <= 0) {
    return const HasilAlokasi.gagal('Jumlah pembayaran harus lebih dari 0.');
  }

  final belumLunas = piutang.where((item) => item.sisa > 0).toList()
    ..sort((a, b) => a.tanggal.compareTo(b.tanggal));

  final sisaTotal = belumLunas.fold(0, (total, item) => total + item.sisa);
  if (jumlahBayar > sisaTotal) {
    return HasilAlokasi.gagal(
      'Pembayaran melebihi sisa $label (${formatRupiah(sisaTotal)}).',
    );
  }

  var sisaBayar = jumlahBayar;
  final hasil = <Alokasi>[];

  for (final item in belumLunas) {
    if (sisaBayar == 0) break;
    final dibayar = sisaBayar < item.sisa ? sisaBayar : item.sisa;
    hasil.add(Alokasi(catatanId: item.id, jumlah: dibayar));
    sisaBayar -= dibayar;
  }

  return HasilAlokasi.berhasil(hasil);
}

/// Menempelkan hasil [alokasikanPembayaran] ke catatan yang sesuai.
/// Catatan lain tidak berubah. Hasilnya daftar baru, daftar lama tidak diubah.
List<Catatan> terapkanAlokasi({
  required List<Catatan> catatan,
  required List<Alokasi> alokasi,
  required DateTime tanggal,
  required int idPembayaranAwal,
  String keterangan = '',
}) {
  var idBerikutnya = idPembayaranAwal;

  return catatan.map((item) {
    for (final bagian in alokasi) {
      if (bagian.catatanId != item.id) continue;
      return item.copyWith(
        pembayaran: [
          ...item.pembayaran,
          Pembayaran(
            id: idBerikutnya++,
            jumlah: bagian.jumlah,
            tanggal: tanggal,
            keterangan: keterangan,
          ),
        ],
      );
    }
    return item;
  }).toList();
}

/// Aturan saat mengubah catatan: jumlah baru tidak boleh lebih kecil dari
/// yang sudah dibayar, supaya sisa tidak jadi minus.
/// Mengembalikan pesan error, atau null jika boleh.
String? cekJumlahBaru({required Catatan catatan, required int jumlahBaru}) {
  if (jumlahBaru <= 0) return 'Nominal harus lebih dari 0.';
  if (jumlahBaru < catatan.terbayar) {
    return 'Nominal tidak boleh kurang dari yang sudah dibayar '
        '(${formatRupiah(catatan.terbayar)}).';
  }
  return null;
}
