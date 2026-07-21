import 'dart:math';

import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';
import '../theme/app_feedback.dart';
import '../theme/app_theme.dart';
import '../widgets/primary_action_button.dart';
import '../widgets/tool_scaffold.dart';

class CoinScreen extends StatefulWidget {
  const CoinScreen({super.key});

  @override
  State<CoinScreen> createState() => _CoinScreenState();
}

class _CoinScreenState extends State<CoinScreen> with SingleTickerProviderStateMixin {
  final _random = Random();
  late final AnimationController _controller;
  late Animation<double> _spin;
  bool _heads = true;
  bool _flipping = false;
  bool _resultVisible = true;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 1300));
  }

  void _flip() {
    if (_flipping) return;
    AppFeedback.action(AppSound.coinFlip);
    final landsHeads = _random.nextBool();
    final extraTurns = 4 + _random.nextInt(2);
    final endValue = extraTurns + (landsHeads ? 0.0 : 0.5);

    _spin = Tween<double>(begin: 0, end: endValue).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );

    setState(() {
      _flipping = true;
      _resultVisible = false;
    });

    _controller.forward(from: 0).whenComplete(() {
      if (!mounted) return;
      AppFeedback.tick();
      setState(() {
        _heads = landsHeads;
        _flipping = false;
        _resultVisible = true;
      });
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
    return ToolScaffold(
      title: s.toolCoin,
      accent: ToolAccents.coin,
      child: Column(
        children: [
          const Spacer(),
          AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              final turns = _flipping ? _spin.value : (_heads ? 0.0 : 0.5);
              final angle = turns * pi * 2;
              final bounce = _flipping ? (1 - Curves.easeOut.transform(_controller.value)) * 26 : 0.0;
              final showFront = (angle % (pi * 2)) < pi / 2 || (angle % (pi * 2)) > pi * 1.5;
              return Transform.translate(
                offset: Offset(0, -bounce),
                child: Transform(
                  alignment: Alignment.center,
                  transform: Matrix4.identity()
                    ..setEntry(3, 2, 0.0025)
                    ..rotateY(angle),
                  child: showFront
                      ? _CoinFace(label: 'H', accent: ToolAccents.coin, palette: palette)
                      : _CoinFace(label: 'T', accent: ToolAccents.coin, palette: palette, flipped: true),
                ),
              );
            },
          ),
          const SizedBox(height: 28),
          AnimatedOpacity(
            opacity: _resultVisible ? 1 : 0,
            duration: const Duration(milliseconds: 220),
            child: Text(
              _heads ? s.heads : s.tails,
              style: TextStyle(
                color: palette.textPrimary,
                fontSize: 22,
                fontWeight: FontWeight.w700,
                letterSpacing: 2,
              ),
            ),
          ),
          const Spacer(),
          PrimaryActionButton(
            label: _flipping ? s.flipping : s.flipCoin,
            accent: ToolAccents.coin,
            icon: Icons.autorenew_rounded,
            onPressed: _flipping ? null : _flip,
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

class _CoinFace extends StatelessWidget {
  final String label;
  final ToolAccent accent;
  final AppPalette palette;
  final bool flipped;

  const _CoinFace({
    required this.label,
    required this.accent,
    required this.palette,
    this.flipped = false,
  });

  @override
  Widget build(BuildContext context) {
    return Transform(
      alignment: Alignment.center,
      transform: flipped ? Matrix4.rotationY(pi) : Matrix4.identity(),
      child: Container(
        width: 140,
        height: 140,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [accent.colorSoft, accent.color],
          ),
          border: Border.all(color: palette.background, width: 4),
          boxShadow: [
            BoxShadow(
              color: accent.color.withValues(alpha: 0.4),
              blurRadius: 30,
              offset: const Offset(0, 14),
            ),
          ],
        ),
        child: Container(
          width: 108,
          height: 108,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: palette.onAccent.withValues(alpha: 0.5), width: 2),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: palette.onAccent,
              fontSize: 44,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ),
    );
  }
}
