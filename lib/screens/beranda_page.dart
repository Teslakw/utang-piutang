import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../logic/format.dart';
import '../logic/grafik.dart';
import '../models/aktivitas.dart';
import '../models/catatan.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/kartu_saldo.dart';
import '../widgets/kolom_cari.dart';
import '../widgets/sheets.dart';
import '../widgets/sparkline.dart';
import 'detail_kontak_page.dart';

class BerandaPage extends StatefulWidget {
  const BerandaPage({super.key, required this.onBukaLaporan});

  final VoidCallback onBukaLaporan;

  @override
  State<BerandaPage> createState() => _BerandaPageState();
}

class _BerandaPageState extends State<BerandaPage> {
  final _cari = TextEditingController();
  String _query = '';
  int _rentang = 0;

  @override
  void dispose() {
    _cari.dispose();
    super.dispose();
  }

  String get _labelRentang => switch (_rentang) {
    0 => 'Bulan ini',
    1 => 'Bulan lalu',
    _ => 'Semua',
  };

  bool _cocokBulan(DateTime tanggal, AppState state) {
    if (_rentang == 2) return true;
    final acuan = _rentang == 0
        ? state.hariIni
        : DateTime(state.hariIni.year, state.hariIni.month - 1, 1);
    return tanggal.year == acuan.year && tanggal.month == acuan.month;
  }

