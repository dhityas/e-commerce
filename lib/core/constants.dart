import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class AppColors {
  const AppColors._();

  static const Color mahoganyRed = Color(0xFF5D2924);
  static const Color brassGold = Color(0xFFC5A059);
  static const Color warmWhite = Color(0xFFFDFBF7);
  static const Color emerald = Color(0xFF0E8A5F);
  static const Color textPrimary = Color(0xFF1F1614);
  static const Color textSecondary = Color(0xFF6A5A54);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color borderSoft = Color(0xFFE7DFD3);
  static const Color skeleton = Color(0xFFE9E3DA);
}

class AppSpacing {
  const AppSpacing._();

  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
}

class AppRadius {
  const AppRadius._();

  static const double sm = 12;
  static const double md = 18;
  static const double lg = 24;
}

class AppDurations {
  const AppDurations._();

  static const Duration splash = Duration(seconds: 2);
  static const Duration normal = Duration(milliseconds: 350);
}

class AppStrings {
  const AppStrings._();

  static const String appName = 'TIDIART';
  static const String appTagline = 'Indonesian Cultural Heritage Marketplace';
}

class AppCategories {
  const AppCategories._();

  static const List<String> materials = ['Wood', 'Brass', 'Resin', 'Batik'];
}

class AppSvg {
  const AppSvg._();

  static const String tidiartLogo = '''
<svg viewBox="0 0 220 220" xmlns="http://www.w3.org/2000/svg">
  <rect x="10" y="10" width="200" height="200" rx="40" fill="#5D2924" stroke="#C5A059" stroke-width="8"/>
  <path d="M110 45 L145 95 L110 175 L75 95 Z" fill="#C5A059"/>
  <circle cx="110" cy="92" r="12" fill="#5D2924"/>
</svg>
''';
}

final NumberFormat _idrCurrencyFormatter = NumberFormat.currency(
  locale: 'id_ID',
  symbol: 'Rp ',
  decimalDigits: 0,
);

String formatIdr(num value) => _idrCurrencyFormatter.format(value);
