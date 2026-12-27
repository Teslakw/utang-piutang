import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.trailing,
    this.onTrailingTap,
    this.trailingIcon = Icons.keyboard_arrow_down_rounded,
  });

  final String title;
  final String? trailing;
  final VoidCallback? onTrailingTap;
  final IconData? trailingIcon;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: appText(15, weight: 600),
          ),
        ),
        if (trailing != null) ...[
          const SizedBox(width: 8),
          InkWell(
            onTap: onTrailingTap,
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
              child: Row(
                children: [
                  Text(
                    trailing!,
                    style: appText(11, weight: 500, color: AppColors.muted),
                  ),
                  if (trailingIcon != null) ...[
                    const SizedBox(width: 2),
                    Icon(trailingIcon, size: 16, color: AppColors.muted),
                  ],
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class CircleButton extends StatelessWidget {
  const CircleButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.background = AppColors.surface,
    this.foreground = AppColors.ink,
    this.size = 42,
    this.iconSize = 19,
    this.tooltip,
  });

  final IconData icon;
  final VoidCallback onTap;
  final Color background;
  final Color foreground;
  final double size;
  final double iconSize;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final tombol = Material(
      color: background,
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: size,
          height: size,
          child: Icon(icon, size: iconSize, color: foreground),
        ),
      ),
    );

    if (tooltip == null) return tombol;
    return Tooltip(message: tooltip!, child: tombol);
  }
}

class PillButton extends StatelessWidget {
  const PillButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.background = AppColors.ink,
    this.foreground = AppColors.surface,
    this.height = 54,
  });

  final String label;
  final VoidCallback onTap;
  final IconData? icon;
  final Color background;
  final Color foreground;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: background,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: SizedBox(
          height: height,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(label, style: appText(13, weight: 600, color: foreground)),
              if (icon != null) ...[
                const SizedBox(width: 8),
                Icon(icon, size: 16, color: foreground),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class AvatarInisial extends StatelessWidget {
  const AvatarInisial({
    super.key,
    required this.nama,
    this.size = 44,
    this.radius = 14,
    this.background = AppColors.soft,
    this.foreground = AppColors.ink,
  });

  final String nama;
  final double size;
  final double radius;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    final bagian = nama.trim().split(RegExp(r'\s+'));
    final inisial = bagian.length > 1
        ? '${bagian[0][0]}${bagian[1][0]}'.toUpperCase()
        : (bagian.first.isEmpty ? '?' : bagian.first[0].toUpperCase());

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(radius),
      ),
      alignment: Alignment.center,
      child: Text(
        inisial,
        style: appText(size * 0.32, weight: 700, color: foreground),
      ),
    );
  }
}

class StateKosong extends StatelessWidget {
  const StateKosong({
    super.key,
    required this.judul,
    required this.pesan,
    this.icon = Icons.inbox_outlined,
    this.aksi,
  });

  final String judul;
  final String pesan;
  final IconData icon;
  final Widget? aksi;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: const BoxDecoration(
              color: AppColors.soft,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: AppColors.muted, size: 24),
          ),
          const SizedBox(height: 14),
          Text(
            judul,
            style: appText(14, weight: 600),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            pesan,
            style: appText(11, color: AppColors.muted, height: 1.5),
            textAlign: TextAlign.center,
          ),
          if (aksi != null) ...[const SizedBox(height: 16), aksi!],
        ],
      ),
    );
  }
}

class BadgeLembut extends StatelessWidget {
  const BadgeLembut({
    super.key,
    required this.label,
    this.background = AppColors.soft,
    this.foreground = AppColors.ink,
    this.icon,
  });

  final String label;
  final Color background;
  final Color foreground;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 11, color: foreground),
            const SizedBox(width: 4),
          ],
          Text(label, style: appText(9.5, weight: 600, color: foreground)),
        ],
      ),
    );
  }
}
