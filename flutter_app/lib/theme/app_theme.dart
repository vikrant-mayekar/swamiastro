import 'package:flutter/material.dart';

class AppColors {
  static const primary = Color(0xFFF57C00);
  static const deepOrange = Color(0xFFE65100);
  static const lightOrange = Color(0xFFFFF3E0);
  static const softOrangeBorder = Color(0xFFFFD9B3);
  static const background = Color(0xFFFFFAF5);
  static const white = Color(0xFFFFFFFF);
  static const surfaceMuted = Color(0xFFFAF2E8);
  static const primaryText = Color(0xFF242424);
  static const secondaryText = Color(0xFF777777);
  static const mutedText = Color(0xFF9E978F);
  static const success = Color(0xFF2E9D62);
  static const successSoft = Color(0xFFEAF7F0);
  static const error = Color(0xFFD63B3B);
  static const errorSoft = Color(0xFFFDECEC);
  static const warning = Color(0xFFD9822B);
  static const warningSoft = Color(0xFFFFF6E5);
  static const border = Color(0xFFEFE4D8);
  static const borderStrong = Color(0xFFE2D2C1);
  static const divider = Color(0xFFF4EBE1);

  // Premium Onboarding Design System Tokens
  static const onboardingOrange = Color(0xFFF45B00);
  static const onboardingDeepOrange = Color(0xFFD94700);
  static const onboardingLightOrange = Color(0xFFFFF0DF);
  static const onboardingText = Color(0xFF351B12);
  static const onboardingSecondaryText = Color(0xFF77716C);
  static const onboardingGold = Color(0xFFE9A23B);

  // Premium Authentication Design System Tokens
  static const authPrimary = Color(0xFFF45B00);
  static const authDeep = Color(0xFFD94700);
  static const authLight = Color(0xFFFFF0DF);
  static const authBackground = Color(0xFFFFFAF5);
  static const authWhite = Color(0xFFFFFFFF);
  static const authText = Color(0xFF292421);
  static const authSecondaryText = Color(0xFF77716C);
  static const authGold = Color(0xFFE9A23B);
  static const authBorder = Color(0xFFEDE2D6);
}

class AuthTokens {
  static const double fieldRadius = 16.0;
  static const double headerBottomRadius = 32.0;
  static const double buttonRadius = 28.0;
  static const double chipRadius = 14.0;
  static const double fieldHeight = 54.0;
  static const double spacingSm = 8.0;
  static const double spacingMd = 14.0;
  static const double spacingLg = 20.0;

  static List<BoxShadow> get cardShadow => [
        BoxShadow(
          color: AppColors.authPrimary.withValues(alpha: 0.08),
          blurRadius: 18,
          offset: const Offset(0, 6),
        ),
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.03),
          blurRadius: 6,
          offset: const Offset(0, 2),
        ),
      ];

  static List<BoxShadow> get buttonShadow => [
        BoxShadow(
          color: AppColors.authPrimary.withValues(alpha: 0.34),
          blurRadius: 16,
          offset: const Offset(0, 6),
        ),
      ];

  static const LinearGradient orangeGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [AppColors.authPrimary, AppColors.authDeep],
  );

  static const LinearGradient loginHeaderGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFA6A10), AppColors.authPrimary, AppColors.authDeep],
  );
}

class ConsultTokens {
  static const Color primaryOrange = Color(0xFFF05A00);
  static const Color secondaryOrange = Color(0xFFFF8A00);
  static const Color background = Color(0xFFFFFAF5);
  static const Color card = Color(0xFFFFFFFF);
  static const Color text = Color(0xFF242424);
  static const Color secondaryText = Color(0xFF858585);
  static const Color success = Color(0xFF16A36A);
  static const Color error = Color(0xFFE53935);
  static const Color softOrange = Color(0xFFFFF0E5);
  static const Color border = Color(0xFFEDE2D6);

  static const LinearGradient orangeGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryOrange, secondaryOrange],
  );
}

class ThemePalette {
  final Color primary;
  final Color deep;
  final Color light;
  final Color softBorder;

  const ThemePalette({
    required this.primary,
    required this.deep,
    required this.light,
    required this.softBorder,
  });

  factory ThemePalette.fromColor(Color primary) {
    if (primary.toARGB32() == AppColors.primary.toARGB32()) {
      return const ThemePalette(
        primary: AppColors.primary,
        deep: AppColors.deepOrange,
        light: AppColors.lightOrange,
        softBorder: AppColors.softOrangeBorder,
      );
    }
    return ThemePalette(
      primary: primary,
      deep: Color.lerp(primary, Colors.black, 0.22)!,
      light: Color.lerp(primary, Colors.white, 0.88)!,
      softBorder: Color.lerp(primary, Colors.white, 0.65)!,
    );
  }
}

ThemeData buildSwamiTheme(ThemePalette palette) {
  return ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: AppColors.background,
    colorScheme: ColorScheme.light(
      primary: palette.primary,
      secondary: palette.deep,
      surface: AppColors.white,
      error: AppColors.error,
      onPrimary: AppColors.white,
      onSurface: AppColors.primaryText,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.background,
      foregroundColor: AppColors.primaryText,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: AppColors.primaryText,
      ),
    ),
    cardTheme: CardThemeData(
      color: AppColors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: AppColors.border),
      ),
      margin: EdgeInsets.zero,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.border, width: 1.2),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.border, width: 1.2),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: palette.primary, width: 1.5),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: palette.primary,
        foregroundColor: AppColors.white,
        minimumSize: const Size.fromHeight(48),
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
      ),
    ),
  );
}
