import 'dart:math';

import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';
import '../theme/app_feedback.dart';
import '../theme/app_theme.dart';
import '../widgets/primary_action_button.dart';
import '../widgets/tool_scaffold.dart';

class PlayingCard {
  final String rank;
  final String suit;
  final bool isRed;

  const PlayingCard({required this.rank, required this.suit, required this.isRed});
}

class CardScreen extends StatefulWidget {
  const CardScreen({super.key});

  @override
  State<CardScreen> createState() => _CardScreenState();
}

class _CardScreenState extends State<CardScreen> with SingleTickerProviderStateMixin {
  static const _ranks = ['A', '2', '3', '4', '5', '6', '7', '8', '9', '10', 'J', 'Q', 'K'];
  static const _suits = [
    ('♠', false),
    ('♥', true),
    ('♦', true),
    ('♣', false),
  ];

  final _random = Random();
  late List<PlayingCard> _deck;
  int _pointer = 0;
  PlayingCard? _current;
  bool _flipping = false;

  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 550));
    _deck = _freshDeck();
  }

  List<PlayingCard> _freshDeck() {
    final deck = [
      for (final suit in _suits)
        for (final rank in _ranks) PlayingCard(rank: rank, suit: suit.$1, isRed: suit.$2),
    ];
    deck.shuffle(_random);
    return deck;
  }

  void _draw() {
    if (_flipping) return;
    AppFeedback.action(AppSound.cardFlip);
    if (_pointer >= _deck.length) {
      _deck = _freshDeck();
      _pointer = 0;
    }
    final next = _deck[_pointer];
    _pointer++;

    setState(() {
      _flipping = true;
      _current = next;
    });

    _controller.forward(from: 0).whenComplete(() {
      if (!mounted) return;
      AppFeedback.tick();
      setState(() => _flipping = false);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final remaining = _deck.length - _pointer;
    final palette = context.palette;
    final s = AppStrings.of(context);

    return ToolScaffold(
      title: s.toolCard,
      accent: ToolAccents.card,
      child: Column(
        children: [
          const Spacer(),
          AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              final angle = Curves.easeOutCubic.transform(_controller.value) * pi;
              final showFace = _current != null && _controller.value > 0.5;
              return Transform(
                alignment: Alignment.center,
                transform: Matrix4.identity()
                  ..setEntry(3, 2, 0.0018)
                  ..rotateY(angle),
                child: showFace
                    ? Transform(
                        alignment: Alignment.center,
                        transform: Matrix4.rotationY(pi),
                        child: _CardFace(card: _current, palette: palette),
                      )
                    : _CardBack(palette: palette),
              );
            },
          ),
          const SizedBox(height: 20),
          Text(
            s.cardsLeft(remaining),
            style: TextStyle(color: palette.textSecondary, fontSize: 13, fontWeight: FontWeight.w600),
          ),
          const Spacer(),
          PrimaryActionButton(
            label: _current == null ? s.drawCard : s.drawAgain,
            accent: ToolAccents.card,
            icon: Icons.style_rounded,
            onPressed: _flipping ? null : _draw,
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

class _CardBack extends StatelessWidget {
  final AppPalette palette;

  const _CardBack({required this.palette});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 140,
      height: 196,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [ToolAccents.card.color.withValues(alpha: 0.85), palette.backgroundAlt],
        ),
        border: Border.all(color: palette.background, width: 4),
        boxShadow: [
          BoxShadow(color: ToolAccents.card.color.withValues(alpha: 0.25), blurRadius: 24, offset: const Offset(0, 12)),
        ],
      ),
      child: Center(
        child: Icon(Icons.auto_awesome_rounded, color: palette.onAccent.withValues(alpha: 0.5), size: 34),
      ),
    );
  }
}

class _CardFace extends StatelessWidget {
  final PlayingCard? card;
  final AppPalette palette;

  const _CardFace({required this.card, required this.palette});

  // Playing cards render as physical paper cards regardless of app theme —
  // ink colors are fixed, not palette-driven. The previous version used
  // AppColors.textPrimary (near-white) for black suits, which was invisible
  // on this cream background — that was the "blank white card" bug.
  static const _blackInk = Color(0xFF1B1D22);
  static const _redInk = Color(0xFFD1495B);
  static const _paper = Color(0xFFF5F1E8);

  @override
  Widget build(BuildContext context) {
    final c = card;
    if (c == null) return const SizedBox(width: 140, height: 196);
    final color = c.isRed ? _redInk : _blackInk;

    return Container(
      width: 140,
      height: 196,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _paper,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: palette.background, width: 4),
        boxShadow: [
          BoxShadow(color: ToolAccents.card.color.withValues(alpha: 0.25), blurRadius: 24, offset: const Offset(0, 12)),
        ],
      ),
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(c.rank, style: TextStyle(color: color, fontSize: 20, fontWeight: FontWeight.w800)),
              Text(c.suit, style: TextStyle(color: color, fontSize: 16)),
            ],
          ),
          Center(
            child: Text(c.suit, style: TextStyle(color: color, fontSize: 52)),
          ),
          Positioned(
            right: 0,
            bottom: 0,
            child: Transform.rotate(
              angle: pi,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(c.rank, style: TextStyle(color: color, fontSize: 20, fontWeight: FontWeight.w800)),
                  Text(c.suit, style: TextStyle(color: color, fontSize: 16)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
