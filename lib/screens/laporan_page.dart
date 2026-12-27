import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../logic/format.dart';
import '../logic/grafik.dart';
import '../models/aktivitas.dart';
import '../models/catatan.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/sheets.dart';
import '../widgets/sparkline.dart';
import 'detail_kontak_page.dart';

class LaporanPage extends StatelessWidget {
  const LaporanPage({super.key, required this.onLihatSemua});

  final VoidCallback onLihatSemua;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final seri = seriSaldoKontak(
      catatan: state.semuaCatatan,
      mulai: mulaiRentang('3M', state.hariIni),
      sampai: state.hariIni,
    ).map((item) => item.nilai.toDouble()).toList();

    final totalTerlambat = state.catatanTerlambat.fold<int>(
      0,
      (total, item) => total + item.sisa,
    );

    final aktivitas = state.aktivitas.take(3).toList();

    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 120),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Halo, Agus!', style: appText(20, weight: 700)),
                      const SizedBox(height: 3),
                      Text(
                        '${formatHari(state.hariIni)}, ${formatTanggal(state.hariIni)}',
                        style: appText(10.5, color: AppColors.muted),
                      ),
                    ],
                  ),
                ),
                CircleButton(
                  icon: Icons.notifications_none_rounded,
                  tooltip: 'Pengingat jatuh tempo',
                  onTap: () => _bukaPengingat(context, state),
                ),
                const SizedBox(width: 8),
                InkWell(
                  onTap: () => tampilkanLembar(context, const ProfilSheet()),
                  borderRadius: BorderRadius.circular(999),
                  child: const AvatarInisial(
                    nama: 'Agus Supartana',
                    size: 42,
                    background: AppColors.ink,
                    foreground: AppColors.lime,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Container(
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: AppColors.dark,
                borderRadius: BorderRadius.circular(28),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    color: AppColors.lime,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    child: Row(
                      children: [
                        Text(
                          'Portofolio piutang',
                          style: appText(11, weight: 700),
                        ),
                        const Spacer(),
                        Text(
                          formatBulan(state.hariIni),
                          style: appText(10, weight: 600),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Total piutang',
                          style: appText(9.5, color: Colors.white60),
                        ),
                        const SizedBox(height: 5),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            formatRupiah(state.totalPiutang),
                            style: appText(
                              26,
                              weight: 700,
                              color: AppColors.surface,
                              letterSpacing: -0.8,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Sparkline(
                              nilai: seri,
                              warna: AppColors.lime,
                              lebar: 84,
                              tinggi: 24,
                            ),
                            const Spacer(),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  '${state.jumlahCatatanAktif} catatan aktif',
                                  style: appText(
                                    9,
                                    weight: 500,
                                    color: Colors.white70,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${state.jumlahTerlambat} terlambat',
                                  style: appText(
                                    9,
                                    weight: 600,
                                    color: const Color(0xFFFF8A8F),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _KartuInfo(
                    label: 'Saldo bersih',
                    nilai: formatRupiahSigned(state.saldoBersih),
                    catatan: 'Piutang dikurangi utang',
                    warna: state.saldoBersih >= 0
                        ? AppColors.green
                        : AppColors.red,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _KartuInfo(
                    label: 'Jatuh tempo',
                    nilai: '${state.jumlahTerlambat} catatan',
                    catatan: totalTerlambat == 0
                        ? 'Tidak ada tunggakan'
                        : formatRupiah(totalTerlambat),
                    warna: state.jumlahTerlambat > 0
                        ? AppColors.red
                        : AppColors.ink,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            SectionHeader(
              title: 'Aktivitas terbaru',
              trailing: 'Lihat semua',
              trailingIcon: null,
              onTrailingTap: onLihatSemua,
            ),
            const SizedBox(height: 10),
            if (aktivitas.isEmpty)
              const StateKosong(
                judul: 'Belum ada aktivitas',
                pesan: 'Setiap catatan dan pembayaran akan muncul di sini.',
                icon: Icons.history_rounded,
              )
            else
              for (final item in aktivitas) ...[
                _KartuAktivitas(aktivitas: item),
                const SizedBox(height: 10),
              ],
            const SizedBox(height: 8),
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
                    Icons.info_outline_rounded,
                    size: 16,
                    color: AppColors.muted,
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      'Data pada prototipe ini adalah data contoh untuk demo UAS. '
                      'Angka dihitung dari catatan yang ada, bukan angka karangan.',
                      style: appText(9.5, color: AppColors.muted, height: 1.5),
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

  void _bukaPengingat(BuildContext context, AppState state) {
    final terlambat = state.catatanTerlambat;

    tampilkanLembar(
      context,
      Lembar(
        judul: 'Pengingat',
        subjudul: 'Catatan yang sudah lewat jatuh tempo dan belum lunas.',
        anak: terlambat.isEmpty
            ? const StateKosong(
                judul: 'Tidak ada tunggakan',
                pesan: 'Semua catatan masih dalam jadwal.',
                icon: Icons.task_alt_rounded,
              )
            : Column(
                children: [
                  for (final item in terlambat)
                    Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.soft,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          AvatarInisial(
                            nama: state.kontakById(item.kontakId)?.nama ?? '?',
                            size: 36,
                            radius: 11,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  state.kontakById(item.kontakId)?.nama ?? '-',
                                  style: appText(11.5, weight: 600),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${item.tipe.label} · ${labelJatuhTempo(item.jatuhTempo, state.hariIni)}',
                                  style: appText(9.5, color: AppColors.muted),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            formatRupiah(item.sisa),
                            style: appText(
                              11.5,
                              weight: 600,
                              color: AppColors.red,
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

class _KartuInfo extends StatelessWidget {
  const _KartuInfo({
    required this.label,
    required this.nilai,
    required this.catatan,
    required this.warna,
  });

  final String label;
  final String nilai;
  final String catatan;
  final Color warna;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 96,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: appText(9.5, color: AppColors.muted)),
          const Spacer(),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(nilai, style: appText(14, weight: 700, color: warna)),
          ),
          const SizedBox(height: 3),
          Text(
            catatan,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: appText(8.5, color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}

class _KartuAktivitas extends StatelessWidget {
  const _KartuAktivitas({required this.aktivitas});

  final Aktivitas aktivitas;

  @override
  Widget build(BuildContext context) {
    final masuk =
        aktivitas.jenis == JenisAktivitas.catatPiutang ||
        aktivitas.jenis == JenisAktivitas.terimaPembayaran;
    final warna = masuk ? AppColors.green : AppColors.red;
    final judul = switch (aktivitas.jenis) {
      JenisAktivitas.catatPiutang => 'Piutang baru dicatat',
      JenisAktivitas.catatUtang => 'Utang baru dicatat',
      JenisAktivitas.terimaPembayaran => 'Pembayaran diterima',
      JenisAktivitas.bayarUtang => 'Utang dibayar',
    };

    return InkWell(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => DetailKontakPage(kontakId: aktivitas.kontakId),
        ),
      ),
      borderRadius: BorderRadius.circular(22),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(judul, style: appText(12, weight: 600)),
                  const SizedBox(height: 4),
                  Text(
                    '${aktivitas.namaKontak} · ${formatRupiah(aktivitas.jumlah)}'
                    '${aktivitas.keterangan.isEmpty ? '' : ' · ${aktivitas.keterangan}'}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: appText(9.5, color: AppColors.muted, height: 1.5),
                  ),
                  const SizedBox(height: 7),
                  Row(
                    children: [
                      Text(
                        formatTanggal(aktivitas.tanggal),
                        style: appText(8.5, color: AppColors.muted),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        width: 2,
                        height: 2,
                        decoration: const BoxDecoration(
                          color: AppColors.muted,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        aktivitas.tipe.label,
                        style: appText(8.5, weight: 600),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: warna.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                masuk ? Icons.south_west_rounded : Icons.north_east_rounded,
                size: 20,
                color: warna,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
