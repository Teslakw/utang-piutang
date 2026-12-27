import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/sheets.dart';

class PengaturanPage extends StatelessWidget {
  const PengaturanPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();

    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 120),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Pengaturan', style: appText(24, weight: 700)),
            const SizedBox(height: 3),
            Text(
              'Profil, aturan, dan data aplikasi.',
              style: appText(11, color: AppColors.muted),
            ),
            const SizedBox(height: 20),
            InkWell(
              onTap: () => tampilkanLembar(context, const ProfilSheet()),
              borderRadius: BorderRadius.circular(22),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Row(
                  children: [
                    const AvatarInisial(
                      nama: 'Agus Supartana',
                      size: 48,
                      radius: 15,
                      background: AppColors.lime,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'I Gede Agus Supartana',
                            style: appText(13, weight: 600),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '2401020105 · TI PAGI1',
                            style: appText(10, color: AppColors.muted),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      size: 20,
                      color: AppColors.muted,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text('Aplikasi', style: appText(16, weight: 600)),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(22),
              ),
              child: Column(
                children: [
                  _Tile(
                    icon: Icons.menu_book_outlined,
                    judul: 'Aturan bisnis',
                    keterangan: 'Lima aturan yang diuji di unit test.',
                    onTap: () => _bukaAturan(context),
                  ),
                  const Divider(
                    height: 1,
                    thickness: 1,
                    indent: 54,
                    color: AppColors.line,
                  ),
                  _Tile(
                    icon: Icons.info_outline_rounded,
                    judul: 'Tentang aplikasi',
                    keterangan: 'Catatan Utang Piutang · UAS 2026',
                    onTap: () => _bukaTentang(context),
                  ),
                  const Divider(
                    height: 1,
                    thickness: 1,
                    indent: 54,
                    color: AppColors.line,
                  ),
                  _Tile(
                    icon: Icons.restart_alt_rounded,
                    judul: 'Reset data contoh',
                    keterangan:
                        'Kembalikan ${state.semuaKontak.length} kontak ke data awal.',
                    onTap: () => _konfirmasiReset(context, state),
                  ),
                ],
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
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.storage_rounded,
                    size: 17,
                    color: AppColors.muted,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Versi UI ini menyimpan data di memori. Data kembali ke contoh '
                      'setiap aplikasi dibuka ulang. Tahap berikutnya mengganti '
                      'penyimpanan ke sqflite tanpa mengubah layar.',
                      style: appText(9.5, color: AppColors.muted, height: 1.55),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Center(
              child: Text(
                'Versi 1.1.0',
                style: appText(9, color: AppColors.muted),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _bukaAturan(BuildContext context) {
    const aturan = [
      'Saldo bersih = total sisa piutang dikurangi total sisa utang.',
      'Pembayaran dipakai untuk catatan piutang paling lama lebih dulu.',
      'Pembayaran tidak boleh melebihi total sisa yang ada.',
      'Catatan berstatus lunas jika sisanya nol.',
      'Catatan yang lewat jatuh tempo dan belum lunas berstatus terlambat.',
    ];

    tampilkanLembar(
      context,
      Lembar(
        judul: 'Aturan bisnis',
        subjudul: 'Diambil dari lembar soal UAS halaman 27.',
        anak: Column(
          children: [
            for (var i = 0; i < aturan.length; i++)
              Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.soft,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 20,
                      height: 20,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(
                        color: AppColors.ink,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '${i + 1}',
                        style: appText(9, weight: 700, color: AppColors.lime),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        aturan[i],
                        style: appText(10.5, height: 1.55),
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

  void _bukaTentang(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text('Catatan Utang Piutang', style: appText(16, weight: 700)),
        content: Text(
          'Aplikasi untuk mencatat utang dan piutang dengan kontak, '
          'mencatat pembayaran sebagian atau lunas, serta memantau catatan '
          'yang lewat jatuh tempo.\n\n'
          'Dibuat oleh I Gede Agus Supartana (2401020105) untuk UAS '
          'Pemrograman Mobile TI PAGI1.',
          style: appText(11, height: 1.6),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text('Tutup', style: appText(11, weight: 600)),
          ),
        ],
      ),
    );
  }

  void _konfirmasiReset(BuildContext context, AppState state) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text('Reset data contoh?', style: appText(15, weight: 700)),
        content: Text(
          'Semua perubahan yang belum disimpan akan hilang dan data kembali '
          'ke contoh awal.',
          style: appText(11, height: 1.6),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(
              'Batal',
              style: appText(11, weight: 600, color: AppColors.muted),
            ),
          ),
          TextButton(
            onPressed: () {
              state.resetData();
              Navigator.pop(dialogContext);
              tampilkanPesan(context, 'Data contoh dikembalikan.');
            },
            child: Text(
              'Reset',
              style: appText(11, weight: 700, color: AppColors.red),
            ),
          ),
        ],
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.icon,
    required this.judul,
    required this.keterangan,
    required this.onTap,
  });

  final IconData icon;
  final String judul;
  final String keterangan;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: AppColors.soft,
                borderRadius: BorderRadius.circular(9),
              ),
              child: Icon(icon, size: 16, color: AppColors.ink),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(judul, style: appText(12, weight: 600)),
                  const SizedBox(height: 2),
                  Text(
                    keterangan,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: appText(9.5, color: AppColors.muted),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              size: 18,
              color: AppColors.muted,
            ),
          ],
        ),
      ),
    );
  }
}
