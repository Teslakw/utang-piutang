import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/bottom_nav.dart';
import '../widgets/common.dart';
import '../widgets/sheets.dart';
import 'beranda_page.dart';
import 'kontak_page.dart';
import 'laporan_page.dart';
import 'pengaturan_page.dart';

const _statusTerang = SystemUiOverlayStyle(
  statusBarColor: Colors.transparent,
  statusBarIconBrightness: Brightness.light,
  statusBarBrightness: Brightness.dark,
  systemNavigationBarColor: AppColors.surface,
  systemNavigationBarIconBrightness: Brightness.dark,
);

const _statusGelap = SystemUiOverlayStyle(
  statusBarColor: Colors.transparent,
  statusBarIconBrightness: Brightness.dark,
  statusBarBrightness: Brightness.light,
  systemNavigationBarColor: AppColors.surface,
  systemNavigationBarIconBrightness: Brightness.dark,
);

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;

  void _pilih(int index) => setState(() => _index = index);

  void _bukaCatat() {
    tampilkanLembar(context, const FormCatatanSheet());
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();

    if (state.status == StatusAwal.memuat) {
      return const AnnotatedRegion<SystemUiOverlayStyle>(
        value: _statusGelap,
        child: _LayarMemuat(),
      );
    }

    if (state.status == StatusAwal.gagal) {
      return AnnotatedRegion<SystemUiOverlayStyle>(
        value: _statusGelap,
        child: _LayarGagal(onUlang: state.muatAwal),
      );
    }

    final halaman = [
      BerandaPage(onBukaLaporan: () => _pilih(2)),
      const KontakPage(),
      LaporanPage(onLihatSemua: () => _pilih(0)),
      const PengaturanPage(),
    ];

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: _index == 0 ? _statusTerang : _statusGelap,
      child: Scaffold(
        body: IndexedStack(index: _index, children: halaman),
        bottomNavigationBar: AppBottomNav(
          activeIndex: _index,
          onSelect: _pilih,
          onCatat: _bukaCatat,
        ),
      ),
    );
  }
}

class _LayarMemuat extends StatelessWidget {
  const _LayarMemuat();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: AppColors.dark,
                borderRadius: BorderRadius.circular(20),
              ),
              alignment: Alignment.center,
              child: Text(
                'Rp',
                style: appText(24, weight: 700, color: AppColors.lime),
              ),
            ),
            const SizedBox(height: 18),
            Text('Catatan Utang Piutang', style: appText(14, weight: 600)),
            const SizedBox(height: 5),
            Text(
              'Memuat data dari perangkat',
              style: appText(10, color: AppColors.muted),
            ),
            const SizedBox(height: 22),
            SizedBox(
              width: 120,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: const LinearProgressIndicator(
                  minHeight: 3,
                  backgroundColor: AppColors.line,
                  valueColor: AlwaysStoppedAnimation(AppColors.lime),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LayarGagal extends StatelessWidget {
  const _LayarGagal({required this.onUlang});

  final Future<void> Function() onUlang;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                StateKosong(
                  judul: 'Data gagal dimuat',
                  pesan: 'Periksa penyimpanan perangkat, lalu coba lagi.',
                  icon: Icons.error_outline_rounded,
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: 180,
                  child: PillButton(
                    label: 'Coba lagi',
                    icon: Icons.refresh_rounded,
                    onTap: onUlang,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
