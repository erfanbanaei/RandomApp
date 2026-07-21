import 'dart:math';

import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';
import '../theme/app_feedback.dart';
import '../theme/app_theme.dart';
import '../widgets/primary_action_button.dart';
import '../widgets/tool_scaffold.dart';

class YesNoScreen extends StatefulWidget {
  const YesNoScreen({super.key});

  @override
  State<YesNoScreen> createState() => _YesNoScreenState();
}

class _YesNoScreenState extends State<YesNoScreen> with SingleTickerProviderStateMixin {
  final _random = Random();
  late final AnimationController _controller;
  bool? _result;
  bool _asking = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 750));
  }

  Future<void> _ask() async {
    if (_asking) return;
    AppFeedback.action(AppSound.ding);
    setState(() {
      _asking = true;
      _result = null;
    });

    await _controller.forward(from: 0);

    if (!mounted) return;
    AppFeedback.success(AppSound.ding);
    setState(() {
      _result = _random.nextBool();
      _asking = false;
    });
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
    final accent = ToolAccents.yesNo;
    final resultColor = _result == null
        ? accent.color
        : (_result! ? palette.success : palette.danger);

    return ToolScaffold(
      title: s.toolYesNo,
      accent: accent,
      child: Column(
        children: [
          const Spacer(),
          AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              final t = _controller.value;
              final decay = (1 - t);
              final angle = sin(t * pi * 8) * decay * 0.22;
              return Transform.rotate(angle: angle, child: child);
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: 200,
              height: 200,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: palette.surface,
                border: Border.all(color: resultColor.withValues(alpha: 0.5), width: 2),
                boxShadow: [
                  BoxShadow(
                    color: resultColor.withValues(alpha: 0.28),
                    blurRadius: 36,
                    offset: const Offset(0, 16),
                  ),
                ],
              ),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                transitionBuilder: (child, animation) => ScaleTransition(
                  scale: CurvedAnimation(parent: animation, curve: Curves.easeOutBack),
                  child: FadeTransition(opacity: animation, child: child),
                ),
                child: _result == null
                    ? Icon(
                        Icons.question_mark_rounded,
                        key: const ValueKey('q'),
                        size: 64,
                        color: accent.color,
                      )
                    : Column(
                        key: ValueKey(_result),
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _result! ? Icons.check_circle_rounded : Icons.cancel_rounded,
                            size: 52,
                            color: resultColor,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            _result! ? s.yes : s.no,
                            style: TextStyle(
                              color: resultColor,
                              fontSize: 26,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.5,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ),
          const Spacer(),
          PrimaryActionButton(
            label: _asking ? s.thinking : s.ask,
            accent: accent,
            icon: Icons.help_outline_rounded,
            onPressed: _asking ? null : _ask,
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}
