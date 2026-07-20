import 'package:flutter/material.dart';

/// Central color palette — a dark, "premium casino" feel that stays calm
/// (near-black base) with a single warm gold accent so the UI never feels
/// noisy even though each tool has its own secondary tint.
class AppColors {
  AppColors._();

  static const Color background = Color(0xFF0B0D12);
  static const Color backgroundAlt = Color(0xFF12151C);
  static const Color surface = Color(0xFF1A1E27);
  static const Color surfaceBorder = Color(0x1AFFFFFF);

  static const Color gold = Color(0xFFF2B705);
  static const Color goldSoft = Color(0xFFF7D774);

  static const Color textPrimary = Color(0xFFF5F6F8);
  static const Color textSecondary = Color(0xFF8A90A2);
  static const Color textFaint = Color(0xFF565C6E);

  static const Color success = Color(0xFF4ADE80);
  static const Color danger = Color(0xFFFF6B6B);

  static const List<Color> backgroundGradient = [
    Color(0xFF0B0D12),
    Color(0xFF14171F),
  ];
}

/// Each tool gets a distinct accent so its screen feels tailored, while
/// still sharing the same dark surface + typography system.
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

  static ThemeData get dark {
    final base = ThemeData.dark(useMaterial3: true);

    return base.copyWith(
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: base.colorScheme.copyWith(
        primary: AppColors.gold,
        secondary: AppColors.goldSoft,
        surface: AppColors.surface,
      ),
      textTheme: base.textTheme
          .apply(
            bodyColor: AppColors.textPrimary,
            displayColor: AppColors.textPrimary,
          )
          .copyWith(
            displaySmall: const TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.5,
              color: AppColors.textPrimary,
            ),
            titleLarge: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              letterSpacing: -0.2,
              color: AppColors.textPrimary,
            ),
            bodyMedium: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w400,
              color: AppColors.textSecondary,
              height: 1.4,
            ),
          ),
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeThroughPageTransitionsBuilder(),
          TargetPlatform.iOS: FadeThroughPageTransitionsBuilder(),
        },
      ),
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
