import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';
import '../models/tool_item.dart';
import '../theme/app_theme.dart';
import '../widgets/settings_sheet.dart';
import '../widgets/tool_card.dart';
import 'card_screen.dart';
import 'coin_screen.dart';
import 'dice_screen.dart';
import 'name_picker_screen.dart';
import 'number_screen.dart';
import 'slot_machine_screen.dart';
import 'wheel_screen.dart';
import 'yes_no_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  List<ToolItem> _tools(AppStrings s) => [
    ToolItem(
      title: s.toolDice,
      emoji: '🎲',
      accent: ToolAccents.dice,
      builder: (_) => const DiceScreen(),
    ),
    ToolItem(
      title: s.toolCoin,
      emoji: '🪙',
      accent: ToolAccents.coin,
      builder: (_) => const CoinScreen(),
    ),
    ToolItem(
      title: s.toolWheel,
      emoji: '🎡',
      accent: ToolAccents.wheel,
      builder: (_) => const WheelScreen(),
    ),
    ToolItem(
      title: s.toolNumber,
      emoji: '🔢',
      accent: ToolAccents.number,
      builder: (_) => const NumberScreen(),
    ),
    ToolItem(
      title: s.toolNamePicker,
      emoji: '👤',
      accent: ToolAccents.name,
      builder: (_) => const NamePickerScreen(),
    ),
    ToolItem(
      title: s.toolCard,
      emoji: '🎴',
      accent: ToolAccents.card,
      builder: (_) => const CardScreen(),
    ),
    ToolItem(
      title: s.toolYesNo,
      emoji: '🎯',
      accent: ToolAccents.yesNo,
      builder: (_) => const YesNoScreen(),
    ),
    ToolItem(
      title: s.toolSlot,
      emoji: '🎰',
      accent: ToolAccents.slot,
      builder: (_) => const SlotMachineScreen(),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final s = AppStrings.of(context);
    final tools = _tools(s);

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
          // The grid used to be a hard-coded 2 columns, which blew the cards
          // up to absurd sizes on a desktop browser. Columns now scale with
          // the viewport and the whole page is capped to a comfortable
          // reading width so it stays centered instead of stretching edge to
          // edge on a wide monitor.
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final columns = width < 560
                  ? 2
                  : width < 900
                  ? 3
                  : 4;
              final isWide = width >= 560;

              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1120),
                  child: CustomScrollView(
                    slivers: [
                      SliverPadding(
                        padding: EdgeInsets.fromLTRB(
                          24,
                          isWide ? 28 : 18,
                          24,
                          6,
                        ),
                        sliver: SliverToBoxAdapter(
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      s.appTitle,
                                      style: TextStyle(
                                        fontSize: isWide ? 34 : 28,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: -0.5,
                                      ),
                                    ),
                                    Text(
                                      s.homeSubtitle,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: isWide ? 15 : 13.5,
                                        fontWeight: FontWeight.w400,
                                        color: palette.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              _SettingsButton(palette: palette),
                            ],
                          ),
                        ),
                      ),
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                        sliver: SliverGrid(
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: columns,
                                mainAxisSpacing: 14,
                                crossAxisSpacing: 14,
                                childAspectRatio: 1.02,
                              ),
                          delegate: SliverChildBuilderDelegate(
                            (context, index) => ToolCard(item: tools[index]),
                            childCount: tools.length,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// The single header control: a gear that opens the settings sheet
/// (theme + language). Styled as a soft iOS-like circular button.
class _SettingsButton extends StatelessWidget {
  final AppPalette palette;

  const _SettingsButton({required this.palette});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => showSettingsSheet(context),
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: palette.surface,
          shape: BoxShape.circle,
          border: Border.all(color: palette.surfaceBorder),
        ),
        child: Icon(
          Icons.settings_rounded,
          color: palette.textSecondary,
          size: 21,
        ),
      ),
    );
  }
}
