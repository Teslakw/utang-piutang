import 'package:flutter/foundation.dart';

import '../data/demo_data.dart';
import '../logic/format.dart';
import '../logic/utang_piutang.dart';
import '../models/aktivitas.dart';
import '../models/catatan.dart';
import '../models/kontak.dart';
import '../services/penyimpanan_lokal.dart';

enum StatusAwal { memuat, siap, gagal }

class AppState extends ChangeNotifier {
  AppState({
    required List<Kontak> kontak,
    required List<Catatan> catatan,
    this.penyimpanan,
  }) : _kontak = [...kontak],
       _catatan = [...catatan] {
    _siapkanIdDanFavorit();
  }

  /// Data contoh dipakai hanya jika di perangkat belum ada data tersimpan.
  factory AppState.demo({PenyimpananLokal? penyimpanan}) {
    final data = DataDemo.buat(DateTime.now());
    return AppState(
      kontak: data.kontak,
      catatan: data.catatan,
      penyimpanan: penyimpanan,
    );
  }

  /// Null berarti tanpa penyimpanan (misalnya di unit test logika).
  final PenyimpananLokal? penyimpanan;

  List<Kontak> _kontak;
  List<Catatan> _catatan;
  final Set<int> _favorit = {};

  late int _nextKontakId;
  late int _nextCatatanId;
  late int _nextPembayaranId;

  StatusAwal status = StatusAwal.memuat;
  String? pesanError;

  DateTime get hariIni => tanpaJam(DateTime.now());

  /// Membaca data dari perangkat. Jika belum ada, data contoh disimpan
  /// sebagai data awal. Status memuat dan gagal ditampilkan oleh AppShell.
  Future<void> muatAwal() async {
    status = StatusAwal.memuat;
    pesanError = null;
    notifyListeners();

    try {
      final penyimpanan = this.penyimpanan;
      if (penyimpanan != null) {
        final data = await penyimpanan.muat();
        if (data == null) {
          await _simpanKePerangkat();
        } else {
          _kontak = [...data.kontak];
          _catatan = [...data.catatan];
          _siapkanIdDanFavorit();
        }
      }
      status = StatusAwal.siap;
    } catch (_) {
      status = StatusAwal.gagal;
      pesanError = 'Data gagal dimuat. Periksa penyimpanan lalu coba lagi.';
    }

    notifyListeners();
  }

  /// Hitung id berikutnya dari data yang ada, dan isi ulang daftar favorit.
  void _siapkanIdDanFavorit() {
    int idTerbesar(Iterable<int> daftar) =>
        daftar.fold(0, (a, b) => a > b ? a : b);

    _nextKontakId = idTerbesar(_kontak.map((item) => item.id)) + 1;
    _nextCatatanId = idTerbesar(_catatan.map((item) => item.id)) + 1;
    _nextPembayaranId =
        idTerbesar(
          _catatan.expand((item) => item.pembayaran).map((item) => item.id),
        ) +
        1;

    _favorit
      ..clear()
      ..addAll(_kontak.where((item) => item.favorit).map((item) => item.id));
  }

  /// Dipanggil setelah setiap perubahan data supaya data tetap ada
  /// setelah aplikasi ditutup.
  Future<void> _simpanKePerangkat() async {
    await penyimpanan?.simpan(kontak: _kontak, catatan: _catatan);
  }

  /// Beri tahu tampilan, lalu simpan ke perangkat.
  void _berubah() {
    notifyListeners();
    _simpanKePerangkat();
  }

  List<Kontak> get semuaKontak => List.unmodifiable(_kontak);

  List<Catatan> get semuaCatatan => List.unmodifiable(_catatan);

  List<Kontak> get kontakFavorit {
    return _kontak.where((item) => _favorit.contains(item.id)).toList();
  }

  bool isFavorit(int kontakId) => _favorit.contains(kontakId);

  Kontak? kontakById(int id) {
    for (final item in _kontak) {
      if (item.id == id) return item;
    }
    return null;
  }

