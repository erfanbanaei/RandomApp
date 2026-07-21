import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../l10n/app_strings.dart';
import '../theme/app_feedback.dart';
import '../theme/app_theme.dart';
import '../widgets/primary_action_button.dart';
import '../widgets/tool_scaffold.dart';

class NumberScreen extends StatefulWidget {
  const NumberScreen({super.key});

  @override
  State<NumberScreen> createState() => _NumberScreenState();
}

class _NumberScreenState extends State<NumberScreen> with SingleTickerProviderStateMixin {
  final _random = Random();
  final _minController = TextEditingController(text: '1');
  final _maxController = TextEditingController(text: '100');

  late final AnimationController _popController;
  Timer? _tickTimer;
  int _result = 50;
  bool _rolling = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _popController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 260),
    );
  }

  void _generate() {
    if (_rolling) return;
    final min = int.tryParse(_minController.text);
    final max = int.tryParse(_maxController.text);
    if (min == null || max == null || min >= max) {
      setState(() => _error = AppStrings.of(context).minMaxError);
      return;
    }

    AppFeedback.action(AppSound.ding);
    setState(() {
      _error = null;
      _rolling = true;
    });

    final range = max - min + 1;
    var elapsed = 0;
    const step = 45;
    const totalDuration = 900;

    _tickTimer?.cancel();
    _tickTimer = Timer.periodic(const Duration(milliseconds: step), (timer) {
      elapsed += step;
      setState(() => _result = min + _random.nextInt(range));
      if (elapsed >= totalDuration) {
        timer.cancel();
        AppFeedback.tick();
        setState(() {
          _result = min + _random.nextInt(range);
          _rolling = false;
        });
        _popController.forward(from: 0);
      }
    });
  }

  @override
  void dispose() {
    _tickTimer?.cancel();
    _popController.dispose();
    _minController.dispose();
    _maxController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final s = AppStrings.of(context);
    return ToolScaffold(
      title: s.toolNumber,
      accent: ToolAccents.number,
      child: Column(
        children: [
          const Spacer(),
          AnimatedBuilder(
            animation: _popController,
            builder: (context, child) {
              final bounce = 1 + (sin(_popController.value * pi) * 0.12);
              return Transform.scale(scale: _rolling ? 1.0 : bounce, child: child);
            },
            child: Text(
              s.digits(_result),
              style: TextStyle(
                color: palette.textPrimary,
                fontSize: 72,
                fontWeight: FontWeight.w800,
                letterSpacing: -1,
              ),
            ),
          ),
          const Spacer(),
          Row(
            children: [
              Expanded(
                child: _RangeField(
                  label: s.min,
                  controller: _minController,
                  accent: ToolAccents.number,
                  enabled: !_rolling,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _RangeField(
                  label: s.max,
                  controller: _maxController,
                  accent: ToolAccents.number,
                  enabled: !_rolling,
                ),
              ),
            ],
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 180),
            child: _error == null
                ? const SizedBox(height: 18)
                : Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Text(
                      _error!,
                      style: TextStyle(color: palette.danger, fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                  ),
          ),
          const SizedBox(height: 18),
          PrimaryActionButton(
            label: _rolling ? s.rolling : s.generate,
            accent: ToolAccents.number,
            icon: Icons.shuffle_rounded,
            onPressed: _rolling ? null : _generate,
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

class _RangeField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final ToolAccent accent;
  final bool enabled;

  const _RangeField({
    required this.label,
    required this.controller,
    required this.accent,
    required this.enabled,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(color: palette.textSecondary, fontSize: 13, fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          enabled: enabled,
          textAlign: TextAlign.center,
          keyboardType: const TextInputType.numberWithOptions(signed: true),
          inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9-]'))],
          style: TextStyle(color: palette.textPrimary, fontWeight: FontWeight.w700, fontSize: 16),
          decoration: InputDecoration(
            filled: true,
            fillColor: palette.surface,
            contentPadding: const EdgeInsets.symmetric(vertical: 14),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: accent.color, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }
}
