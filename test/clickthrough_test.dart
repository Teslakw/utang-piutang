import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:utang_piutang/main.dart';
import 'package:utang_piutang/widgets/bottom_nav.dart';
import 'package:utang_piutang/widgets/sheets.dart';

Finder navItem(String label) {
  return find.descendant(
    of: find.byType(AppBottomNav),
    matching: find.text(label),
  );
}

Future<void> bukaAplikasi(WidgetTester tester) async {
  tester.view.physicalSize = const Size(430, 932);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(const AplikasiUtangPiutang());
  await tester.pump(const Duration(milliseconds: 600));
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID');
    await initializeDateFormatting('id');
  });

  // Penyimpanan palsu di memori, supaya test tidak butuh HP atau emulator.
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('alur utama bisa diklik tanpa error', (tester) async {
    await bukaAplikasi(tester);

    await tester.tap(navItem('Laporan'));
    await tester.pumpAndSettle();
    expect(find.text('Halo, Agus!'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.notifications_none_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Pengingat'), findsOneWidget);
    await tester.tapAt(const Offset(10, 80));
    await tester.pumpAndSettle();

    await tester.tap(navItem('Kontak'));
    await tester.pumpAndSettle();
    expect(find.text('Semua kontak'), findsOneWidget);

    await tester.tap(find.text('Budi Santoso').first);
    await tester.pumpAndSettle();
    expect(find.text('Catatan'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.star_border_rounded));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.star_rounded), findsOneWidget);

    await tester.tap(find.text('Tambah'));
    await tester.pumpAndSettle();
    expect(find.text('Catat transaksi'), findsOneWidget);
    await tester.tapAt(const Offset(10, 80));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Tagih'));
    await tester.pumpAndSettle();
    expect(find.text('Terima pembayaran'), findsOneWidget);
    await tester.tapAt(const Offset(10, 80));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.arrow_back_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Semua kontak'), findsOneWidget);

    await tester.tap(navItem('Atur'));
    await tester.pumpAndSettle();
    expect(find.text('Pengaturan'), findsOneWidget);

    await tester.tap(find.text('Aturan bisnis'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Saldo bersih = total sisa'), findsOneWidget);
    await tester.tapAt(const Offset(10, 80));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Tentang aplikasi'));
    await tester.pumpAndSettle();
    expect(find.text('Catatan Utang Piutang'), findsOneWidget);
    await tester.tap(find.text('Tutup'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Reset data contoh'));
    await tester.pumpAndSettle();
    expect(find.text('Reset data contoh?'), findsOneWidget);
    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('I Gede Agus Supartana'));
    await tester.pumpAndSettle();
    expect(find.text('2401020105'), findsOneWidget);
    await tester.tap(find.text('Tutup'));
    await tester.pumpAndSettle();

    await tester.tap(navItem('Beranda'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Budi');
    await tester.pumpAndSettle();
    expect(find.text('Sari Dewi'), findsNothing);
    // Jumlah aktivitas Budi di bulan ini tergantung tanggal hari ini,
    // jadi cukup dicek bahwa Budi muncul.
    expect(find.text('Budi Santoso'), findsWidgets);

    await tester.tap(find.byIcon(Icons.add_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Catat transaksi'), findsOneWidget);
    await tester.tap(find.text('Simpan catatan'));
    await tester.pumpAndSettle();
    expect(find.text('Nominal harus lebih dari 0.'), findsOneWidget);
    await tester.tapAt(const Offset(10, 80));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Terima'));
    await tester.pumpAndSettle();
    expect(find.text('Terima pembayaran'), findsOneWidget);
    await tester.enterText(
      find.descendant(
        of: find.byType(FormPembayaranSheet),
        matching: find.byType(TextField),
      ),
      '999999999',
    );
    await tester.tap(find.text('Simpan pembayaran'));
    await tester.pumpAndSettle();
    expect(find.textContaining('melebihi sisa'), findsOneWidget);
  });

  testWidgets('kontak dan catatan bisa dibuka untuk diubah', (tester) async {
    await bukaAplikasi(tester);

    await tester.tap(navItem('Kontak'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Budi Santoso').first);
    await tester.pumpAndSettle();

    // Budi punya nomor dan piutang, jadi tombol WhatsApp muncul.
    expect(find.text('Ingatkan via WhatsApp'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.edit_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Ubah kontak'), findsOneWidget);
    expect(find.text('Hapus kontak'), findsOneWidget);
    await tester.tapAt(const Offset(10, 80));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('Tiket konser'), 200);
    await tester.tap(find.text('Tiket konser'));
    await tester.pumpAndSettle();
    expect(find.text('Ubah catatan'), findsOneWidget);
    expect(find.text('Hapus catatan'), findsOneWidget);
  });
}
