import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Global on/off switch for sound + haptics across every tool. Defaults to
/// on; a single mute button on the home screen controls both together —
/// see [AppFeedback] below for how screens actually trigger them.
class FeedbackSettingsController extends ValueNotifier<bool> {
  FeedbackSettingsController() : super(true);

  void toggle() => value = !value;
}

final feedbackSettings = FeedbackSettingsController();

/// The bundled sound-effect files under assets/sounds/, one per tool (plus
/// a generic "ding" for tools that don't have a dedicated effect).
enum AppSound {
  dice('sounds/dice.mp3'),
  coinFlip('sounds/coin_flip.mp3'),
  wheelSpin('sounds/wheel_spin.mp3'),
  cardFlip('sounds/card_flip.mp3'),
  jackpot('sounds/machine_jackpot.mp3'),
  ding('sounds/ding.mp3');

  final String assetPath;
  const AppSound(this.assetPath);
}

/// Sound + haptic triggers every tool screen calls at the same few moments
/// (tap, main action, result tick, big reveal). Centralizing it here means
/// each screen never has to check [feedbackSettings] itself, and a fresh
/// [AudioPlayer] per call keeps overlapping effects (e.g. three slot reels
/// stopping close together) from cutting each other off.
class AppFeedback {
  AppFeedback._();

  static void _play(AppSound sound) {
    final player = AudioPlayer();
    player
        .play(AssetSource(sound.assetPath))
        .catchError((_) {})
        .whenComplete(player.dispose);
  }

  /// Light tap — stepper +/-, adding a chip, deleting an option.
  static void tap() {
    if (!feedbackSettings.value) return;
    HapticFeedback.selectionClick();
  }

  /// The main "do the random thing" action — roll, spin, flip, draw, ask.
  static void action(AppSound sound) {
    if (!feedbackSettings.value) return;
    HapticFeedback.mediumImpact();
    _play(sound);
  }

  /// A small settle — one slot reel stopping, one step of a name shuffle.
  static void tick([AppSound? sound]) {
    if (!feedbackSettings.value) return;
    HapticFeedback.lightImpact();
    if (sound != null) _play(sound);
  }

  /// The big reveal — jackpot, wheel winner, final yes/no answer.
  static void success(AppSound sound) {
    if (!feedbackSettings.value) return;
    HapticFeedback.heavyImpact();
    _play(sound);
  }
}
