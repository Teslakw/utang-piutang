import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../logic/format.dart';
import '../logic/grafik.dart';
import '../theme/app_theme.dart';

class SaldoChart extends StatelessWidget {
  const SaldoChart({
    super.key,
    required this.titik,
    required this.activeIndex,
    required this.onChanged,
    this.warna = AppColors.green,
  });

  final List<TitikGrafik> titik;
  final int activeIndex;
  final ValueChanged<int> onChanged;
  final Color warna;

  @override
  Widget build(BuildContext context) {
    if (titik.length < 2) {
      return SizedBox(
        height: 240,
        child: Center(
          child: Text(
            'Belum ada riwayat untuk rentang ini.',
            style: appText(11, color: AppColors.muted),
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, batas) {
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (detail) =>
              _pilih(detail.localPosition.dx, batas.maxWidth),
          onHorizontalDragUpdate: (detail) =>
              _pilih(detail.localPosition.dx, batas.maxWidth),
          child: CustomPaint(
            size: Size(batas.maxWidth, 252),
            painter: _SaldoChartPainter(
              titik: titik,
              activeIndex: activeIndex.clamp(0, titik.length - 1),
              warna: warna,
            ),
          ),
        );
      },
    );
  }

  void _pilih(double dx, double lebar) {
    const labelKanan = 36.0;
    final lebarPlot = math.max(lebar - labelKanan, 1.0);
    final rasio = (dx / lebarPlot).clamp(0.0, 1.0);
    final index = (rasio * (titik.length - 1)).round();
    onChanged(index);
  }
}

class _SaldoChartPainter extends CustomPainter {
  _SaldoChartPainter({
    required this.titik,
    required this.activeIndex,
    required this.warna,
  });

  final List<TitikGrafik> titik;
  final int activeIndex;
  final Color warna;

  static const _labelKanan = 36.0;
  static const _atas = 58.0;
  static const _bawah = 26.0;

  @override
  void paint(Canvas canvas, Size size) {
    if (titik.length < 2) return;

    final nilai = titik.map((item) => item.nilai.toDouble()).toList();
    var minimum = nilai.reduce(math.min);
    var maksimum = nilai.reduce(math.max);

    if ((maksimum - minimum).abs() < 1) {
      minimum -= 25000;
      maksimum += 25000;
    }

    final rentang = maksimum - minimum;
    final padding = rentang * 0.12;
    minimum = minimum >= 0 ? math.max(0, minimum - padding) : minimum - padding;
    maksimum = maksimum <= 0
        ? math.min(0, maksimum + padding)
        : maksimum + padding;

    final lebarPlot = size.width - _labelKanan;
    final tinggiPlot = size.height - _atas - _bawah;

    double posisiY(double angka) {
      return _atas +
          (1 - (angka - minimum) / (maksimum - minimum)) * tinggiPlot;
    }

    double posisiX(int index) {
      return lebarPlot * index / (titik.length - 1);
    }

    _gambarGrid(canvas, size, lebarPlot, minimum, maksimum, posisiY);

    final poin = <Offset>[
      for (var i = 0; i < titik.length; i++)
        Offset(posisiX(i), posisiY(titik[i].nilai.toDouble())),
    ];

    final path = Path()..moveTo(poin.first.dx, poin.first.dy);
    for (var i = 0; i < poin.length - 1; i++) {
      final sekarang = poin[i];
      final berikut = poin[i + 1];
      final tengah = Offset(
        (sekarang.dx + berikut.dx) / 2,
        (sekarang.dy + berikut.dy) / 2,
      );
      path.quadraticBezierTo(sekarang.dx, sekarang.dy, tengah.dx, tengah.dy);
    }
    path.lineTo(poin.last.dx, poin.last.dy);

    canvas.drawPath(
      path,
      Paint()
        ..color = warna
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round,
    );

    _gambarLabelBawah(canvas, size, lebarPlot);
    _gambarCrosshair(canvas, size, poin, lebarPlot);
  }

  void _gambarGrid(
    Canvas canvas,
    Size size,
    double lebarPlot,
    double minimum,
    double maksimum,
    double Function(double) posisiY,
  ) {
    final cat = Paint()
      ..color = AppColors.line
      ..strokeWidth = 1;

    const jumlah = 4;
    for (var i = 0; i <= jumlah; i++) {
      final nilai = minimum + (maksimum - minimum) * i / jumlah;
      final y = posisiY(nilai);
      _garisPutus(canvas, Offset(0, y), Offset(lebarPlot, y), cat);

      final teks = _buatTeks(
        _ringkasNilai(nilai),
        appText(8.5, color: AppColors.muted, weight: 500),
      );
      teks.paint(
        canvas,
        Offset(size.width - teks.width - 2, y - teks.height / 2),
      );
    }
  }