  Future<void> _pilihRentang() async {
    await tampilkanLembar(
      context,
      Lembar(
        judul: 'Rentang aktivitas',
        anak: Column(
          children: [
            for (final opsi in const ['Bulan ini', 'Bulan lalu', 'Semua'])
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: InkWell(
                  onTap: () {
                    setState(
                      () => _rentang = const [
                        'Bulan ini',
                        'Bulan lalu',
                        'Semua',
                      ].indexOf(opsi),
                    );
                    Navigator.pop(context);
                  },
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 15,
                    ),
                    decoration: BoxDecoration(
                      color: _labelRentang == opsi
                          ? AppColors.ink
                          : AppColors.soft,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        Text(
                          opsi,
                          style: appText(
                            12,
                            weight: 600,
                            color: _labelRentang == opsi
                                ? AppColors.surface
                                : AppColors.ink,
                          ),
                        ),
                        const Spacer(),
                        if (_labelRentang == opsi)
                          const Icon(
                            Icons.check_rounded,
                            size: 17,
                            color: AppColors.lime,
                          ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _bukaDetail(int kontakId) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => DetailKontakPage(kontakId: kontakId)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final query = _query.trim().toLowerCase();

    final aktivitas = state.aktivitas
        .where((item) {
          if (!_cocokBulan(item.tanggal, state)) return false;
          if (query.isEmpty) return true;
          return item.namaKontak.toLowerCase().contains(query) ||
              item.keterangan.toLowerCase().contains(query);
        })
        .take(5)
        .toList();

    return SafeArea(
      top: false,
      bottom: false,
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.zero,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  KartuSaldo(
                    saldo: state.saldoBersih,
                    onTerima: () => tampilkanLembar(
                      context,
                      const FormPembayaranSheet(tipe: TipeCatatan.piutang),
                    ),
                    onBayar: () => tampilkanLembar(
                      context,
                      const FormPembayaranSheet(tipe: TipeCatatan.utang),
                    ),
                    onCatat: () =>
                        tampilkanLembar(context, const FormCatatanSheet()),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        KolomCari(
                          controller: _cari,
                          hint: 'Cari kontak atau keterangan',
                          onChanged: (nilai) => setState(() => _query = nilai),
                          onClear: () {
                            _cari.clear();
                            setState(() => _query = '');
                          },
                        ),
                        const SizedBox(height: 22),
                        SectionHeader(
                          title: 'Aktivitas',
                          trailing: _labelRentang,
                          onTrailingTap: _pilihRentang,
                        ),
                        const SizedBox(height: 6),
                        if (aktivitas.isEmpty)
                          StateKosong(
                            judul: query.isEmpty
                                ? 'Belum ada aktivitas'
                                : 'Tidak ditemukan',
                            pesan: query.isEmpty
                                ? 'Catat piutang atau utang pertamamu lewat tombol Catat.'
                                : 'Coba kata kunci lain atau ubah rentang aktivitas.',
                            icon: Icons.receipt_long_outlined,
                            aksi: query.isEmpty
                                ? null
                                : TextButton(
                                    onPressed: () {
                                      _cari.clear();
                                      setState(() => _query = '');
                                    },
                                    child: Text(
                                      'Hapus pencarian',
                                      style: appText(11, weight: 600),
                                    ),
                                  ),
                          )
                        else
                          for (final item in aktivitas)
                            _BarisAktivitas(
                              aktivitas: item,
                              grafik: seriSaldoKontak(
                                catatan: state.catatanKontak(item.kontakId),
                                mulai: mulaiRentang('1M', state.hariIni),
                                sampai: state.hariIni,
                              ).map((titik) => titik.nilai.toDouble()).toList(),
                              onTap: () => _bukaDetail(item.kontakId),
                            ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
            child: _KartuRingkasan(state: state, onTap: widget.onBukaLaporan),
          ),
        ],
      ),
    );
  }
}

class _BarisAktivitas extends StatelessWidget {
  const _BarisAktivitas({
    required this.aktivitas,
    required this.grafik,
    required this.onTap,
  });

  final Aktivitas aktivitas;
  final List<double> grafik;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final masuk =
        aktivitas.jenis == JenisAktivitas.catatPiutang ||
        aktivitas.jenis == JenisAktivitas.terimaPembayaran;
    final warna = masuk ? AppColors.green : AppColors.red;
    final label = switch (aktivitas.jenis) {
      JenisAktivitas.catatPiutang => 'Piutang',
      JenisAktivitas.catatUtang => 'Utang',
      JenisAktivitas.terimaPembayaran => 'Pembayaran',
      JenisAktivitas.bayarUtang => 'Bayar utang',
    };

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
        child: Row(
          children: [
            AvatarInisial(
              nama: aktivitas.namaKontak,
              size: 40,
              radius: 12,
              background: warnaAvatar(aktivitas.kontakId),
              foreground: AppColors.surface,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    aktivitas.namaKontak,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: appText(13, weight: 600),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '$label${aktivitas.lunas ? ' · Lunas' : ''} · ${formatTanggalPendek(aktivitas.tanggal)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: appText(10, color: AppColors.muted),
                  ),
                ],
              ),
            ),
            if (grafik.length > 1)
              Sparkline(nilai: grafik, warna: warna, lebar: 40, tinggi: 20),
            const SizedBox(width: 10),
            SizedBox(
              width: 92,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: Text(
                      formatRupiahSigned(
                        masuk ? aktivitas.jumlah : -aktivitas.jumlah,
                      ),
                      maxLines: 1,
                      style: appText(12, weight: 600),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(label, style: appText(9, weight: 500, color: warna)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _KartuRingkasan extends StatelessWidget {
  const _KartuRingkasan({required this.state, required this.onTap});

  final AppState state;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final seri = seriSaldoKontak(
      catatan: state.semuaCatatan,
      mulai: mulaiRentang('1M', state.hariIni),
      sampai: state.hariIni,
    ).map((titik) => titik.nilai.toDouble()).toList();

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: const BoxDecoration(
                color: AppColors.dark,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Text(
                'Rp',
                style: appText(12, weight: 700, color: AppColors.lime),
              ),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Total piutang', style: appText(11.5, weight: 600)),
                  const SizedBox(height: 2),
                  Text(
                    state.jumlahTerlambat == 0
                        ? '${state.jumlahCatatanAktif} catatan aktif'
                        : '${state.jumlahTerlambat} terlambat',
                    style: appText(
                      9,
                      color: state.jumlahTerlambat == 0
                          ? AppColors.muted
                          : AppColors.red,
                    ),
                  ),
                ],
              ),
            ),
            Sparkline(
              nilai: seri,
              warna: AppColors.green,
              lebar: 52,
              tinggi: 22,
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  formatRupiah(state.totalPiutang),
                  style: appText(12, weight: 600),
                ),
                const SizedBox(height: 2),
                Text(
                  'Lihat laporan',
                  style: appText(9, weight: 500, color: AppColors.muted),
                ),
              ],
            ),
            const SizedBox(width: 2),
            const Icon(
              Icons.chevron_right_rounded,
              size: 17,
              color: AppColors.muted,
            ),
          ],
        ),
      ),
    );
  }
}
