import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

abstract final class AppColors {
  static const background = Color(0xFFFFFFFF);
  static const ink = Color(0xFF1D1629);
  static const soft = Color(0xFF6B6478);
  static const field = Color(0xFFF6F3FB);
  static const active = Color(0xFFEFE6FD);
  static const onActive = Color(0xFF2B1650);
  static const activeSoft = Color(0xFF63518A);
  static const accent = Color(0xFF7A3DD0);
  static const onAccent = Color(0xFFFFFFFF);

  /// The orange of the Kokaki logo. For small icons and the dot only.
  static const brandOrange = Color(0xFFF2583A);
  static const grid = Color(0xFFF0EBF7);
  static const danger = Color(0xFFFDE4E0);
  static const onDanger = Color(0xFFA8231A);
}

abstract final class AppText {
  static const code = TextStyle(
    fontSize: 24,
    height: 1.1,
    fontWeight: FontWeight.w700,
  );
  static const listCode = TextStyle(
    fontSize: 18,
    height: 1.2,
    fontWeight: FontWeight.w700,
  );
  static const body = TextStyle(
    fontSize: 16,
    height: 1.3,
    fontWeight: FontWeight.w500,
  );
  static const small = TextStyle(
    fontSize: 14,
    height: 1.2,
    fontWeight: FontWeight.w500,
  );
  static const button = TextStyle(
    fontSize: 18,
    height: 1.2,
    fontWeight: FontWeight.w700,
  );
  static const headline = TextStyle(
    fontSize: 52,
    height: 1.1,
    fontWeight: FontWeight.w700,
    fontFeatures: [FontFeature.tabularFigures()],
  );
}

abstract final class AppShape {
  static const radius = BorderRadius.all(Radius.circular(24));
  static const gutter = 16.0;

  /// The tilt of the dot in the logo.
  static const brandDotAngle = 14 * math.pi / 180;
}

ThemeData buildAppTheme() {
  final colors = ColorScheme.fromSeed(seedColor: AppColors.accent).copyWith(
    primary: AppColors.accent,
    onPrimary: AppColors.onAccent,
    surface: AppColors.background,
    onSurface: AppColors.ink,
  );
  return ThemeData(
    colorScheme: colors,
    fontFamily: 'Baloo 2',
    scaffoldBackgroundColor: AppColors.background,
    textSelectionTheme: const TextSelectionThemeData(
      cursorColor: AppColors.accent,
      selectionColor: Color(0x337A3DD0),
      selectionHandleColor: AppColors.accent,
    ),
  );
}