  String _ringkasNilai(double nilai) {
    if (nilai.abs() >= 1000000) {
      final juta = nilai / 1000000;
      return '${juta.toStringAsFixed(juta >= 10 ? 0 : 1)} jt';
    }
    if (nilai.abs() >= 1000) {
      return '${(nilai / 1000).round()} rb';
    }
    return nilai.round().toString();
  }

  void _gambarLabelBawah(Canvas canvas, Size size, double lebarPlot) {
    final indexLabel = <int>{
      0,
      titik.length ~/ 4,
      titik.length ~/ 2,
      titik.length * 3 ~/ 4,
      titik.length - 1,
    };
    var terakhir = -100.0;

    for (final index in indexLabel) {
      final tp = _buatTeks(
        formatTanggalPendek(titik[index].tanggal),
        appText(8.5, color: AppColors.muted, weight: 500),
      );
      final x = (lebarPlot * index / (titik.length - 1) - tp.width / 2)
          .clamp(0.0, lebarPlot - tp.width)
          .toDouble();
      if ((x - terakhir).abs() < 20) continue;
      tp.paint(canvas, Offset(x, size.height - tp.height));
      terakhir = x;
    }
  }

  void _gambarCrosshair(
    Canvas canvas,
    Size size,
    List<Offset> poin,
    double lebarPlot,
  ) {
    final posisi = poin[activeIndex];
    final cat = Paint()
      ..color = AppColors.ink.withValues(alpha: 0.25)
      ..strokeWidth = 1;

    _garisPutus(
      canvas,
      Offset(posisi.dx, _atas),
      Offset(posisi.dx, size.height - _bawah),
      cat,
    );

    canvas.drawCircle(posisi, 5, Paint()..color = AppColors.surface);
    canvas.drawCircle(posisi, 3.5, Paint()..color = warna);

    _gambarTooltip(canvas, size, posisi, titik[activeIndex], lebarPlot);
  }

  void _gambarTooltip(
    Canvas canvas,
    Size size,
    Offset posisi,
    TitikGrafik data,
    double lebarPlot,
  ) {
    final isi = _buatTeks(
      'Saldo bersih',
      appText(8, color: AppColors.muted, weight: 500),
    );
    final nilai = _buatTeks(
      formatRupiah(data.nilai),
      appText(11.5, color: AppColors.surface, weight: 600),
    );
    final tanggal = _buatTeks(
      formatTanggalPendek(data.tanggal),
      appText(8, color: AppColors.muted, weight: 500),
    );

    const padding = 9.0;
    final lebar = math.max(
      math.max(isi.width, nilai.width) + padding * 2,
      tanggal.width + padding * 2,
    );
    final tinggi = isi.height + nilai.height + tanggal.height + padding * 2 + 4;

    final x = (posisi.dx - lebar / 2)
        .clamp(0.0, math.max(0.0, lebarPlot - lebar))
        .toDouble();
    final y = (posisi.dy - tinggi - 14)
        .clamp(0.0, math.max(0.0, size.height - tinggi))
        .toDouble();

    final kotak = RRect.fromRectAndRadius(
      Rect.fromLTWH(x, y, lebar, tinggi),
      const Radius.circular(10),
    );
    canvas.drawRRect(kotak, Paint()..color = AppColors.dark);

    isi.paint(canvas, Offset(x + padding, y + padding - 2));
    nilai.paint(canvas, Offset(x + padding, y + padding + isi.height - 2));
    tanggal.paint(
      canvas,
      Offset(x + padding, y + tinggi - padding - tanggal.height + 2),
    );
  }

  void _garisPutus(Canvas canvas, Offset awal, Offset akhir, Paint cat) {
    const panjang = 4.0;
    const jarak = 4.0;
    final total = (akhir - awal).distance;
    if (total == 0) return;

    final arah = (akhir - awal) / total;
    var jalan = 0.0;

    while (jalan < total) {
      final selesai = math.min(jalan + panjang, total);
      canvas.drawLine(awal + arah * jalan, awal + arah * selesai, cat);
      jalan += panjang + jarak;
    }
  }

  TextPainter _buatTeks(String teks, TextStyle gaya) {
    return TextPainter(
      text: TextSpan(text: teks, style: gaya),
      textDirection: TextDirection.ltr,
    )..layout();
  }

  @override
  bool shouldRepaint(_SaldoChartPainter oldDelegate) {
    return oldDelegate.titik != titik ||
        oldDelegate.activeIndex != activeIndex ||
        oldDelegate.warna != warna;
  }
}
