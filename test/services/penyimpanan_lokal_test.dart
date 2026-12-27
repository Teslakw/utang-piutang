import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:utang_piutang/models/catatan.dart';
import 'package:utang_piutang/services/penyimpanan_lokal.dart';
import 'package:utang_piutang/state/app_state.dart';

void main() {
  // Penyimpanan palsu di memori, jadi test jalan tanpa HP atau emulator.
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('belum ada data tersimpan, muat() mengembalikan null', () async {
    expect(await PenyimpananLokal().muat(), isNull);
  });

  test('data tetap ada setelah aplikasi "dibuka ulang"', () async {
    final pertama = AppState(
      kontak: const [],
      catatan: const [],
      penyimpanan: PenyimpananLokal(),
    );
    await pertama.muatAwal();

    pertama.tambahKontak(nama: 'Budi', telepon: '0812 3456 7890');
    final budi = pertama.semuaKontak.single;
    pertama.tambahCatatan(
      kontakId: budi.id,
      tipe: TipeCatatan.piutang,
      jumlah: 300000,
      tanggal: DateTime(2026, 11, 1),
    );
    expect(
      pertama.catatPembayaran(
        kontakId: budi.id,
        jumlah: 100000,
        tipe: TipeCatatan.piutang,
      ),
      isNull,
    );
    await Future<void>.delayed(Duration.zero);

    // AppState baru membaca data yang sama dari perangkat.
    final kedua = AppState(
      kontak: const [],
      catatan: const [],
      penyimpanan: PenyimpananLokal(),
    );
    await kedua.muatAwal();

    expect(kedua.status, StatusAwal.siap);
    expect(kedua.semuaKontak.single.nama, 'Budi');
    expect(kedua.saldoKontak(budi.id), 200000);
  });

  test('ubah dan hapus catatan serta kontak (CRUD)', () async {
    final state = AppState(
      kontak: const [],
      catatan: const [],
      penyimpanan: PenyimpananLokal(),
    );
    await state.muatAwal();

    state.tambahKontak(nama: 'Sari');
    final sari = state.semuaKontak.single;
    state.ubahKontak(kontakId: sari.id, nama: 'Sari Dewi', telepon: '0813');
    expect(state.kontakById(sari.id)!.nama, 'Sari Dewi');

    state.tambahCatatan(
      kontakId: sari.id,
      tipe: TipeCatatan.utang,
      jumlah: 50000,
      tanggal: DateTime(2026, 11, 1),
    );
    final catatan = state.semuaCatatan.single;

    expect(
      state.ubahCatatan(
        catatanId: catatan.id,
        jumlah: 75000,
        tanggal: catatan.tanggal,
        keterangan: 'Patungan',
      ),
      isNull,
    );
    expect(state.catatanById(catatan.id)!.jumlah, 75000);
    expect(state.saldoKontak(sari.id), -75000);

    state.hapusCatatan(catatan.id);
    expect(state.semuaCatatan, isEmpty);

    state.hapusKontak(sari.id);
    expect(state.semuaKontak, isEmpty);
  });
}
