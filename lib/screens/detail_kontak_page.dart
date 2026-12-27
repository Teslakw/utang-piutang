import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../logic/format.dart';
import '../logic/grafik.dart';
import '../logic/utang_piutang.dart';
import '../models/catatan.dart';
import '../models/kontak.dart';
import '../services/whatsapp_service.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/saldo_chart.dart';
import '../widgets/sheets.dart';

class DetailKontakPage extends StatefulWidget {
  const DetailKontakPage({super.key, required this.kontakId});

  final int kontakId;

  @override
  State<DetailKontakPage> createState() => _DetailKontakPageState();
}

class _DetailKontakPageState extends State<DetailKontakPage> {
  String _rentang = '1M';
  int _aktif = 999;

  Future<void> _ubahKontak(Kontak kontak) async {
    final dihapus = await tampilkanLembar<bool>(
      context,
      TambahKontakSheet(kontak: kontak),
    );
    // Kontak sudah dihapus, jadi halaman detail ikut ditutup.
    if (dihapus == true && mounted) Navigator.pop(context);
  }

  Future<void> _ingatkanWhatsApp(Kontak kontak, int sisaPiutang) async {
    final pesan = await kirimPengingatWhatsApp(
      nama: kontak.nama,
      telepon: kontak.telepon,
      sisaPiutang: sisaPiutang,
    );
    if (pesan != null && mounted) tampilkanPesan(context, pesan);
  }

  Widget _bingkai(Widget anak) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
        systemNavigationBarColor: AppColors.surface,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: anak,
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final kontak = state.kontakById(widget.kontakId);

