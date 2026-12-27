import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../logic/grafik.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/baris_kontak.dart';
import '../widgets/common.dart';
import '../widgets/kolom_cari.dart';
import '../widgets/sheets.dart';
import 'detail_kontak_page.dart';

class KontakPage extends StatefulWidget {
  const KontakPage({super.key});

  @override
  State<KontakPage> createState() => _KontakPageState();
}

class _KontakPageState extends State<KontakPage> {
  final _cari = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _cari.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final query = _query.trim().toLowerCase();
    final daftar = state.ringkasanKontak
        .where(
          (item) =>
              query.isEmpty || item.kontak.nama.toLowerCase().contains(query),
        )
        .toList();
    // Kontak favorit (bintang) ditaruh paling atas, urutan lain tetap.
    final favorit = daftar.where((item) => item.kontak.favorit).toList();
    final lainnya = daftar.where((item) => !item.kontak.favorit).toList();
    daftar
      ..clear()
      ..addAll(favorit)
      ..addAll(lainnya);

    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 120),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Kontak', style: appText(24, weight: 700)),
                      const SizedBox(height: 3),
                      Text(
                        '${state.semuaKontak.length} kontak tersimpan',
                        style: appText(11, color: AppColors.muted),
                      ),
                    ],
                  ),
                ),
                CircleButton(
                  icon: Icons.add_rounded,
                  tooltip: 'Tambah kontak',
                  background: AppColors.ink,
                  foreground: AppColors.surface,
                  onTap: () =>
                      tampilkanLembar(context, const TambahKontakSheet()),
                ),
              ],
            ),
            const SizedBox(height: 18),
            KolomCari(
              controller: _cari,
              hint: 'Cari nama kontak',
              onChanged: (nilai) => setState(() => _query = nilai),
              onClear: () {
                _cari.clear();
                setState(() => _query = '');
              },
            ),
            const SizedBox(height: 24),
            SectionHeader(title: 'Semua kontak', trailing: '${daftar.length}'),
            const SizedBox(height: 6),
            if (daftar.isEmpty)
              StateKosong(
                judul: query.isEmpty
                    ? 'Belum ada kontak'
                    : 'Kontak tidak ditemukan',
                pesan: query.isEmpty
                    ? 'Tambahkan kontak pertamamu lewat tombol plus di atas.'
                    : 'Coba nama lain atau hapus pencarian.',
                icon: Icons.people_outline_rounded,
              )
            else
              for (final item in daftar)
                BarisKontak(
                  ringkasan: item,
                  grafik: seriSaldoKontak(
                    catatan: state.catatanKontak(item.kontak.id),
                    mulai: mulaiRentang('1M', state.hariIni),
                    sampai: state.hariIni,
                  ).map((titik) => titik.nilai.toDouble()).toList(),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          DetailKontakPage(kontakId: item.kontak.id),
                    ),
                  ),
                ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.sync_alt_rounded,
                    size: 17,
                    color: AppColors.muted,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Ketuk kontak untuk melihat rincian, menerima pembayaran, atau menagih piutang.',
                      style: appText(10, color: AppColors.muted, height: 1.5),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
