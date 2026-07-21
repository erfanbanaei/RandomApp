import 'package:flutter/widgets.dart';

/// Tiny hand-rolled localization layer — just two flat string maps (no ARB
/// codegen) since the app only ever needs English and Persian. Persian is
/// the default locale (see LocaleController); English is a toggle away.
class AppStrings {
  final bool isFa;

  const AppStrings._(this.isFa);

  static AppStrings of(BuildContext context) {
    return AppStrings._(Localizations.localeOf(context).languageCode == 'fa');
  }

  String _pick(String en, String fa) => isFa ? fa : en;

  static const _faDigits = ['۰', '۱', '۲', '۳', '۴', '۵', '۶', '۷', '۸', '۹'];

  /// Renders a number using Persian digits when the active language is
  /// Persian. Only ever applied to display-only numbers — editable fields
  /// (Min/Max) stay in standard digits so parsing/keyboards stay simple.
  String digits(int n) {
    if (!isFa) return '$n';
    final buf = StringBuffer();
    for (final ch in '$n'.split('')) {
      final d = int.tryParse(ch);
      buf.write(d != null ? _faDigits[d] : ch);
    }
    return buf.toString();
  }

  // App / home. The in-app header title is localized; the native launcher
  // label stays the English brand name "Random".
  String get appTitle => _pick('Random', 'تصادفی');
  String get homeSubtitle => _pick('Let chance decide.', 'بگذار شانس تصمیم بگیرد.');

  // Settings sheet
  String get settingsTitle => _pick('Settings', 'تنظیمات');
  String get appearance => _pick('Appearance', 'ظاهر');
  String get language => _pick('Language', 'زبان');
  String get themeLight => _pick('Light', 'روشن');
  String get themeDark => _pick('Dark', 'تیره');
  String get done => _pick('Done', 'تمام');

  // Tool names
  String get toolDice => _pick('Dice', 'تاس');
  String get toolCoin => _pick('Coin Flip', 'شیر یا خط');
  String get toolWheel => _pick('Wheel of Fortune', 'چرخ شانس');
  String get toolNumber => _pick('Random Number', 'عدد تصادفی');
  String get toolNamePicker => _pick('Name Picker', 'انتخاب اسم');
  String get toolCard => _pick('Random Card', 'کارت تصادفی');
  String get toolYesNo => _pick('Yes / No', 'بله / خیر');
  String get toolSlot => _pick('Slot Machine', 'ماشین شانس');

  // Shared actions
  String get roll => _pick('Roll', 'بنداز');
  String get rolling => _pick('Rolling…', 'در حال انداختن…');
  String get spin => _pick('Spin', 'بچرخان');
  String get spinning => _pick('Spinning…', 'در حال چرخش…');
  String get generate => _pick('Generate', 'تولید کن');
  String get flipCoin => _pick('Flip Coin', 'سکه را بینداز');
  String get flipping => _pick('Flipping…', 'در حال چرخش…');
  String get ask => _pick('Ask', 'بپرس');
  String get thinking => _pick('Thinking…', 'در حال فکر کردن…');
  String get drawCard => _pick('Draw Card', 'یک کارت بکش');
  String get drawAgain => _pick('Draw Again', 'دوباره بکش');
  String get pickAName => _pick('Pick a Name', 'یک اسم انتخاب کن');
  String get picking => _pick('Picking…', 'در حال انتخاب…');
  String get save => _pick('Save', 'ذخیره');

  // Dice
  String diceTotal(int total) => _pick('Total: $total', 'مجموع: ${digits(total)}');
  String diceCount(int count) => isFa ? '${digits(count)} تاس' : '$count ${count == 1 ? 'die' : 'dice'}';

  // Coin
  String get heads => _pick('HEADS', 'شیر');
  String get tails => _pick('TAILS', 'خط');

  // Wheel of fortune
  String get wheelOptionsTitle => _pick('Wheel Options', 'گزینه‌های چرخ');
  String get addOption => _pick('Add option', 'افزودن گزینه');
  String get maxOptions => _pick('Max 8 options', 'حداکثر ۸ گزینه');
  List<String> get wheelDefaults =>
      isFa ? ['بله', 'خیر', 'شاید', 'دوباره', 'روز شانس', 'رد شو'] : ['Yes', 'No', 'Maybe', 'Again', 'Lucky Day', 'Skip'];

  // Random number
  String get min => _pick('Min', 'حداقل');
  String get max => _pick('Max', 'حداکثر');
  String get minMaxError => _pick('Min must be less than max', 'حداقل باید کمتر از حداکثر باشد');

  // Name picker
  String get addAName => _pick('Add a name', 'یک اسم اضافه کن');
  String get maxNames => _pick('Max 20 names', 'حداکثر ۲۰ اسم');
  String get winner => _pick('Winner', 'برنده');
  List<String> get nameDefaults => isFa ? ['علی', 'سارا', 'رضا', 'نگار'] : ['Alex', 'Sam', 'Jordan', 'Riley'];

  // Random card
  String cardsLeft(int n) => _pick('$n cards left', '${digits(n)} کارت باقی‌مانده');

  // Yes / No
  String get yes => _pick('YES', 'بله');
  String get no => _pick('NO', 'خیر');

  // Slot machine
  String get jackpot => _pick('JACKPOT!', 'جکپات!');
}
