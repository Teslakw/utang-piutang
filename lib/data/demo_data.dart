import '../models/catatan.dart';
import '../models/kontak.dart';

class DataDemo {
  const DataDemo._();

  static ({List<Kontak> kontak, List<Catatan> catatan}) buat(DateTime hariIni) {
    DateTime hari(int selisih) {
      final dasar = DateTime(hariIni.year, hariIni.month, hariIni.day);
      return dasar.add(Duration(days: selisih));
    }

    const kontak = [
      Kontak(id: 1, nama: 'Budi Santoso', telepon: '0812 3456 7890'),
      Kontak(id: 2, nama: 'Sari Dewi', telepon: '0813 2233 4455'),
      Kontak(id: 3, nama: 'Agus Wijaya', telepon: '0878 1122 3344'),
      Kontak(id: 4, nama: 'Rina Kartika', telepon: '0857 9988 7766'),
      Kontak(id: 5, nama: 'Made Ayu', telepon: '0819 5566 7788'),
    ];

    final catatan = [
      Catatan(
        id: 1,
        kontakId: 1,
        tipe: TipeCatatan.piutang,
        jumlah: 300000,
        tanggal: hari(-16),
        jatuhTempo: hari(-1),
        keterangan: 'Pinjam biaya servis motor',
      ),
      Catatan(
        id: 2,
        kontakId: 1,
        tipe: TipeCatatan.piutang,
        jumlah: 200000,
        tanggal: hari(-5),
        jatuhTempo: hari(9),
        keterangan: 'Tiket konser',
      ),
      Catatan(
        id: 3,
        kontakId: 1,
        tipe: TipeCatatan.utang,
        jumlah: 100000,
        tanggal: hari(-8),
        jatuhTempo: hari(4),
        keterangan: 'Patungan makan malam',
      ),
      Catatan(
        id: 4,
        kontakId: 2,
        tipe: TipeCatatan.piutang,
        jumlah: 150000,
        tanggal: hari(-11),
        jatuhTempo: hari(2),
        keterangan: 'Fotokopi dan jilid laporan',
        pembayaran: [
          Pembayaran(
            id: 1,
            jumlah: 50000,
            tanggal: hari(-2),
            keterangan: 'Transfer BCA',
          ),
        ],
      ),
      Catatan(
        id: 5,
        kontakId: 3,
        tipe: TipeCatatan.utang,
        jumlah: 250000,
        tanggal: hari(-5),
        jatuhTempo: hari(14),
        keterangan: 'Pinjam beli charger',
      ),
      Catatan(
        id: 6,
        kontakId: 4,
        tipe: TipeCatatan.piutang,
        jumlah: 500000,
        tanggal: hari(-26),
        jatuhTempo: hari(-5),
        keterangan: 'DP cetak undangan',
        pembayaran: [
          Pembayaran(
            id: 2,
            jumlah: 250000,
            tanggal: hari(-6),
            keterangan: 'Bayar sebagian',
          ),
        ],
      ),
      Catatan(
        id: 7,
        kontakId: 5,
        tipe: TipeCatatan.piutang,
        jumlah: 75000,
        tanggal: hari(-3),
        jatuhTempo: hari(20),
        keterangan: 'Titip beli kopi',
      ),
    ];

    return (kontak: kontak, catatan: catatan);
  }
}
