import 'package:flutter/material.dart';

/// All colors that must flip between light and dark mode. Per-tool accent
/// colors (see [ToolAccents] in app_theme.dart) stay constant across themes
/// since they're vivid enough to read on both a near-black and a near-white
/// surface — only the neutral background/surface/text scale changes.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  final Color background;
  final Color backgroundAlt;
  final Color surface;
  final Color surfaceBorder;
  final Color textPrimary;
  final Color textSecondary;
  final Color textFaint;
  final Color success;
  final Color danger;

  /// Fixed dark ink used for text/icons painted on top of a bright accent
  /// gradient (button labels, coin face letters). Must stay dark regardless
  /// of theme since accent colors are equally bright in light and dark mode.
  final Color onAccent;

  final List<Color> backgroundGradient;

  const AppPalette({
    required this.background,
    required this.backgroundAlt,
    required this.surface,
    required this.surfaceBorder,
    required this.textPrimary,
    required this.textSecondary,
    required this.textFaint,
    required this.success,
    required this.danger,
    required this.onAccent,
    required this.backgroundGradient,
  });

  static const dark = AppPalette(
    background: Color(0xFF0B0D12),
    backgroundAlt: Color(0xFF12151C),
    surface: Color(0xFF1A1E27),
    surfaceBorder: Color(0x1AFFFFFF),
    textPrimary: Color(0xFFF5F6F8),
    textSecondary: Color(0xFF8A90A2),
    textFaint: Color(0xFF565C6E),
    success: Color(0xFF4ADE80),
    danger: Color(0xFFFF6B6B),
    onAccent: Color(0xFF15171C),
    backgroundGradient: [Color(0xFF0B0D12), Color(0xFF14171F)],
  );

  static const light = AppPalette(
    background: Color(0xFFF6F6FA),
    backgroundAlt: Color(0xFFFFFFFF),
    surface: Color(0xFFFFFFFF),
    surfaceBorder: Color(0x14000000),
    textPrimary: Color(0xFF1B1D22),
    textSecondary: Color(0xFF666C7C),
    textFaint: Color(0xFFA4A9B6),
    success: Color(0xFF1E9E5A),
    danger: Color(0xFFE0433F),
    onAccent: Color(0xFF15171C),
    backgroundGradient: [Color(0xFFF1F2F6), Color(0xFFFFFFFF)],
  );

  @override
  AppPalette copyWith({
    Color? background,
    Color? backgroundAlt,
    Color? surface,
    Color? surfaceBorder,
    Color? textPrimary,
    Color? textSecondary,
    Color? textFaint,
    Color? success,
    Color? danger,
    Color? onAccent,
    List<Color>? backgroundGradient,
  }) {
    return AppPalette(
      background: background ?? this.background,
      backgroundAlt: backgroundAlt ?? this.backgroundAlt,
      surface: surface ?? this.surface,
      surfaceBorder: surfaceBorder ?? this.surfaceBorder,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textFaint: textFaint ?? this.textFaint,
      success: success ?? this.success,
      danger: danger ?? this.danger,
      onAccent: onAccent ?? this.onAccent,
      backgroundGradient: backgroundGradient ?? this.backgroundGradient,
    );
  }

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    return AppPalette(
      background: Color.lerp(background, other.background, t)!,
      backgroundAlt: Color.lerp(backgroundAlt, other.backgroundAlt, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceBorder: Color.lerp(surfaceBorder, other.surfaceBorder, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textFaint: Color.lerp(textFaint, other.textFaint, t)!,
      success: Color.lerp(success, other.success, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
      backgroundGradient: [
        Color.lerp(backgroundGradient[0], other.backgroundGradient[0], t)!,
        Color.lerp(backgroundGradient[1], other.backgroundGradient[1], t)!,
      ],
    );
  }
}

extension AppPaletteX on BuildContext {
  AppPalette get palette => Theme.of(this).extension<AppPalette>()!;
}
