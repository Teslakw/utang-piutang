import 'dart:ui';

import 'package:flutter/material.dart';

import '../logic/format.dart';
import '../theme/app_theme.dart';

class KartuSaldo extends StatelessWidget {
  const KartuSaldo({
    super.key,
    required this.saldo,
    required this.onTerima,
    required this.onBayar,
    required this.onCatat,
  });

  final int saldo;
  final VoidCallback onTerima;
  final VoidCallback onBayar;
  final VoidCallback onCatat;

  @override
  Widget build(BuildContext context) {
    final atas = MediaQuery.paddingOf(context).top;

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(30)),
      child: Container(
        color: AppColors.dark,
        child: Stack(
          children: [
            Positioned.fill(
              child: IgnorePointer(
                child: CustomPaint(painter: _LingkaranLatar()),
              ),
            ),
            Positioned(
              left: -60,
              right: -60,
              bottom: -70,
              height: 220,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    colors: [
                      AppColors.lime.withValues(alpha: 0.10),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(18, atas + 18, 18, 22),
              child: Column(
                children: [
                  Text(
                    'Saldo bersih',
                    style: appText(10, weight: 500, color: Colors.white60),
                  ),
                  const SizedBox(height: 10),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      formatRupiah(saldo),
                      style: appText(
                        31,
                        weight: 600,
                        color: AppColors.surface,
                        letterSpacing: -1.1,
                      ),
                    ),
                  ),
                  const SizedBox(height: 26),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                      child: Container(
                        height: 100,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Colors.white.withValues(alpha: 0.10),
                              Colors.white.withValues(alpha: 0.04),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.12),
                          ),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Row(
                          children: [
                            _Aksi(
                              icon: Icons.south_west_rounded,
                              label: 'Terima',
                              onTap: onTerima,
                            ),
                            _Aksi(
                              icon: Icons.north_east_rounded,
                              label: 'Bayar',
                              onTap: onBayar,
                            ),
                            _Aksi(
                              icon: Icons.published_with_changes_rounded,
                              label: 'Catat',
                              onTap: onCatat,
                              utama: true,
                            ),
                          ],
                        ),
                      ),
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

class _Aksi extends StatelessWidget {
  const _Aksi({
    required this.icon,
    required this.label,
    required this.onTap,
    this.utama = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool utama;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: utama ? 54 : 44,
              height: utama ? 54 : 44,
              decoration: BoxDecoration(
                color: utama
                    ? AppColors.lime
                    : Colors.white.withValues(alpha: 0.14),
                shape: BoxShape.circle,
                border: utama
                    ? null
                    : Border.all(color: Colors.white.withValues(alpha: 0.10)),
              ),
              child: Icon(
                icon,
                size: utama ? 24 : 21,
                color: utama ? AppColors.ink : AppColors.surface,
              ),
            ),
            const SizedBox(height: 7),
            Text(
              label,
              style: appText(11, weight: 500, color: AppColors.surface),
            ),
          ],
        ),
      ),
    );
  }
}

class _LingkaranLatar extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final pusat = Offset(size.width * 0.86, -size.height * 0.05);
    final cat = Paint()
      ..color = Colors.white.withValues(alpha: 0.05)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    for (var i = 1; i <= 5; i++) {
      canvas.drawCircle(pusat, size.width * 0.12 * i, cat);
    }
  }

  @override
  bool shouldRepaint(_LingkaranLatar oldDelegate) => false;
}