  List<Catatan> catatanKontak(int kontakId) {
    return _catatan.where((item) => item.kontakId == kontakId).toList()
      ..sort((a, b) => b.tanggal.compareTo(a.tanggal));
  }

  int saldoKontak(int kontakId) {
    return hitungSaldoBersih(
      _catatan.where((item) => item.kontakId == kontakId),
    );
  }

  int get totalPiutang => totalSisa(_catatan, TipeCatatan.piutang);

  int get totalUtang => totalSisa(_catatan, TipeCatatan.utang);

  int get saldoBersih => totalPiutang - totalUtang;

  int get jumlahCatatanAktif => _catatan.where((item) => item.sisa > 0).length;

  int get jumlahTerlambat {
    return _catatan
        .where(
          (item) =>
              tentukanStatus(catatan: item, hariIni: hariIni) ==
              StatusCatatan.terlambat,
        )
        .length;
  }

  List<Catatan> get catatanTerlambat {
    return _catatan
        .where(
          (item) =>
              tentukanStatus(catatan: item, hariIni: hariIni) ==
              StatusCatatan.terlambat,
        )
        .toList()
      ..sort((a, b) => a.jatuhTempo!.compareTo(b.jatuhTempo!));
  }

  List<RingkasanKontak> get ringkasanKontak {
    final hasil = _kontak.map((kontak) {
      final daftar = _catatan.where((item) => item.kontakId == kontak.id);
      final terlambat = daftar
          .where(
            (item) =>
                tentukanStatus(catatan: item, hariIni: hariIni) ==
                StatusCatatan.terlambat,
          )
          .length;

      return RingkasanKontak(
        kontak: kontak,
        saldo: hitungSaldoBersih(daftar),
        jumlahCatatan: daftar.length,
        jumlahTerlambat: terlambat,
      );
    }).toList();

    hasil.sort((a, b) => b.saldo.abs().compareTo(a.saldo.abs()));
    return hasil;
  }

  List<Catatan> catatanDenganStatus(StatusCatatan status) {
    return _catatan
        .where(
          (item) => tentukanStatus(catatan: item, hariIni: hariIni) == status,
        )
        .toList();
  }

  List<Aktivitas> get aktivitas {
    final hasil = <Aktivitas>[];

    for (final item in _catatan) {
      final nama = kontakById(item.kontakId)?.nama ?? 'Tanpa kontak';

      hasil.add(
        Aktivitas(
          id: 1000 + item.id,
          jenis: item.tipe == TipeCatatan.piutang
              ? JenisAktivitas.catatPiutang
              : JenisAktivitas.catatUtang,
          kontakId: item.kontakId,
          namaKontak: nama,
          keterangan: item.keterangan,
          jumlah: item.jumlah,
          tanggal: item.tanggal,
          lunas: item.sisa == 0,
        ),
      );

      for (final bayar in item.pembayaran) {
        hasil.add(
          Aktivitas(
            id: 2000 + bayar.id,
            jenis: item.tipe == TipeCatatan.piutang
                ? JenisAktivitas.terimaPembayaran
                : JenisAktivitas.bayarUtang,
            kontakId: item.kontakId,
            namaKontak: nama,
            keterangan: bayar.keterangan,
            jumlah: bayar.jumlah,
            tanggal: bayar.tanggal,
          ),
        );
      }
    }

    // Terbaru di atas. Kalau tanggalnya sama, yang dicatat belakangan
    // (id lebih besar, misalnya pembayaran) ditaruh lebih atas.
    hasil.sort((a, b) {
      final banding = b.tanggal.compareTo(a.tanggal);
      return banding != 0 ? banding : b.id.compareTo(a.id);
    });
    return hasil;
  }

  void tambahKontak({required String nama, String telepon = ''}) {
    _kontak.add(
      Kontak(id: _nextKontakId++, nama: nama.trim(), telepon: telepon.trim()),
    );
    _berubah();
  }

