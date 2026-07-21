import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';
import '../theme/app_feedback.dart';
import '../theme/app_theme.dart';
import '../widgets/primary_action_button.dart';
import '../widgets/tool_scaffold.dart';

class SlotMachineScreen extends StatefulWidget {
  const SlotMachineScreen({super.key});

  @override
  State<SlotMachineScreen> createState() => _SlotMachineScreenState();
}

class _SlotMachineScreenState extends State<SlotMachineScreen> with TickerProviderStateMixin {
  static const _symbols = ['🍒', '🍋', '🔔', '💎', '7️⃣', '🍇', '⭐'];
  final _random = Random();

  late final List<AnimationController> _controllers;
  late final AnimationController _winPulse;
  final List<Timer?> _timers = [null, null, null];
  final List<String> _reels = ['🍒', '🍋', '🔔'];
  int _stoppedCount = 3;
  bool get _spinning => _stoppedCount < 3;
  bool _win = false;

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(
      3,
      (i) => AnimationController(vsync: this, duration: Duration(milliseconds: 900 + i * 350)),
    );
    _winPulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 700))
      ..repeat(reverse: true);
  }

  void _spin() {
    if (_spinning) return;
    AppFeedback.action(AppSound.wheelSpin);
    setState(() {
      _stoppedCount = 0;
      _win = false;
    });

    for (var i = 0; i < 3; i++) {
      _timers[i]?.cancel();
      _timers[i] = Timer.periodic(const Duration(milliseconds: 65), (_) {
        setState(() => _reels[i] = _symbols[_random.nextInt(_symbols.length)]);
      });

      _controllers[i].forward(from: 0).whenComplete(() {
        _timers[i]?.cancel();
        if (!mounted) return;
        AppFeedback.tick(AppSound.ding);
        setState(() {
          _reels[i] = _symbols[_random.nextInt(_symbols.length)];
          _stoppedCount++;
          if (_stoppedCount == 3) {
            _win = _reels[0] == _reels[1] && _reels[1] == _reels[2];
            if (_win) AppFeedback.success(AppSound.jackpot);
          }
        });
      });
    }
  }

  @override
  void dispose() {
    for (final t in _timers) {
      t?.cancel();
    }
    for (final c in _controllers) {
      c.dispose();
    }
    _winPulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final accent = ToolAccents.slot;
    final palette = context.palette;
    final s = AppStrings.of(context);

    return ToolScaffold(
      title: s.toolSlot,
      accent: accent,
      child: Column(
        children: [
          const Spacer(),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: palette.surface,
              borderRadius: BorderRadius.circular(26),
              border: Border.all(
                color: _win ? accent.color : palette.surfaceBorder,
                width: _win ? 2 : 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: accent.color.withValues(alpha: _win ? 0.35 : 0.12),
                  blurRadius: 30,
                  offset: const Offset(0, 14),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(3, (i) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: AnimatedBuilder(
                    animation: Listenable.merge([_controllers[i], _winPulse]),
                    builder: (context, child) {
                      final t = _controllers[i].value;
                      final jitter = _controllers[i].isAnimating ? sin(t * pi * 14) * (1 - t) * 6 : 0.0;
                      final pulse = _win ? 1 + (_winPulse.value * 0.08) : 1.0;
                      return Transform.translate(
                        offset: Offset(0, jitter),
                        child: Transform.scale(scale: pulse, child: child),
                      );
                    },
                    child: Container(
                      width: 72,
                      height: 84,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: palette.backgroundAlt,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(_reels[i], style: const TextStyle(fontSize: 38)),
                    ),
                  ),
                );
              }),
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 26,
            child: AnimatedOpacity(
              opacity: _win ? 1 : 0,
              duration: const Duration(milliseconds: 200),
              child: Text(
                s.jackpot,
                style: TextStyle(
                  color: accent.color,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 2,
                ),
              ),
            ),
          ),
          const Spacer(),
          PrimaryActionButton(
            label: _spinning ? s.spinning : s.spin,
            accent: accent,
            icon: Icons.casino_rounded,
            onPressed: _spinning ? null : _spin,
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}
