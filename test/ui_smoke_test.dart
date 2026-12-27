import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:utang_piutang/main.dart';

Future<void> bukaAplikasi(WidgetTester tester, Size ukuran) async {
  tester.view.physicalSize = ukuran;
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

  testWidgets('beranda tampil tanpa error di layar 430', (tester) async {
    await bukaAplikasi(tester, const Size(430, 932));

    expect(tester.takeException(), isNull);
    expect(find.text('Saldo bersih'), findsOneWidget);
    expect(find.text('Aktivitas'), findsOneWidget);
  });

  testWidgets('tidak ada overflow di layar 360', (tester) async {
    await bukaAplikasi(tester, const Size(360, 800));

    expect(tester.takeException(), isNull);
    expect(find.text('Saldo bersih'), findsOneWidget);
  });
}