  void ubahKontak({
    required int kontakId,
    required String nama,
    String telepon = '',
  }) {
    final index = _kontak.indexWhere((item) => item.id == kontakId);
    if (index == -1) return;
    _kontak[index] = _kontak[index].copyWith(
      nama: nama.trim(),
      telepon: telepon.trim(),
    );
    _berubah();
  }

  /// Menghapus kontak beserta semua catatannya.
  void hapusKontak(int kontakId) {
    _kontak.removeWhere((item) => item.id == kontakId);
    _catatan.removeWhere((item) => item.kontakId == kontakId);
    _favorit.remove(kontakId);
    _berubah();
  }

  void tambahCatatan({
    required int kontakId,
    required TipeCatatan tipe,
    required int jumlah,
    required DateTime tanggal,
    DateTime? jatuhTempo,
    String keterangan = '',
  }) {
    _catatan.add(
      Catatan(
        id: _nextCatatanId++,
        kontakId: kontakId,
        tipe: tipe,
        jumlah: jumlah,
        tanggal: tanpaJam(tanggal),
        jatuhTempo: jatuhTempo == null ? null : tanpaJam(jatuhTempo),
        keterangan: keterangan.trim(),
      ),
    );
    _berubah();
  }

  Catatan? catatanById(int id) {
    for (final item in _catatan) {
      if (item.id == id) return item;
    }
    return null;
  }

  /// Mengembalikan pesan error, atau null jika berhasil.
  String? ubahCatatan({
    required int catatanId,
    required int jumlah,
    required DateTime tanggal,
    DateTime? jatuhTempo,
    String keterangan = '',
  }) {
    final index = _catatan.indexWhere((item) => item.id == catatanId);
    if (index == -1) return 'Catatan tidak ditemukan.';

    final lama = _catatan[index];
    final error = cekJumlahBaru(catatan: lama, jumlahBaru: jumlah);
    if (error != null) return error;

    _catatan[index] = lama.copyWith(
      jumlah: jumlah,
      tanggal: tanpaJam(tanggal),
      jatuhTempo: jatuhTempo == null ? null : tanpaJam(jatuhTempo),
      hapusJatuhTempo: jatuhTempo == null,
      keterangan: keterangan.trim(),
    );
    _berubah();
    return null;
  }

  void hapusCatatan(int catatanId) {
    _catatan.removeWhere((item) => item.id == catatanId);
    _berubah();
  }

  String? catatPembayaran({
    required int kontakId,
    required int jumlah,
    required TipeCatatan tipe,
    String keterangan = '',
  }) {
    final daftar = _catatan
        .where((item) => item.kontakId == kontakId && item.tipe == tipe)
        .toList();

    final hasil = alokasikanPembayaran(
      jumlahBayar: jumlah,
      piutang: daftar,
      label: tipe.label.toLowerCase(),
    );

    if (!hasil.berhasil) return hasil.pesanError;

    _catatan = terapkanAlokasi(
      catatan: _catatan,
      alokasi: hasil.alokasi,
      tanggal: hariIni,
      idPembayaranAwal: _nextPembayaranId,
      keterangan: keterangan.trim(),
    );
    _nextPembayaranId += hasil.alokasi.length;

    _berubah();
    return null;
  }

  void toggleFavorit(int kontakId) {
    final kontak = kontakById(kontakId);
    if (kontak == null) return;

    if (_favorit.contains(kontakId)) {
      _favorit.remove(kontakId);
    } else {
      _favorit.add(kontakId);
    }

    final index = _kontak.indexWhere((item) => item.id == kontakId);
    _kontak[index] = kontak.copyWith(favorit: _favorit.contains(kontakId));
    _berubah();
  }

  void resetData() {
    final data = DataDemo.buat(DateTime.now());
    _kontak = [...data.kontak];
    _catatan = [...data.catatan];
    _siapkanIdDanFavorit();
    _berubah();
  }
}
