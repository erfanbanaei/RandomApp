import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Shared chrome for every tool screen: a minimal back button, a title
/// tinted with the tool's accent color, and generous centered content
/// so each screen keeps the same calm rhythm as the home grid.
class ToolScaffold extends StatelessWidget {
  final String title;
  final ToolAccent accent;
  final Widget child;
  final Widget? trailing;

  const ToolScaffold({
    super.key,
    required this.title,
    required this.accent,
    required this.child,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: AppColors.backgroundGradient,
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 4, 20, 4),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.of(context).maybePop(),
                      icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
                      color: AppColors.textSecondary,
                    ),
                    Expanded(
                      child: Text(
                        title,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              color: accent.color,
                            ),
                      ),
                    ),
                    SizedBox(width: trailing == null ? 40 : 0, child: trailing),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: child,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
