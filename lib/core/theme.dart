import 'package:flutter/material.dart';

class AppColors {
  static const teal = Color(0xFF0F9D74);
  static const tealDark = Color(0xFF07664B);
  static const mint = Color(0xFFD8F5EA);
  static const amber = Color(0xFFF4A62A);
  static const amberSoft = Color(0xFFFFF1D6);
  static const sky = Color(0xFF3FA9F5);
  static const skySoft = Color(0xFFE4F2FE);
  static const rose = Color(0xFFF26B8A);
  static const roseSoft = Color(0xFFFFE6EC);
  static const ink = Color(0xFF132A3B);
  static const inkSoft = Color(0xFF5B7285);
  static const paper = Color(0xFFF7FBF9);
  static const white = Colors.white;
  static const locked = Color(0xFFE3EAEE);
}

// Semua palet terang agar teks gelap selalu kontras, siang maupun malam.
const List<Color> morningGradient = [Color(0xFFFFF3DE), Color(0xFFE7F6EF)];
const List<Color> dayGradient = [Color(0xFFE7F6EF), Color(0xFFDCEFFB)];
const List<Color> eveningGradient = [Color(0xFFFFE9E3), Color(0xFFEAE6FB)];
const List<Color> nightGradient = [Color(0xFFE9EDF8), Color(0xFFE2F0F3)];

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
    fontFamily: null,
  );

  return base.copyWith(
    textTheme: base.textTheme.apply(
      bodyColor: AppColors.ink,
      displayColor: AppColors.ink,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.teal,
        foregroundColor: Colors.white,
        minimumSize: const Size(0, 52),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 52),
        side: const BorderSide(color: AppColors.teal, width: 1.6),
        foregroundColor: AppColors.tealDark,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide.none,
      ),
      hintStyle: const TextStyle(color: AppColors.inkSoft),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.ink,
      contentTextStyle: const TextStyle(color: Colors.white, fontSize: 14),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
  );
}

const TextStyle kTitleStyle = TextStyle(
  fontSize: 22,
  fontWeight: FontWeight.w800,
  color: AppColors.ink,
  height: 1.2,
);

const TextStyle kSectionStyle = TextStyle(
  fontSize: 16,
  fontWeight: FontWeight.w800,
  color: AppColors.ink,
);

const TextStyle kBodyStyle = TextStyle(
  fontSize: 14,
  height: 1.45,
  color: AppColors.inkSoft,
);

const TextStyle kCaptionStyle = TextStyle(
  fontSize: 12,
  fontWeight: FontWeight.w600,
  color: AppColors.inkSoft,
);
