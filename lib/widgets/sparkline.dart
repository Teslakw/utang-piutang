import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class Sparkline extends StatelessWidget {
  const Sparkline({
    super.key,
    required this.nilai,
    required this.warna,
    this.lebar = 46,
    this.tinggi = 24,
  });

  final List<double> nilai;
  final Color warna;
  final double lebar;
  final double tinggi;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(lebar, tinggi),
      painter: _SparklinePainter(nilai: nilai, warna: warna),
    );
  }
}

class _SparklinePainter extends CustomPainter {
  const _SparklinePainter({required this.nilai, required this.warna});

  final List<double> nilai;
  final Color warna;

  @override
  void paint(Canvas canvas, Size size) {
    if (nilai.length < 2) return;

    final minimum = nilai.reduce((a, b) => a < b ? a : b);
    final maksimum = nilai.reduce((a, b) => a > b ? a : b);
    final rentang = (maksimum - minimum).abs() < 0.001
        ? 1.0
        : maksimum - minimum;

    final titik = <Offset>[];
    for (var i = 0; i < nilai.length; i++) {
      final x = size.width * i / (nilai.length - 1);
      final y =
          size.height -
          2 -
          ((nilai[i] - minimum) / rentang) * (size.height - 4);
      titik.add(Offset(x, y));
    }

    final path = Path()..moveTo(titik.first.dx, titik.first.dy);
    for (var i = 0; i < titik.length - 1; i++) {
      final sekarang = titik[i];
      final berikut = titik[i + 1];
      final tengah = Offset(
        (sekarang.dx + berikut.dx) / 2,
        (sekarang.dy + berikut.dy) / 2,
      );
      path.quadraticBezierTo(sekarang.dx, sekarang.dy, tengah.dx, tengah.dy);
    }
    path.lineTo(titik.last.dx, titik.last.dy);

    canvas.drawPath(
      path,
      Paint()
        ..color = warna
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round,
    );

    canvas.drawCircle(titik.last, 2.2, Paint()..color = warna);
  }

  @override
  bool shouldRepaint(_SparklinePainter oldDelegate) {
    return oldDelegate.nilai != nilai || oldDelegate.warna != warna;
  }
}

class GarisTipis extends StatelessWidget {
  const GarisTipis({super.key, this.warna = AppColors.line});

  final Color warna;

  @override
  Widget build(BuildContext context) {
    return Container(height: 1, color: warna);
  }
}
