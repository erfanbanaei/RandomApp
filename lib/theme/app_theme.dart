import 'package:flutter/material.dart';
import 'app_palette.dart';

export 'app_palette.dart';

/// Each tool gets a distinct accent so its screen feels tailored. These stay
/// fixed across light/dark mode — they're saturated enough to read on both.
class ToolAccent {
  final Color color;
  final Color colorSoft;

  const ToolAccent(this.color, this.colorSoft);
}

class ToolAccents {
  ToolAccents._();

  static const dice = ToolAccent(Color(0xFFF2B705), Color(0xFFFCE9A8));
  static const coin = ToolAccent(Color(0xFFFFC857), Color(0xFFFFE3A3));
  static const wheel = ToolAccent(Color(0xFFFF6B6B), Color(0xFFFFB3B3));
  static const number = ToolAccent(Color(0xFF5CE1E6), Color(0xFFB0F3F5));
  static const name = ToolAccent(Color(0xFFB18CFF), Color(0xFFDCCBFF));
  static const card = ToolAccent(Color(0xFF4ADE80), Color(0xFFAEF2C7));
  static const yesNo = ToolAccent(Color(0xFF6C9BFF), Color(0xFFB9CEFF));
  static const slot = ToolAccent(Color(0xFFFF8A3D), Color(0xFFFFCBA0));
}

class AppTheme {
  AppTheme._();

  static const _brandGold = Color(0xFFF2B705);
  static const _brandGoldSoft = Color(0xFFF7D774);
  static const fontFamily = 'IRANSans';

  static ThemeData get dark => _build(AppPalette.dark, Brightness.dark);
  static ThemeData get light => _build(AppPalette.light, Brightness.light);

  static ThemeData _build(AppPalette palette, Brightness brightness) {
    final base = ThemeData(brightness: brightness, useMaterial3: true);

    final textTheme = base.textTheme
        .apply(
          fontFamily: fontFamily,
          bodyColor: palette.textPrimary,
          displayColor: palette.textPrimary,
        )
        .copyWith(
          displaySmall: TextStyle(
            fontFamily: fontFamily,
            fontSize: 30,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.5,
            color: palette.textPrimary,
          ),
          titleLarge: TextStyle(
            fontFamily: fontFamily,
            fontSize: 20,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.2,
            color: palette.textPrimary,
          ),
          bodyMedium: TextStyle(
            fontFamily: fontFamily,
            fontSize: 15,
            fontWeight: FontWeight.w400,
            color: palette.textSecondary,
            height: 1.4,
          ),
        );

    return base.copyWith(
      scaffoldBackgroundColor: palette.background,
      colorScheme: base.colorScheme.copyWith(
        primary: _brandGold,
        secondary: _brandGoldSoft,
        surface: palette.surface,
        brightness: brightness,
      ),
      textTheme: textTheme,
      primaryTextTheme: textTheme,
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeThroughPageTransitionsBuilder(),
          TargetPlatform.iOS: FadeThroughPageTransitionsBuilder(),
        },
      ),
      extensions: [palette],
    );
  }
}

/// A gentle fade + scale transition shared by every route push so
/// navigation itself feels soft instead of the default slide.
class FadeThroughPageTransitionsBuilder extends PageTransitionsBuilder {
  const FadeThroughPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
    return FadeTransition(
      opacity: curved,
      child: ScaleTransition(
        scale: Tween(begin: 0.97, end: 1.0).animate(curved),
        child: child,
      ),
    );
  }
}
