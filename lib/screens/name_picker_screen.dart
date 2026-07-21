import 'dart:math';

import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';
import '../theme/app_feedback.dart';
import '../theme/app_theme.dart';
import '../widgets/primary_action_button.dart';
import '../widgets/tool_scaffold.dart';

class NamePickerScreen extends StatefulWidget {
  const NamePickerScreen({super.key});

  @override
  State<NamePickerScreen> createState() => _NamePickerScreenState();
}

class _NamePickerScreenState extends State<NamePickerScreen> {
  final _random = Random();
  final _inputController = TextEditingController();
  late List<String> _names;
  bool _namesInitialized = false;

  int? _highlightIndex;
  String? _winner;
  bool _picking = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_namesInitialized) {
      _names = List.of(AppStrings.of(context).nameDefaults);
      _namesInitialized = true;
    }
  }

  void _addName() {
    final text = _inputController.text.trim();
    if (text.isEmpty || _names.length >= 20) return;
    setState(() {
      _names.add(text);
      _inputController.clear();
      _winner = null;
    });
  }

  void _removeName(int index) {
    if (_picking) return;
    setState(() {
      _names.removeAt(index);
      _winner = null;
    });
  }

  Future<void> _pick() async {
    if (_picking || _names.length < 2) return;
    AppFeedback.action(AppSound.ding);
    final winnerIndex = _random.nextInt(_names.length);

    setState(() {
      _picking = true;
      _winner = null;
    });

    const steps = 16;
    for (var i = 0; i < steps; i++) {
      final delay = 55 + (i * i * 2);
      await Future.delayed(Duration(milliseconds: delay));
      if (!mounted) return;
      AppFeedback.tick();
      setState(() {
        _highlightIndex = i == steps - 1 ? winnerIndex : _random.nextInt(_names.length);
      });
    }

    if (!mounted) return;
    AppFeedback.success(AppSound.ding);
    setState(() {
      _picking = false;
      _winner = _names[winnerIndex];
    });
  }

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final s = AppStrings.of(context);
    return ToolScaffold(
      title: s.toolNamePicker,
      accent: ToolAccents.name,
      child: Column(
        children: [
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _inputController,
                  enabled: !_picking,
                  style: TextStyle(color: palette.textPrimary),
                  decoration: InputDecoration(
                    hintText: _names.length >= 20 ? s.maxNames : s.addAName,
                    hintStyle: TextStyle(color: palette.textFaint),
                    filled: true,
                    fillColor: palette.surface,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  onSubmitted: (_) => _addName(),
                ),
              ),
              const SizedBox(width: 10),
              IconButton.filled(
                onPressed: !_picking && _names.length < 20 ? _addName : null,
                icon: const Icon(Icons.add_rounded),
                style: IconButton.styleFrom(
                  backgroundColor: ToolAccents.name.color,
                  foregroundColor: palette.onAccent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Expanded(
            child: SingleChildScrollView(
              child: Wrap(
                spacing: 10,
                runSpacing: 10,
                children: List.generate(_names.length, (i) {
                  final isHighlighted = _highlightIndex == i && (_picking || _winner != null);
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 140),
                    curve: Curves.easeOut,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: isHighlighted ? ToolAccents.name.color : palette.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isHighlighted ? ToolAccents.name.color : palette.surfaceBorder,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _names[i],
                          style: TextStyle(
                            color: isHighlighted ? palette.onAccent : palette.textPrimary,
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                        if (!_picking) ...[
                          const SizedBox(width: 6),
                          GestureDetector(
                            onTap: () => _removeName(i),
                            child: Icon(
                              Icons.close_rounded,
                              size: 15,
                              color: isHighlighted ? palette.onAccent : palette.textFaint,
                            ),
                          ),
                        ],
                      ],
                    ),
                  );
                }),
              ),
            ),
          ),
          SizedBox(
            height: 44,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 240),
              child: _winner == null
                  ? const SizedBox.shrink()
                  : Column(
                      key: ValueKey(_winner),
                      children: [
                        Text(s.winner, style: TextStyle(color: palette.textSecondary, fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 1)),
                        const SizedBox(height: 4),
                        Text(
                          _winner!,
                          style: TextStyle(color: palette.textPrimary, fontSize: 20, fontWeight: FontWeight.w800),
                        ),
                      ],
                    ),
            ),
          ),
          const SizedBox(height: 18),
          PrimaryActionButton(
            label: _picking ? s.picking : s.pickAName,
            accent: ToolAccents.name,
            icon: Icons.person_search_rounded,
            onPressed: (!_picking && _names.length >= 2) ? _pick : null,
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}
