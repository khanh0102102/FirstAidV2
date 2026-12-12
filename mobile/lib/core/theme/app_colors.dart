import 'package:flutter/material.dart';

abstract final class AppColors {
  // Cool foundations, ocean-blue structure and turquoise points of focus.
  static const background = Color(0xFFECF4F8);
  static const surface = Color(0xFFFFFFFF);
  static const tint = Color(0xFFDCEEF5);
  static const info = Color(0xFFE1F3F5);
  static const primary = Color(0xFF005A78);
  static const primaryDark = Color(0xFF003F57);
  static const primaryRaised = Color(0xFF08718A);
  static const accent = Color(0xFF27C8C5);
  static const accentSoft = Color(0xFFD9F4F1);
  static const accentInk = Color(0xFF005D62);
  static const onPrimary = Color(0xFFFFFFFF);
  static const onPrimaryMuted = Color(0xFFDCEEF5);
  static const textPrimary = Color(0xFF153C4D);
  static const textSecondary = Color(0xFF4D6878);
  static const emergency = Color(0xFFB32F46);
  static const warning = Color(0xFFFFF0D6);
  static const warningInk = Color(0xFF78521C);
  static const border = Color(0xFFCADFE8);
}

extension BrandTheme on BuildContext {
  BrandPalette get palette =>
      BrandPalette(Theme.of(this).brightness == Brightness.dark);
}

class BrandPalette {
  const BrandPalette(this.dark);
  final bool dark;
  Color get onAction => dark ? const Color(0xFF09202D) : AppColors.onPrimary;
  Color get background => dark ? const Color(0xFF0B1921) : AppColors.background;
  Color get surface => dark ? const Color(0xFF132832) : AppColors.surface;
  Color get tint => dark ? const Color(0xFF193746) : AppColors.tint;
  Color get info => dark ? const Color(0xFF133844) : AppColors.info;
  Color get primary => dark ? const Color(0xFF88D8F5) : AppColors.primary;
  Color get accentSoft => dark ? const Color(0xFF164342) : AppColors.accentSoft;
  Color get accentInk => dark ? const Color(0xFF76E1D8) : AppColors.accentInk;
  Color get textPrimary =>
      dark ? const Color(0xFFEDF6FA) : AppColors.textPrimary;
  Color get textSecondary =>
      dark ? const Color(0xFFB7CFDB) : AppColors.textSecondary;
  Color get emergency => dark ? const Color(0xFFFFB3BC) : AppColors.emergency;
  Color get warning => dark ? const Color(0xFF423119) : AppColors.warning;
  Color get warningInk => dark ? const Color(0xFFFFDD9D) : AppColors.warningInk;
  Color get border => dark ? const Color(0xFF486573) : AppColors.border;
}
