import 'package:intl/intl.dart';

final NumberFormat _rupiah = NumberFormat.currency(
  locale: 'id_ID',
  symbol: 'Rp',
  decimalDigits: 0,
);

String formatRupiah(int nilai) {
  final teks = _rupiah.format(nilai.abs());
  return nilai < 0 ? '-$teks' : teks;
}

String formatRupiahSigned(int nilai) {
  if (nilai > 0) return '+${_rupiah.format(nilai)}';
  return formatRupiah(nilai);
}

String formatTanggal(DateTime tanggal) {
  return DateFormat('d MMM yyyy', 'id_ID').format(tanggal);
}

String formatTanggalPendek(DateTime tanggal) {
  return DateFormat('d MMM', 'id_ID').format(tanggal);
}

String formatBulan(DateTime tanggal) {
  return DateFormat('MMMM yyyy', 'id_ID').format(tanggal);
}

String formatBulanPendek(DateTime tanggal) {
  return DateFormat('MMM', 'id_ID').format(tanggal);
}

String formatHari(DateTime tanggal) {
  return DateFormat('EEEE', 'id_ID').format(tanggal);
}

DateTime tanpaJam(DateTime tanggal) {
  return DateTime(tanggal.year, tanggal.month, tanggal.day);
}

String labelJatuhTempo(DateTime? jatuhTempo, DateTime hariIni) {
  if (jatuhTempo == null) return 'Tanpa jatuh tempo';

  final selisih = tanpaJam(jatuhTempo).difference(tanpaJam(hariIni)).inDays;
  if (selisih < 0) return 'Terlambat ${selisih.abs()} hari';
  if (selisih == 0) return 'Hari ini';
  if (selisih == 1) return 'Besok';
  return '$selisih hari lagi';
}

int? parseRupiah(String teks) {
  final digit = teks.replaceAll(RegExp(r'[^0-9]'), '');
  if (digit.isEmpty) return null;

  final nilai = int.tryParse(digit);
  if (nilai == null || nilai <= 0) return null;
  return nilai;
}