    if (kontak == null) {
      return _bingkai(
        Scaffold(
          body: SafeArea(
            child: Center(
              child: StateKosong(
                judul: 'Kontak tidak ditemukan',
                pesan: 'Kontak mungkin sudah dihapus.',
                aksi: TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text('Kembali', style: appText(11, weight: 600)),
                ),
              ),
            ),
          ),
        ),
      );
    }

    final catatan = state.catatanKontak(widget.kontakId);
    final titik = seriSaldoKontak(
      catatan: catatan,
      mulai: mulaiRentang(_rentang, state.hariIni),
      sampai: state.hariIni,
    );
    final posisi = _aktif.clamp(0, titik.length - 1);
    final terlambat = catatan
        .where(
          (item) =>
              tentukanStatus(catatan: item, hariIni: state.hariIni) ==
              StatusCatatan.terlambat,
        )
        .length;

    return _bingkai(
      Scaffold(
        body: SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 40),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    CircleButton(
                      icon: Icons.arrow_back_rounded,
                      tooltip: 'Kembali',
                      onTap: () => Navigator.pop(context),
                    ),
                    Expanded(
                      child: Column(
                        children: [
                          Text(
                            kontak.nama,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: appText(15, weight: 600),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${catatan.length} catatan · $terlambat terlambat',
                            style: appText(9.5, color: AppColors.muted),
                          ),
                        ],
                      ),
                    ),
                    CircleButton(
                      icon: state.isFavorit(kontak.id)
                          ? Icons.star_rounded
                          : Icons.star_border_rounded,
                      tooltip: state.isFavorit(kontak.id)
                          ? 'Hapus dari favorit'
                          : 'Simpan ke favorit',
                      foreground: state.isFavorit(kontak.id)
                          ? AppColors.ink
                          : AppColors.muted,
                      background: state.isFavorit(kontak.id)
                          ? AppColors.lime
                          : AppColors.surface,
                      onTap: () => state.toggleFavorit(kontak.id),
                    ),
                    const SizedBox(width: 8),
                    CircleButton(
                      icon: Icons.edit_outlined,
                      tooltip: 'Ubah kontak',
                      onTap: () => _ubahKontak(kontak),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.dark,
                    borderRadius: BorderRadius.circular(28),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            'Saldo bersih',
                            style: appText(9.5, color: Colors.white60),
                          ),
                          const Spacer(),
                          BadgeLembut(
                            label: '${catatan.length} catatan',
                            background: AppColors.lime,
                            foreground: AppColors.ink,
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          formatRupiahSigned(state.saldoKontak(kontak.id)),
                          style: appText(
                            25,
                            weight: 600,
                            color: AppColors.surface,
                            letterSpacing: -0.8,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      // Kalimat status supaya jelas siapa berutang ke siapa.
                      Text(
                        _kalimatStatus(state.saldoKontak(kontak.id)),
                        style: appText(10.5, color: Colors.white70),
                      ),
                      const SizedBox(height: 12),
                      // Rincian: piutang dan utang dicatat terpisah,
                      // saldo bersih di atas = sisa piutang - sisa utang.
                      Row(
                        children: [
                          Expanded(
                            child: _RincianSaldo(
                              judul: 'Piutang (dia ke kamu)',
                              nilai: totalSisa(catatan, TipeCatatan.piutang),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _RincianSaldo(
                              judul: 'Utang (kamu ke dia)',
                              nilai: totalSisa(catatan, TipeCatatan.utang),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    for (final label in const [
                      '1D',
                      '1W',
                      '1M',
                      '3M',
                      '6M',
                      '1Y',
                    ])
                      _TabRentang(
                        label: label,
                        aktif: _rentang == label,
                        onTap: () => setState(() {
                          _rentang = label;
                          _aktif = 999;
                        }),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.fromLTRB(10, 8, 4, 4),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Column(
                    children: [
                      SaldoChart(
                        titik: titik,
                        activeIndex: posisi,
                        onChanged: (index) => setState(() => _aktif = index),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: PillButton(
                        label: 'Bayar',
                        height: 50,
                        icon: Icons.north_east_rounded,
                        background: AppColors.surface,
                        foreground: AppColors.ink,
                        onTap: () => tampilkanLembar(
                          context,
                          FormPembayaranSheet(
                            tipe: TipeCatatan.utang,
                            kontakAwal: kontak.id,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: PillButton(
                        label: 'Tagih',
                        height: 50,
                        icon: Icons.south_west_rounded,
                        background: AppColors.lime,
                        foreground: AppColors.ink,
                        onTap: () => tampilkanLembar(
                          context,
                          FormPembayaranSheet(
                            tipe: TipeCatatan.piutang,
                            kontakAwal: kontak.id,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                if (kontak.telepon.isNotEmpty &&
                    totalSisa(catatan, TipeCatatan.piutang) > 0) ...[
                  const SizedBox(height: 10),
                  PillButton(
                    label: 'Ingatkan via WhatsApp',
                    height: 46,
                    icon: Icons.chat_outlined,
                    background: AppColors.surface,
                    foreground: AppColors.ink,
                    onTap: () => _ingatkanWhatsApp(
                      kontak,
                      totalSisa(catatan, TipeCatatan.piutang),
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                SectionHeader(
                  title: 'Catatan',
                  trailing: 'Tambah',
                  trailingIcon: null,
                  onTrailingTap: () => tampilkanLembar(
                    context,
                    FormCatatanSheet(kontakAwal: kontak.id),
                  ),
                ),
                const SizedBox(height: 8),
                if (catatan.isEmpty)
                  const StateKosong(
                    judul: 'Belum ada catatan',
                    pesan: 'Catat piutang atau utang pertama untuk kontak ini.',
                    icon: Icons.receipt_long_outlined,
                  )
                else
                  // Ketuk catatan untuk mengubah atau menghapusnya.
                  for (final item in catatan)
                    GestureDetector(
                      onTap: () => tampilkanLembar(
                        context,
                        FormCatatanSheet(catatanAwal: item),
                      ),
                      child: _BarisCatatan(catatan: item),
                    ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TabRentang extends StatelessWidget {
  const _TabRentang({
    required this.label,
    required this.aktif,
    required this.onTap,
  });

  final String label;
  final bool aktif;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: aktif ? AppColors.ink : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: appText(
            9.5,
            weight: 600,
            color: aktif ? AppColors.surface : AppColors.muted,
          ),
        ),
      ),
    );
  }
}

class _BarisCatatan extends StatelessWidget {
  const _BarisCatatan({required this.catatan});

  final Catatan catatan;

  @override
  Widget build(BuildContext context) {
    final state = context.read<AppState>();
    final status = tentukanStatus(catatan: catatan, hariIni: state.hariIni);
    final piutang = catatan.tipe == TipeCatatan.piutang;
    final warna = piutang ? AppColors.green : AppColors.red;

    final statusTeks = switch (status) {
      StatusCatatan.lunas => 'Lunas',
      StatusCatatan.terlambat => 'Terlambat',
      StatusCatatan.berjalan =>
        catatan.terbayar > 0
            ? 'Sisa ${formatRupiah(catatan.sisa)}'
            : 'Berjalan',
    };

    final warnaStatus = switch (status) {
      StatusCatatan.lunas => AppColors.green,
      StatusCatatan.terlambat => AppColors.red,
      StatusCatatan.berjalan => AppColors.muted,
    };

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: warna.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              piutang ? Icons.south_west_rounded : Icons.north_east_rounded,
              size: 17,
              color: warna,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  catatan.keterangan.isEmpty
                      ? 'Tanpa keterangan'
                      : catatan.keterangan,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: appText(11.5, weight: 600),
                ),
                const SizedBox(height: 3),
                Text(
                  '${catatan.tipe.label} · ${formatTanggalPendek(catatan.tanggal)}'
                  '${catatan.jatuhTempo == null ? '' : ' · ${labelJatuhTempo(catatan.jatuhTempo, state.hariIni)}'}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: appText(9, color: AppColors.muted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                formatRupiah(catatan.jumlah),
                style: appText(11.5, weight: 600),
              ),
              const SizedBox(height: 2),
              Text(
                statusTeks,
                style: appText(9, weight: 500, color: warnaStatus),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Menerjemahkan saldo bersih ke kalimat biasa.
/// Positif = kontak berutang ke kita (piutang), negatif = kita berutang.
String _kalimatStatus(int saldo) {
  if (saldo > 0) return 'Dia masih berutang ke kamu ${formatRupiah(saldo)}';
  if (saldo < 0) return 'Kamu masih berutang ke dia ${formatRupiah(-saldo)}';
  return 'Semua sudah lunas, tidak ada yang berutang';
}

/// Kotak kecil berisi satu angka rincian (sisa piutang atau sisa utang).
class _RincianSaldo extends StatelessWidget {
  const _RincianSaldo({required this.judul, required this.nilai});

  final String judul;
  final int nilai;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(judul, style: appText(9, color: Colors.white60)),
          const SizedBox(height: 2),
          Text(
            nilai == 0 ? 'Lunas' : formatRupiah(nilai),
            style: appText(12, weight: 600, color: AppColors.surface),
          ),
        ],
      ),
    );
  }
}
