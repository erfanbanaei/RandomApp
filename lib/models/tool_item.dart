import 'package:flutter/widgets.dart';
import '../theme/app_theme.dart';

/// Describes one entry on the home grid: its label, emoji glyph, accent
/// color and the screen it opens.
class ToolItem {
  final String title;
  final String emoji;
  final ToolAccent accent;
  final WidgetBuilder builder;

  const ToolItem({
    required this.title,
    required this.emoji,
    required this.accent,
    required this.builder,
  });
}
