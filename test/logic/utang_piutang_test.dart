import 'package:flutter_test/flutter_test.dart';
import 'package:utang_piutang/logic/format.dart';
import 'package:utang_piutang/logic/grafik.dart';
import 'package:utang_piutang/logic/utang_piutang.dart';
import 'package:utang_piutang/models/catatan.dart';

Catatan buatCatatan({
  required int id,
  required TipeCatatan tipe,
  required int jumlah,
  required DateTime tanggal,
  DateTime? jatuhTempo,
  List<Pembayaran> pembayaran = const [],
}) {
  return Catatan(
    id: id,
    kontakId: 1,
    tipe: tipe,
    jumlah: jumlah,
    tanggal: tanggal,
    jatuhTempo: jatuhTempo,
    pembayaran: pembayaran,
  );
}

void main() {
  final hariIni = DateTime(2026, 12, 6);

  // Contoh uji 1 (halaman 27): piutang ke Budi Rp300.000 dan Rp200.000,
  // utang ke Budi Rp100.000, saldo bersih +Rp400.000.
  test('contoh uji 1: saldo bersih Budi +400000', () {
    final catatan = [
      buatCatatan(
        id: 1,
        tipe: TipeCatatan.piutang,
        jumlah: 300000,
        tanggal: DateTime(2026, 11, 20),
      ),
      buatCatatan(
        id: 2,
        tipe: TipeCatatan.piutang,
        jumlah: 200000,
        tanggal: DateTime(2026, 12, 1),
      ),
      buatCatatan(
        id: 3,
        tipe: TipeCatatan.utang,
        jumlah: 100000,
        tanggal: DateTime(2026, 11, 28),
      ),
    ];

    expect(hitungSaldoBersih(catatan), 400000);
  });

  // Contoh uji 2 (halaman 27): Budi membayar Rp350.000, piutang pertama
  // lunas, piutang kedua sisa Rp150.000.
  test('contoh uji 2: pembayaran 350000 melunasi piutang tertua lalu menyisakan 150000', () {
    final piutang = [
      buatCatatan(
        id: 2,
        tipe: TipeCatatan.piutang,
        jumlah: 200000,
        tanggal: DateTime(2026, 12, 1),
      ),
      buatCatatan(
        id: 1,
        tipe: TipeCatatan.piutang,
        jumlah: 300000,
        tanggal: DateTime(2026, 11, 20),
      ),
    ];

    final hasil = alokasikanPembayaran(jumlahBayar: 350000, piutang: piutang);

    expect(hasil.berhasil, isTrue);
    expect(hasil.alokasi.length, 2);
    expect(hasil.alokasi[0].catatanId, 1);
    expect(hasil.alokasi[0].jumlah, 300000);
    expect(hasil.alokasi[1].catatanId, 2);
    expect(hasil.alokasi[1].jumlah, 50000);

    // Terapkan ke catatan, lalu cek sisa dan statusnya.
    final setelahBayar = terapkanAlokasi(
      catatan: piutang,
      alokasi: hasil.alokasi,
      tanggal: hariIni,
      idPembayaranAwal: 1,
    );
    final pertama = setelahBayar.firstWhere((item) => item.id == 1);
    final kedua = setelahBayar.firstWhere((item) => item.id == 2);

    expect(pertama.sisa, 0);
    expect(tentukanStatus(catatan: pertama, hariIni: hariIni), StatusCatatan.lunas);
    expect(kedua.sisa, 150000);
    expect(tentukanStatus(catatan: kedua, hariIni: hariIni), StatusCatatan.berjalan);
  });

  // Contoh uji 3 (halaman 27): sisa piutang Rp500.000, dibayar Rp600.000, ditolak.
  test('contoh uji 3: sisa 500000 dibayar 600000 ditolak', () {
    final piutang = [
      buatCatatan(
        id: 1,
        tipe: TipeCatatan.piutang,
        jumlah: 300000,
        tanggal: DateTime(2026, 11, 20),
      ),
      buatCatatan(
        id: 2,
        tipe: TipeCatatan.piutang,
        jumlah: 200000,
        tanggal: DateTime(2026, 12, 1),
      ),
    ];

    final hasil = alokasikanPembayaran(jumlahBayar: 600000, piutang: piutang);

    expect(hasil.berhasil, isFalse);
    expect(hasil.pesanError, contains('melebihi'));
    expect(hasil.alokasi, isEmpty);
  });

  test('pembayaran pas menutup semua catatan', () {
    final piutang = [
      buatCatatan(
        id: 1,
        tipe: TipeCatatan.piutang,
        jumlah: 300000,
        tanggal: DateTime(2026, 11, 20),
      ),
      buatCatatan(
        id: 2,
        tipe: TipeCatatan.piutang,
        jumlah: 200000,
        tanggal: DateTime(2026, 12, 1),
      ),
    ];

    final hasil = alokasikanPembayaran(jumlahBayar: 500000, piutang: piutang);
    final totalDibayar =
        hasil.alokasi.fold<int>(0, (total, item) => total + item.jumlah);

    expect(hasil.berhasil, isTrue);
    expect(totalDibayar, 500000);
  });

  test('status lunas, terlambat, dan berjalan mengikuti sisa dan jatuh tempo', () {
    final lunas = buatCatatan(
      id: 1,
      tipe: TipeCatatan.piutang,
      jumlah: 100000,
      tanggal: DateTime(2026, 11, 1),
      jatuhTempo: DateTime(2026, 11, 20),
      pembayaran: [
        Pembayaran(id: 1, jumlah: 100000, tanggal: DateTime(2026, 11, 18)),
      ],
    );

    final terlambat = buatCatatan(
      id: 2,
      tipe: TipeCatatan.piutang,
      jumlah: 100000,
      tanggal: DateTime(2026, 11, 1),
      jatuhTempo: DateTime(2026, 12, 5),
    );

    final hariIniTempo = buatCatatan(
      id: 3,
      tipe: TipeCatatan.piutang,
      jumlah: 100000,
      tanggal: DateTime(2026, 11, 1),
      jatuhTempo: DateTime(2026, 12, 6),
    );

    expect(tentukanStatus(catatan: lunas, hariIni: hariIni), StatusCatatan.lunas);
    expect(
      tentukanStatus(catatan: terlambat, hariIni: hariIni),
      StatusCatatan.terlambat,
    );
    expect(
      tentukanStatus(catatan: hariIniTempo, hariIni: hariIni),
      StatusCatatan.berjalan,
    );
  });

  test('total sisa hanya menghitung catatan yang diminta dan belum lunas', () {
    final catatan = [
      buatCatatan(
        id: 1,
        tipe: TipeCatatan.piutang,
        jumlah: 300000,
        tanggal: DateTime(2026, 11, 20),
        pembayaran: [
          Pembayaran(id: 1, jumlah: 100000, tanggal: DateTime(2026, 11, 25)),
        ],
      ),
      buatCatatan(
        id: 2,
        tipe: TipeCatatan.utang,
        jumlah: 50000,
        tanggal: DateTime(2026, 11, 21),
      ),
    ];

    expect(totalSisa(catatan, TipeCatatan.piutang), 200000);
    expect(totalSisa(catatan, TipeCatatan.utang), 50000);
  });

  test('seri saldo berakhir di saldo saat ini', () {
    final catatan = [
      buatCatatan(
        id: 1,
        tipe: TipeCatatan.piutang,
        jumlah: 300000,
        tanggal: DateTime(2026, 11, 1),
        pembayaran: [
          Pembayaran(id: 1, jumlah: 100000, tanggal: DateTime(2026, 11, 10)),
        ],
      ),
      buatCatatan(
        id: 2,
        tipe: TipeCatatan.utang,
        jumlah: 50000,
        tanggal: DateTime(2026, 11, 20),
      ),
    ];

    final titik = seriSaldoKontak(
      catatan: catatan,
      mulai: DateTime(2026, 11, 1),
      sampai: hariIni,
    );

    expect(titik.last.nilai, 150000);
    expect(titik.last.nilai, hitungSaldoBersih(catatan));
  });

  test('parse rupiah menerima format ribuan dan menolak nol', () {
    expect(parseRupiah('Rp 1.250.000'), 1250000);
    expect(parseRupiah('300000'), 300000);
    expect(parseRupiah('0'), isNull);
    expect(parseRupiah('abc'), isNull);
  });

  test('pembayaran hanya untuk catatan yang belum lunas, yang lama dulu', () {
    final piutang = [
      buatCatatan(
        id: 1,
        tipe: TipeCatatan.piutang,
        jumlah: 100000,
        tanggal: DateTime(2026, 10, 1),
        pembayaran: [
          Pembayaran(id: 1, jumlah: 100000, tanggal: DateTime(2026, 10, 5)),
        ],
      ),
      buatCatatan(
        id: 2,
        tipe: TipeCatatan.piutang,
        jumlah: 100000,
        tanggal: DateTime(2026, 11, 1),
      ),
      buatCatatan(
        id: 3,
        tipe: TipeCatatan.piutang,
        jumlah: 100000,
        tanggal: DateTime(2026, 11, 15),
      ),
    ];

    final hasil = alokasikanPembayaran(jumlahBayar: 50000, piutang: piutang);

    // Catatan 1 sudah lunas, jadi dilewati. Catatan 2 paling lama yang masih ada sisa.
    expect(hasil.alokasi.length, 1);
    expect(hasil.alokasi.first.catatanId, 2);
  });

  test('pembayaran nol ditolak', () {
    final hasil = alokasikanPembayaran(
      jumlahBayar: 0,
      piutang: [
        buatCatatan(
          id: 1,
          tipe: TipeCatatan.piutang,
          jumlah: 100000,
          tanggal: DateTime(2026, 11, 1),
        ),
      ],
    );
    expect(hasil.berhasil, isFalse);
  });

  test('catatan lunas tidak pernah terlambat walau jatuh tempo lewat', () {
    final catatan = buatCatatan(
      id: 1,
      tipe: TipeCatatan.utang,
      jumlah: 50000,
      tanggal: DateTime(2026, 10, 1),
      jatuhTempo: DateTime(2026, 10, 10),
      pembayaran: [
        Pembayaran(id: 1, jumlah: 50000, tanggal: DateTime(2026, 11, 1)),
      ],
    );
    expect(tentukanStatus(catatan: catatan, hariIni: hariIni), StatusCatatan.lunas);
  });

  test('terlambat dihitung dari toleransiTerlambatHari', () {
    final tempo = DateTime(2026, 12, 1);
    final catatan = buatCatatan(
      id: 1,
      tipe: TipeCatatan.piutang,
      jumlah: 50000,
      tanggal: DateTime(2026, 11, 1),
      jatuhTempo: tempo,
    );
    final hariTerakhirAman = tempo.add(
      const Duration(days: toleransiTerlambatHari),
    );
    final besoknya = hariTerakhirAman.add(const Duration(days: 1));

    expect(
      tentukanStatus(catatan: catatan, hariIni: hariTerakhirAman),
      StatusCatatan.berjalan,
    );
    expect(
      tentukanStatus(catatan: catatan, hariIni: besoknya),
      StatusCatatan.terlambat,
    );
  });

  test('ubah nominal tidak boleh di bawah yang sudah dibayar', () {
    final catatan = buatCatatan(
      id: 1,
      tipe: TipeCatatan.piutang,
      jumlah: 300000,
      tanggal: DateTime(2026, 11, 1),
      pembayaran: [
        Pembayaran(id: 1, jumlah: 100000, tanggal: DateTime(2026, 11, 5)),
      ],
    );
    expect(cekJumlahBaru(catatan: catatan, jumlahBaru: 50000), isNotNull);
    expect(cekJumlahBaru(catatan: catatan, jumlahBaru: 100000), isNull);
    expect(cekJumlahBaru(catatan: catatan, jumlahBaru: 0), isNotNull);
  });
}
