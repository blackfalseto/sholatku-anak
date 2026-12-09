import 'package:flutter/material.dart';

class AppColors {
  // Hijau lembut sebagai warna utama.
  static const teal = Color(0xFF34B98A);
  static const tealDark = Color(0xFF1E7A5C);
  static const mint = Color(0xFFD8F3E7);
  static const mintSoft = Color(0xFFEAF7F1);

  // Kuning cerah untuk bintang dan puasa.
  static const amber = Color(0xFFFFC94A);
  static const amberDeep = Color(0xFFB07B12);
  static const amberSoft = Color(0xFFFFF3D3);

  static const sky = Color(0xFF7FC8F8);
  static const skySoft = Color(0xFFDDF1FF);
  static const lilac = Color(0xFFB39DF0);
  static const lilacSoft = Color(0xFFEDE6FF);
  static const rose = Color(0xFFFF9BB3);
  static const roseSoft = Color(0xFFFFE6EC);
  static const peach = Color(0xFFFFB877);
  static const peachSoft = Color(0xFFFFEEDC);

  static const ink = Color(0xFF1E4038);
  static const inkSoft = Color(0xFF6B8A82);
  static const paper = Color(0xFFEAF7F1);
  static const white = Colors.white;
  static const border = Color(0xFFD5EDE3);
  static const locked = Color(0xFFE6EEEA);
}

// Latar selalu cerah, anak-anak suka warna terang.
const List<Color> morningGradient = [Color(0xFFEAF7F1), Color(0xFFFFF6E0)];
const List<Color> dayGradient = [Color(0xFFEAF7F1), Color(0xFFDDF1FF)];
const List<Color> eveningGradient = [Color(0xFFFFF0E4), Color(0xFFEAF7F1)];
const List<Color> nightGradient = [Color(0xFFE7F1FB), Color(0xFFEAF7F1)];

List<Color> gradientForHour(int hour) {
  if (hour >= 4 && hour < 11) return morningGradient;
  if (hour >= 11 && hour < 15) return dayGradient;
  if (hour >= 15 && hour < 19) return eveningGradient;
  return nightGradient;
}

ThemeData buildAppTheme() {
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.teal,
      primary: AppColors.teal,
      secondary: AppColors.amber,
      surface: AppColors.white,
    ),
    scaffoldBackgroundColor: AppColors.paper,
  );

  return base.copyWith(
    textTheme: base.textTheme
        .apply(bodyColor: AppColors.ink, displayColor: AppColors.ink)
        .copyWith(
          bodyMedium: const TextStyle(
            fontSize: 14,
            height: 1.45,
            color: AppColors.inkSoft,
          ),
        ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.teal,
        foregroundColor: Colors.white,
        minimumSize: const Size(0, 54),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        textStyle: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.2,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 54),
        side: const BorderSide(color: AppColors.teal, width: 2),
        foregroundColor: AppColors.tealDark,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: const BorderSide(color: AppColors.border, width: 1.5),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: const BorderSide(color: AppColors.border, width: 1.5),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: const BorderSide(color: AppColors.teal, width: 2),
      ),
      hintStyle: const TextStyle(color: AppColors.inkSoft),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.ink,
      contentTextStyle: const TextStyle(color: Colors.white, fontSize: 14),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      foregroundColor: AppColors.ink,
      titleTextStyle: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w900,
        color: AppColors.ink,
      ),
    ),
  );
}

const TextStyle kTitleStyle = TextStyle(
  fontSize: 23,
  fontWeight: FontWeight.w900,
  color: AppColors.ink,
  height: 1.15,
  letterSpacing: -0.2,
);

const TextStyle kSectionStyle = TextStyle(
  fontSize: 16.5,
  fontWeight: FontWeight.w900,
  color: AppColors.ink,
  letterSpacing: -0.1,
);

const TextStyle kBodyStyle = TextStyle(
  fontSize: 14,
  height: 1.5,
  color: AppColors.inkSoft,
);

const TextStyle kCaptionStyle = TextStyle(
  fontSize: 12,
  fontWeight: FontWeight.w700,
  color: AppColors.inkSoft,
);
