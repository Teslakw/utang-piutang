import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class AppBottomNav extends StatelessWidget {
  const AppBottomNav({
    super.key,
    required this.activeIndex,
    required this.onSelect,
    required this.onCatat,
  });

  /// 0 beranda, 1 kontak, 2 laporan, 3 pengaturan.
  final int activeIndex;
  final ValueChanged<int> onSelect;
  final VoidCallback onCatat;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.line, width: 1)),
      ),
      padding: EdgeInsets.only(
        left: 10,
        right: 10,
        top: 6,
        bottom: 5 + MediaQuery.paddingOf(context).bottom,
      ),
      child: Row(
        children: [
          _Item(
            icon: Icons.grid_view_rounded,
            label: 'Beranda',
            aktif: activeIndex == 0,
            onTap: () => onSelect(0),
          ),
          _Item(
            icon: Icons.people_alt_outlined,
            label: 'Kontak',
            aktif: activeIndex == 1,
            onTap: () => onSelect(1),
          ),
          _TombolTengah(onTap: onCatat),
          _Item(
            icon: Icons.bar_chart_rounded,
            label: 'Laporan',
            aktif: activeIndex == 2,
            onTap: () => onSelect(2),
          ),
          _Item(
            icon: Icons.tune_rounded,
            label: 'Atur',
            aktif: activeIndex == 3,
            onTap: () => onSelect(3),
          ),
        ],
      ),
    );
  }
}

class _Item extends StatelessWidget {
  const _Item({
    required this.icon,
    required this.label,
    required this.aktif,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool aktif;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final warna = aktif ? AppColors.ink : AppColors.muted;

    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 20, color: warna),
              const SizedBox(height: 4),
              Text(
                label,
                style: appText(8.5, weight: aktif ? 600 : 500, color: warna),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TombolTengah extends StatelessWidget {
  const _TombolTengah({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Center(
        heightFactor: 1,
        child: Tooltip(
          message: 'Catat transaksi',
          child: Material(
            color: AppColors.black,
            shape: const CircleBorder(),
            child: InkWell(
              onTap: onTap,
              customBorder: const CircleBorder(),
              child: SizedBox(
                width: 40,
                height: 40,
                child: Icon(Icons.add_rounded, size: 21, color: AppColors.lime),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
