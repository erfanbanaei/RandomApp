import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// The single call-to-action button every tool screen uses to trigger its
/// randomization. Scales down softly on press so the whole app shares one
/// consistent "tap feel".
class PrimaryActionButton extends StatefulWidget {
  final String label;
  final ToolAccent accent;
  final VoidCallback? onPressed;
  final IconData? icon;

  const PrimaryActionButton({
    super.key,
    required this.label,
    required this.accent,
    required this.onPressed,
    this.icon,
  });

  @override
  State<PrimaryActionButton> createState() => _PrimaryActionButtonState();
}

class _PrimaryActionButtonState extends State<PrimaryActionButton> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (widget.onPressed == null) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final disabled = widget.onPressed == null;
    return GestureDetector(
      onTapDown: (_) => _setPressed(true),
      onTapUp: (_) => _setPressed(false),
      onTapCancel: () => _setPressed(false),
      onTap: widget.onPressed,
      child: AnimatedScale(
        scale: _pressed ? 0.96 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(
              colors: disabled
                  ? [palette.surface, palette.surface]
                  : [widget.accent.color, widget.accent.colorSoft],
            ),
            boxShadow: disabled
                ? []
                : [
                    BoxShadow(
                      color: widget.accent.color.withValues(alpha: 0.35),
                      blurRadius: 24,
                      offset: const Offset(0, 10),
                    ),
                  ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.icon != null) ...[
                Icon(widget.icon, color: palette.onAccent, size: 20),
                const SizedBox(width: 10),
              ],
              Text(
                widget.label,
                style: TextStyle(
                  color: disabled ? palette.textFaint : palette.onAccent,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
