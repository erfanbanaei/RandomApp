import 'package:flutter/material.dart';
import '../models/tool_item.dart';
import '../theme/app_theme.dart';

/// A single home-grid tile. Uses a subtle glass surface with the tool's
/// accent as a soft glow, and scales down gently on press.
class ToolCard extends StatefulWidget {
  final ToolItem item;

  const ToolCard({super.key, required this.item});

  @override
  State<ToolCard> createState() => _ToolCardState();
}

class _ToolCardState extends State<ToolCard> {
  bool _pressed = false;
  bool _navigating = false;

  Future<void> _open() async {
    // A double-tap (or a touch registering twice) would otherwise push the
    // same tool screen twice; then a single "back" only pops one copy and
    // looks like the back button did nothing.
    if (_navigating) return;
    _navigating = true;
    await Navigator.of(context).push(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 380),
        pageBuilder: (_, __, ___) => widget.item.builder(context),
        transitionsBuilder: (_, animation, __, child) {
          final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
          return FadeTransition(
            opacity: curved,
            child: ScaleTransition(
              scale: Tween(begin: 0.94, end: 1.0).animate(curved),
              child: child,
            ),
          );
        },
      ),
    );
    if (mounted) _navigating = false;
  }

  @override
  Widget build(BuildContext context) {
    final accent = widget.item.accent;
    final palette = context.palette;
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: _open,
      child: AnimatedScale(
        scale: _pressed ? 0.95 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: Container(
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: palette.surfaceBorder),
            boxShadow: [
              BoxShadow(
                color: accent.color.withValues(alpha: _pressed ? 0.18 : 0.10),
                blurRadius: 28,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          padding: const EdgeInsets.symmetric(vertical: 22),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 52,
                height: 52,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: accent.color.withValues(alpha: 0.14),
                ),
                child: Text(widget.item.emoji, style: const TextStyle(fontSize: 26)),
              ),
              const SizedBox(height: 14),
              Text(
                widget.item.title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: palette.textPrimary,
                  fontSize: 14.5,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.1,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
