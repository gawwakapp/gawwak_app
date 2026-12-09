import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

class AppTheme {
  AppTheme._();

  /// Family declared under `flutter: fonts:` in pubspec.yaml.
  /// Cairo ships inside the app (assets/fonts/), so nothing is downloaded at runtime.
  static const String _cairoFamily = 'Cairo';

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.canvas,
      primaryColor: AppColors.primary,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        primary: AppColors.primary,
        secondary: AppColors.accentAmber,
        surface: AppColors.surface,
      ),
      // إعداد الخط العربي المركزي
      textTheme: _cairoTextTheme().apply(
        bodyColor: AppColors.textPrimary,
        displayColor: AppColors.textPrimary,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.canvas,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: AppColors.textPrimary),
        titleTextStyle: TextStyle(
          fontFamily: _cairoFamily,
          color: AppColors.textPrimary,
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),

      cardTheme: CardThemeData(
        color: AppColors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.borderSubtle, width: 1),
        ),
      ),
    );
  }

  /// Same output as GoogleFonts.cairoTextTheme(), without the package:
  /// Flutter's default light text theme with every style switched to the
  /// bundled Cairo family. Sizes, weights, heights and letterSpacing are
  /// left exactly as they were.
  static TextTheme _cairoTextTheme() {
    final TextTheme base = ThemeData.light().textTheme;
    return TextTheme(
      displayLarge: _cairo(base.displayLarge),
      displayMedium: _cairo(base.displayMedium),
      displaySmall: _cairo(base.displaySmall),
      headlineLarge: _cairo(base.headlineLarge),
      headlineMedium: _cairo(base.headlineMedium),
      headlineSmall: _cairo(base.headlineSmall),
      titleLarge: _cairo(base.titleLarge),
      titleMedium: _cairo(base.titleMedium),
      titleSmall: _cairo(base.titleSmall),
      bodyLarge: _cairo(base.bodyLarge),
      bodyMedium: _cairo(base.bodyMedium),
      bodySmall: _cairo(base.bodySmall),
      labelLarge: _cairo(base.labelLarge),
      labelMedium: _cairo(base.labelMedium),
      labelSmall: _cairo(base.labelSmall),
    );
  }

  static TextStyle? _cairo(TextStyle? style) =>
      style?.copyWith(fontFamily: _cairoFamily);
}
