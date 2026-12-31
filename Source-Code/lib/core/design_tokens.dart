import 'package:material_ui/material_ui.dart';

abstract final class AppColors {
  static const green = Color(0xFF2F6B4F);
  static const deepGreen = Color(0xFF214C39);
  static const softGreen = Color(0xFFE7F0E7);
  static const paleGreen = Color(0xFFF2F6EF);
  static const cream = Color(0xFFFBF8EF);
  static const white = Color(0xFFFFFFFF);
  static const ink = Color(0xFF25372D);
  static const muted = Color(0xFF66756B);
  static const border = Color(0xFFDCE5DA);
  static const error = Color(0xFFB3261E);
}

abstract final class AppSpacing {
  static const xxs = 2.0;
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 24.0;
  static const xxl = 32.0;
  static const xxxl = 40.0;

  static const pageHorizontal = 22.0;
  static const pageTop = 28.0;
  static const pageBottom = 32.0;
  static const buttonHeight = 56.0;
}

abstract final class AppRadii {
  static const small = 12.0;
  static const medium = 16.0;
  static const large = 24.0;
  static const extraLarge = 28.0;
  static const pill = 999.0;
}

abstract final class AppIconSizes {
  static const small = 16.0;
  static const medium = 20.0;
  static const large = 24.0;
  static const extraLarge = 32.0;
}

abstract final class AppShadows {
  static const card = [
    BoxShadow(color: Color(0x0D1E3829), blurRadius: 18, offset: Offset(0, 6)),
  ];
}

abstract final class AppTypography {
  static const textTheme = TextTheme(
    displayLarge: TextStyle(
      fontSize: 57,
      height: 1.12,
      fontWeight: FontWeight.w400,
    ),
    displayMedium: TextStyle(
      fontSize: 45,
      height: 1.16,
      fontWeight: FontWeight.w400,
    ),
    displaySmall: TextStyle(
      fontSize: 36,
      height: 1.2,
      fontWeight: FontWeight.w500,
    ),
    headlineLarge: TextStyle(
      fontSize: 32,
      height: 1.2,
      fontWeight: FontWeight.w700,
    ),
    headlineMedium: TextStyle(
      fontSize: 28,
      height: 1.22,
      fontWeight: FontWeight.w700,
    ),
    headlineSmall: TextStyle(
      fontSize: 24,
      height: 1.25,
      fontWeight: FontWeight.w700,
    ),
    titleLarge: TextStyle(
      fontSize: 22,
      height: 1.3,
      fontWeight: FontWeight.w700,
    ),
    titleMedium: TextStyle(
      fontSize: 16,
      height: 1.5,
      fontWeight: FontWeight.w600,
    ),
    titleSmall: TextStyle(
      fontSize: 14,
      height: 1.4,
      fontWeight: FontWeight.w600,
    ),
    bodyLarge: TextStyle(
      fontSize: 16,
      height: 1.5,
      fontWeight: FontWeight.w400,
    ),
    bodyMedium: TextStyle(
      fontSize: 14,
      height: 1.45,
      fontWeight: FontWeight.w400,
    ),
    bodySmall: TextStyle(
      fontSize: 12,
      height: 1.4,
      fontWeight: FontWeight.w400,
    ),
    labelLarge: TextStyle(
      fontSize: 14,
      height: 1.4,
      fontWeight: FontWeight.w600,
    ),
    labelMedium: TextStyle(
      fontSize: 12,
      height: 1.35,
      fontWeight: FontWeight.w600,
    ),
    labelSmall: TextStyle(
      fontSize: 11,
      height: 1.35,
      fontWeight: FontWeight.w600,
    ),
  );
}
