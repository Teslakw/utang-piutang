import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Satu sumber warna. Aksen lime hanya dipakai untuk aksi utama dan sorotan.
class AppColors {
  const AppColors._();

  static const bg = Color(0xFFF5F5F5);
  static const surface = Color(0xFFFFFFFF);
  static const ink = Color(0xFF111110);
  static const dark = Color(0xFF1B1B1A);
  static const black = Color(0xFF0B0B0A);
  static const lime = Color(0xFFCBF54A);
  static const muted = Color(0xFF6E6E68);
  static const line = Color(0xFFECECE7);
  static const soft = Color(0xFFF6F6F2);
  static const green = Color(0xFF0F7A3C);
  static const red = Color(0xFFC22F38);
}

/// Plus Jakarta Sans adalah variable font, jadi berat diatur lewat axis wght.
TextStyle appText(
  double size, {
  double weight = 400,
  Color color = AppColors.ink,
  double? height,
  double? letterSpacing,
}) {
  final index = ((weight / 100).round() - 1).clamp(0, 8);

  return TextStyle(
    fontFamily: 'PlusJakartaSans',
    fontSize: size,
    color: color,
    height: height,
    letterSpacing: letterSpacing,
    fontWeight: FontWeight.values[index],
    fontVariations: [FontVariation('wght', weight)],
  );
}

class AppTheme {
  const AppTheme._();

  static ThemeData get light {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.bg,
      fontFamily: 'PlusJakartaSans',
      colorScheme: const ColorScheme.light(
        primary: AppColors.ink,
        onPrimary: AppColors.surface,
        secondary: AppColors.lime,
        onSecondary: AppColors.ink,
        surface: AppColors.surface,
        onSurface: AppColors.ink,
        error: AppColors.red,
      ),
      splashFactory: InkRipple.splashFactory,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        systemOverlayStyle: SystemUiOverlayStyle.dark,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.dark,
        contentTextStyle: appText(12, color: AppColors.surface),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      textSelectionTheme: const TextSelectionThemeData(
        cursorColor: AppColors.ink,
        selectionColor: AppColors.lime,
        selectionHandleColor: AppColors.ink,
      ),
    );
  }
}

/// Jarak dan radius dipakai berulang, jadi disimpan sebagai konstanta.
class AppSpace {
  const AppSpace._();

  static const page = 20.0;
  static const cardRadius = 28.0;
  static const innerRadius = 20.0;
}

/// Warna avatar diambil dari id kontak supaya tiap kontak punya penanda tetap.
Color warnaAvatar(int id) {
  const pilihan = [
    Color(0xFFE4675A),
    Color(0xFF3E9B6B),
    Color(0xFF4C7FBF),
    Color(0xFFD99A3C),
    Color(0xFF8A6BBE),
    Color(0xFF2F8F9D),
  ];

  return pilihan[(id - 1) % pilihan.length];
}
