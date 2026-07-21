import 'dart:math';

import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';
import '../theme/app_feedback.dart';
import '../theme/app_theme.dart';
import '../widgets/primary_action_button.dart';
import '../widgets/tool_scaffold.dart';

class WheelScreen extends StatefulWidget {
  const WheelScreen({super.key});

  @override
  State<WheelScreen> createState() => _WheelScreenState();
}

class _WheelScreenState extends State<WheelScreen> with SingleTickerProviderStateMixin {
  final _random = Random();
  List<String>? _options;

  late final AnimationController _controller;
  Animation<double> _rotationAnim = const AlwaysStoppedAnimation(0);
  double _rotation = 0;
  bool _spinning = false;
  String? _winner;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 3400));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _options ??= AppStrings.of(context).wheelDefaults;
  }

  void _spin() {
    final options = _options!;
    if (_spinning || options.length < 2) return;
    AppFeedback.action(AppSound.wheelSpin);

    final winnerIndex = _random.nextInt(options.length);
    final segment = 2 * pi / options.length;
    final targetMod = (-(winnerIndex + 0.5) * segment) % (2 * pi);
    final currentMod = _rotation % (2 * pi);
    final delta = (targetMod - currentMod + 2 * pi) % (2 * pi);
    final fullTurns = 5 + _random.nextInt(2);
    final newRotation = _rotation + delta + fullTurns * 2 * pi;

    _rotationAnim = Tween<double>(begin: _rotation, end: newRotation).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutQuint),
    );

    setState(() {
      _spinning = true;
      _winner = null;
    });

    _controller.forward(from: 0).whenComplete(() {
      if (!mounted) return;
      AppFeedback.success(AppSound.ding);
      setState(() {
        _rotation = newRotation;
        _spinning = false;
        _winner = options[winnerIndex];
      });
    });
  }

  Future<void> _editOptions() async {
    if (_spinning) return;
    final result = await showModalBottomSheet<List<String>>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _EditOptionsSheet(initial: _options!),
    );
    if (result != null && result.length >= 2) {
      setState(() {
        _options = result;
        _rotation = 0;
        _controller.reset();
        _winner = null;
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final s = AppStrings.of(context);
    final textDirection = Directionality.of(context);
    return ToolScaffold(
      title: s.toolWheel,
      accent: ToolAccents.wheel,
      trailing: IconButton(
        onPressed: _editOptions,
        icon: const Icon(Icons.edit_rounded, size: 18),
        color: palette.textSecondary,
      ),
      child: Column(
        children: [
          const Spacer(),
          SizedBox(
            width: 260,
            height: 260,
            child: Stack(
              alignment: Alignment.center,
              children: [
                AnimatedBuilder(
                  animation: _controller,
                  builder: (context, child) {
                    final angle = _spinning ? _rotationAnim.value : _rotation;
                    return Transform.rotate(angle: angle, child: child);
                  },
                  child: CustomPaint(
                    size: const Size(260, 260),
                    painter: _WheelPainter(
                      options: _options!,
                      accent: ToolAccents.wheel,
                      palette: palette,
                      textDirection: textDirection,
                    ),
                  ),
                ),
                Container(
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(
                    color: palette.background,
                    shape: BoxShape.circle,
                  ),
                ),
                Positioned(
                  top: -4,
                  child: Icon(Icons.arrow_drop_down_rounded, size: 46, color: palette.textPrimary),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          SizedBox(
            height: 30,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              child: _winner == null
                  ? const SizedBox.shrink()
                  : Text(
                      _winner!,
                      key: ValueKey(_winner),
                      style: TextStyle(
                        color: palette.textPrimary,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
            ),
          ),
          const Spacer(),
          PrimaryActionButton(
            label: _spinning ? s.spinning : s.spin,
            accent: ToolAccents.wheel,
            icon: Icons.refresh_rounded,
            onPressed: _spinning ? null : _spin,
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

class _WheelPainter extends CustomPainter {
  final List<String> options;
  final ToolAccent accent;
  final AppPalette palette;
  final TextDirection textDirection;

  _WheelPainter({
    required this.options,
    required this.accent,
    required this.palette,
    required this.textDirection,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.width / 2;
    final segment = 2 * pi / options.length;

    for (var i = 0; i < options.length; i++) {
      final start = -pi / 2 + i * segment;
      final isEven = i.isEven;
      final paint = Paint()
        ..color = isEven ? accent.color.withValues(alpha: 0.85) : accent.colorSoft.withValues(alpha: 0.85);
      canvas.drawArc(Rect.fromCircle(center: center, radius: radius), start, segment, true, paint);
    }

    final borderPaint = Paint()
      ..color = palette.background
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    canvas.drawCircle(center, radius - 1.5, borderPaint);

    for (var i = 0; i < options.length; i++) {
      final start = -pi / 2 + i * segment;
      final mid = start + segment / 2;

      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(mid + pi / 2);

      final tp = TextPainter(
        text: TextSpan(
          text: options[i],
          style: TextStyle(
            color: palette.onAccent,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
        textAlign: TextAlign.center,
        textDirection: textDirection,
        maxLines: 1,
        ellipsis: '…',
      )..layout(maxWidth: radius * 0.62);

      tp.paint(canvas, Offset(-tp.width / 2, -radius + 18));
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _WheelPainter oldDelegate) =>
      oldDelegate.options != options ||
      oldDelegate.accent != accent ||
      oldDelegate.palette != palette ||
      oldDelegate.textDirection != textDirection;
}

class _EditOptionsSheet extends StatefulWidget {
  final List<String> initial;

  const _EditOptionsSheet({required this.initial});

  @override
  State<_EditOptionsSheet> createState() => _EditOptionsSheetState();
}

class _EditOptionsSheetState extends State<_EditOptionsSheet> {
  late final List<String> _options = List.of(widget.initial);
  final _controller = TextEditingController();

  void _add() {
    final text = _controller.text.trim();
    if (text.isEmpty || _options.length >= 8) return;
    setState(() {
      _options.add(text);
      _controller.clear();
    });
  }

  void _remove(int index) {
    if (_options.length <= 2) return;
    setState(() => _options.removeAt(index));
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final s = AppStrings.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
        decoration: BoxDecoration(
          color: palette.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              s.wheelOptionsTitle,
              style: TextStyle(color: palette.textPrimary, fontSize: 17, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: List.generate(_options.length, (i) {
                return Chip(
                  label: Text(_options[i]),
                  labelStyle: TextStyle(color: palette.textPrimary, fontSize: 13),
                  backgroundColor: palette.backgroundAlt,
                  deleteIcon: Icon(Icons.close_rounded, size: 16, color: palette.textSecondary),
                  onDeleted: _options.length > 2 ? () => _remove(i) : null,
                  side: BorderSide.none,
                );
              }),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    style: TextStyle(color: palette.textPrimary),
                    decoration: InputDecoration(
                      hintText: _options.length >= 8 ? s.maxOptions : s.addOption,
                      hintStyle: TextStyle(color: palette.textFaint),
                      filled: true,
                      fillColor: palette.backgroundAlt,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    ),
                    enabled: _options.length < 8,
                    onSubmitted: (_) => _add(),
                  ),
                ),
                const SizedBox(width: 10),
                IconButton.filled(
                  onPressed: _options.length < 8 ? _add : null,
                  icon: const Icon(Icons.add_rounded),
                  style: IconButton.styleFrom(
                    backgroundColor: ToolAccents.wheel.color,
                    foregroundColor: palette.onAccent,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => Navigator.of(context).pop(_options),
                style: FilledButton.styleFrom(
                  backgroundColor: ToolAccents.wheel.color,
                  foregroundColor: palette.onAccent,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                child: Text(s.save, style: const TextStyle(fontWeight: FontWeight.w700)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
