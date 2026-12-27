import 'package:flutter_test/flutter_test.dart';
import 'package:utang_piutang/logic/pengingat.dart';

void main() {
  test('nomor lokal diubah ke format 62 untuk WhatsApp', () {
    expect(nomorWhatsApp('0812 3456 7890'), '6281234567890');
    expect(nomorWhatsApp('+62 812-3456-7890'), '6281234567890');
    expect(nomorWhatsApp('123'), isNull);
  });

  test('link WhatsApp berisi nomor dan pesan pengingat', () {
    final link = linkWhatsApp(
      telepon: '0812 3456 7890',
      pesan: pesanPengingat(nama: 'Budi', sisaPiutang: 150000),
    );

    expect(link!.host, 'wa.me');
    expect(link.path, '/6281234567890');
    expect(link.queryParameters['text'], contains('Budi'));
    expect(link.queryParameters['text'], contains('150.000'));
  });
}
