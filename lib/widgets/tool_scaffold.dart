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
    final palette = context.palette;
    return Scaffold(
      backgroundColor: palette.background,
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: palette.backgroundGradient,
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          // Capped and centered so a tool doesn't smear across a desktop
          // browser window — these are single-column layouts, so they read
          // best at roughly phone-to-tablet width.
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 620),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(8, 4, 20, 4),
                    child: Row(
                      children: [
                        IconButton(
                          onPressed: () => Navigator.of(context).maybePop(),
                          // arrow_back_ios_new_rounded already has
                          // matchTextDirection: true baked into its IconData, so
                          // Flutter mirrors it for RTL on its own — manually
                          // swapping to a different (also auto-mirrored) icon
                          // here double-flipped it back to pointing the wrong way.
                          icon: const Icon(
                            Icons.arrow_back_ios_new_rounded,
                            size: 18,
                          ),
                          color: palette.textSecondary,
                        ),
                        Expanded(
                          child: Text(
                            title,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(color: accent.color),
                          ),
                        ),
                        SizedBox(
                          width: 44,
                          child: trailing ?? const SizedBox.shrink(),
                        ),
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
        ),
      ),
    );
  }
}
