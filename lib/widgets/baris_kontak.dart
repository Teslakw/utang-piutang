import 'package:flutter/material.dart';

import '../logic/format.dart';
import '../models/catatan.dart';
import '../theme/app_theme.dart';
import 'common.dart';
import 'sparkline.dart';

class BarisKontak extends StatelessWidget {
  const BarisKontak({
    super.key,
    required this.ringkasan,
    required this.grafik,
    required this.onTap,
  });

  final RingkasanKontak ringkasan;
  final List<double> grafik;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final saldo = ringkasan.saldo;
    final warna = saldo > 0
        ? AppColors.green
        : saldo < 0
        ? AppColors.red
        : AppColors.muted;
    final label = saldo > 0
        ? 'Piutang'
        : saldo < 0
        ? 'Utang'
        : 'Lunas';

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
        child: Row(
          children: [
            AvatarInisial(
              nama: ringkasan.kontak.nama,
              size: 40,
              radius: 12,
              background: warnaAvatar(ringkasan.kontak.id),
              foreground: AppColors.surface,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          ringkasan.kontak.nama,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: appText(13, weight: 600),
                        ),
                      ),
                      if (ringkasan.kontak.favorit) ...[
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.star_rounded,
                          size: 14,
                          color: AppColors.ink,
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '$label · ${ringkasan.jumlahCatatan} catatan',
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
                      formatRupiahSigned(saldo),
                      maxLines: 1,
                      style: appText(12, weight: 600, color: AppColors.ink),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    ringkasan.jumlahTerlambat > 0
                        ? '${ringkasan.jumlahTerlambat} terlambat'
                        : 'Aktif',
                    style: appText(
                      9,
                      weight: 500,
                      color: ringkasan.jumlahTerlambat > 0
                          ? AppColors.red
                          : AppColors.muted,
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
