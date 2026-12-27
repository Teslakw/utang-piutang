import 'package:flutter_test/flutter_test.dart';
import 'package:utang_piutang/models/catatan.dart';
import 'package:utang_piutang/models/kontak.dart';

void main() {
  test('Kontak bisa diubah ke Map dan kembali lagi', () {
    const kontak = Kontak(id: 1, nama: 'Budi', telepon: '0812', favorit: true);
    final salinan = Kontak.fromMap(kontak.toMap());

    expect(salinan.id, 1);
    expect(salinan.nama, 'Budi');
    expect(salinan.telepon, '0812');
    expect(salinan.favorit, isTrue);
  });

  test('Catatan ke Map dan kembali lagi, termasuk riwayat pembayaran', () {
    final catatan = Catatan(
      id: 7,
      kontakId: 1,
      tipe: TipeCatatan.utang,
      jumlah: 300000,
      tanggal: DateTime(2026, 11, 20),
      jatuhTempo: DateTime(2026, 12, 20),
      keterangan: 'Pinjam',
      pembayaran: [
        Pembayaran(id: 1, jumlah: 100000, tanggal: DateTime(2026, 11, 25)),
      ],
    );

    final salinan = Catatan.fromMap(catatan.toMap());

    expect(salinan.tipe, TipeCatatan.utang);
    expect(salinan.jumlah, 300000);
    expect(salinan.jatuhTempo, DateTime(2026, 12, 20));
    expect(salinan.keterangan, 'Pinjam');
    expect(salinan.pembayaran.length, 1);
    expect(salinan.sisa, 200000);
  });
}
