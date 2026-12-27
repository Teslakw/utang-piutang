import 'package:url_launcher/url_launcher.dart';

import '../logic/pengingat.dart';

/// Membuka WhatsApp dengan pesan pengingat yang sudah terisi.
/// Mengembalikan pesan error, atau null jika WhatsApp berhasil dibuka.
Future<String?> kirimPengingatWhatsApp({
  required String nama,
  required String telepon,
  required int sisaPiutang,
}) async {
  final link = linkWhatsApp(
    telepon: telepon,
    pesan: pesanPengingat(nama: nama, sisaPiutang: sisaPiutang),
  );
  if (link == null) return 'Nomor telepon kontak belum valid.';

  final berhasil = await launchUrl(link, mode: LaunchMode.externalApplication);
  return berhasil ? null : 'WhatsApp tidak bisa dibuka di perangkat ini.';
}
