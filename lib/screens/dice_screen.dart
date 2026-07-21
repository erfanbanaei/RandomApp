import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';
import '../theme/app_feedback.dart';
import '../theme/app_theme.dart';
import '../widgets/primary_action_button.dart';
import '../widgets/tool_scaffold.dart';

class DiceScreen extends StatefulWidget {
  const DiceScreen({super.key});

  @override
  State<DiceScreen> createState() => _DiceScreenState();
}

class _DiceScreenState extends State<DiceScreen> with TickerProviderStateMixin {
  static const _minDice = 1;
  static const _maxDice = 5;

  final _random = Random();
  int _diceCount = 2;
  List<int> _values = [4, 6];
  late List<AnimationController> _controllers;
  Timer? _tickTimer;
  bool _rolling = false;

  @override
  void initState() {
    super.initState();
    _controllers = _buildControllers(_diceCount);
  }

  List<AnimationController> _buildControllers(int count) {
    return List.generate(
      count,
      (i) => AnimationController(
        vsync: this,
        duration: Duration(milliseconds: 700 + i * 120),
      ),
    );
  }

  void _setDiceCount(int next) {
    if (_rolling || next < _minDice || next > _maxDice) return;
    AppFeedback.tap();
    setState(() {
      _diceCount = next;
      for (final c in _controllers) {
        c.dispose();
      }
      _controllers = _buildControllers(_diceCount);
      _values = List.generate(_diceCount, (_) => _random.nextInt(6) + 1);
    });
  }

  void _roll() {
    if (_rolling) return;
    AppFeedback.action(AppSound.dice);
    setState(() => _rolling = true);

    _tickTimer?.cancel();
    _tickTimer = Timer.periodic(const Duration(milliseconds: 60), (_) {
      setState(() {
        _values = List.generate(_diceCount, (_) => _random.nextInt(6) + 1);
      });
    });

    for (final c in _controllers) {
      c.forward(from: 0);
    }

    final longest = _controllers.map((c) => c.duration!).reduce(
          (a, b) => a > b ? a : b,
        );
    Future.delayed(longest, () {
      _tickTimer?.cancel();
      if (!mounted) return;
      setState(() {
        _values = List.generate(_diceCount, (_) => _random.nextInt(6) + 1);
        _rolling = false;
      });
    });
  }

  @override
  void dispose() {
    _tickTimer?.cancel();
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final total = _values.take(_diceCount).fold<int>(0, (a, b) => a + b);
    final palette = context.palette;
    final s = AppStrings.of(context);

    return ToolScaffold(
      title: s.toolDice,
      accent: ToolAccents.dice,
      child: Column(
        children: [
          const Spacer(),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 16,
            runSpacing: 16,
            children: List.generate(_diceCount, (i) {
              return AnimatedBuilder(
                animation: _controllers[i],
                builder: (context, child) {
                  final raw = _controllers[i].value;
                  final eased = Curves.easeOutCubic.transform(raw);
                  // Both multipliers must land on a whole multiple of 2π at
                  // eased==1, otherwise the die settles at a tilted angle
                  // instead of flat and readable.
                  final spinY = eased * pi * 4;
                  final spinX = eased * pi * 2;
                  final scale = 1 - (sin(raw * pi) * 0.08);
                  return Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.identity()
                      ..setEntry(3, 2, 0.002)
                      ..rotateX(spinX)
                      ..rotateY(spinY)
                      ..scaleByDouble(scale, scale, scale, 1),
                    child: child,
                  );
                },
                child: _DieFace(value: _values[i], accent: ToolAccents.dice, palette: palette),
              );
            }),
          ),
          const SizedBox(height: 20),
          AnimatedOpacity(
            opacity: _diceCount > 1 ? 1 : 0,
            duration: const Duration(milliseconds: 200),
            child: Text(
              s.diceTotal(total),
              style: TextStyle(
                color: palette.textSecondary,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const Spacer(),
          _DiceCountStepper(
            count: _diceCount,
            min: _minDice,
            max: _maxDice,
            enabled: !_rolling,
            onChanged: _setDiceCount,
          ),
          const SizedBox(height: 28),
          PrimaryActionButton(
            label: _rolling ? s.rolling : s.roll,
            accent: ToolAccents.dice,
            icon: Icons.casino_rounded,
            onPressed: _rolling ? null : _roll,
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

class _DiceCountStepper extends StatelessWidget {
  final int count;
  final int min;
  final int max;
  final bool enabled;
  final ValueChanged<int> onChanged;

  const _DiceCountStepper({
    required this.count,
    required this.min,
    required this.max,
    required this.enabled,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final s = AppStrings.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: palette.surfaceBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _StepButton(
            icon: Icons.remove_rounded,
            onTap: enabled ? () => onChanged(count - 1) : null,
          ),
          SizedBox(
            width: 56,
            child: Text(
              s.diceCount(count),
              textAlign: TextAlign.center,
              style: TextStyle(
                color: palette.textPrimary,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          _StepButton(
            icon: Icons.add_rounded,
            onTap: enabled ? () => onChanged(count + 1) : null,
          ),
        ],
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;

  const _StepButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final disabled = onTap == null;
    return InkResponse(
      onTap: onTap,
      radius: 24,
      child: Container(
        width: 36,
        height: 36,
        alignment: Alignment.center,
        child: Icon(
          icon,
          size: 18,
          color: disabled ? palette.textFaint : palette.textPrimary,
        ),
      ),
    );
  }
}

class _DieFace extends StatelessWidget {
  final int value;
  final ToolAccent accent;
  final AppPalette palette;

  const _DieFace({required this.value, required this.accent, required this.palette});

  static const Map<int, List<Alignment>> _pips = {
    1: [Alignment.center],
    2: [Alignment.topLeft, Alignment.bottomRight],
    3: [Alignment.topLeft, Alignment.center, Alignment.bottomRight],
    4: [Alignment.topLeft, Alignment.topRight, Alignment.bottomLeft, Alignment.bottomRight],
    5: [
      Alignment.topLeft,
      Alignment.topRight,
      Alignment.center,
      Alignment.bottomLeft,
      Alignment.bottomRight,
    ],
    6: [
      Alignment.topLeft,
      Alignment.topRight,
      Alignment.centerLeft,
      Alignment.centerRight,
      Alignment.bottomLeft,
      Alignment.bottomRight,
    ],
  };

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 68,
      height: 68,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [palette.surface, palette.backgroundAlt],
        ),
        border: Border.all(color: accent.color.withValues(alpha: 0.35)),
        boxShadow: [
          BoxShadow(
            color: accent.color.withValues(alpha: 0.18),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: (_pips[value] ?? _pips[1]!)
            .map(
              (alignment) => Align(
                alignment: alignment,
                child: Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: accent.color,
                  ),
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}
