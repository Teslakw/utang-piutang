// Bonus: pesan pengingat lewat WhatsApp.
// File ini Dart murni (tanpa Flutter), jadi bisa diuji langsung.
// Yang membuka WhatsApp ada di services/whatsapp_service.dart.

import 'format.dart';

/// Ubah nomor lokal jadi format internasional untuk wa.me.
/// Contoh: "0812 3456 7890" jadi "6281234567890".
/// Mengembalikan null jika nomornya tidak bisa dipakai.
String? nomorWhatsApp(String telepon) {
  var digit = telepon.replaceAll(RegExp(r'[^0-9]'), '');
  if (digit.startsWith('0')) digit = '62${digit.substring(1)}';
  if (!digit.startsWith('62') || digit.length < 10) return null;
  return digit;
}

String pesanPengingat({required String nama, required int sisaPiutang}) {
  return 'Halo $nama, mau mengingatkan catatan utang kamu ke saya '
      'sebesar ${formatRupiah(sisaPiutang)}. Terima kasih.';
}

/// Link wa.me berisi nomor dan pesan. Null jika nomor tidak valid.
Uri? linkWhatsApp({required String telepon, required String pesan}) {
  final nomor = nomorWhatsApp(telepon);
  if (nomor == null) return null;
  return Uri.https('wa.me', '/$nomor', {'text': pesan});
}
