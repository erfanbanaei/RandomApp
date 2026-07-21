import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';
import '../theme/app_theme.dart';
import '../theme/locale_controller.dart';
import '../theme/theme_controller.dart';

/// Opens the iOS-style settings sheet from the bottom. Theme and language
/// both live here now (the home header used to carry separate toggles).
Future<void> showSettingsSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    barrierColor: Colors.black.withValues(alpha: 0.4),
    builder: (_) => const _SettingsSheet(),
  );
}

class _SettingsSheet extends StatelessWidget {
  const _SettingsSheet();

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final s = AppStrings.of(context);

    return SafeArea(
      top: false,
      child: Container(
        margin: const EdgeInsets.all(10),
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 18),
        decoration: BoxDecoration(
          color: palette.surface,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: palette.surfaceBorder),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Grabber
            Center(
              child: Container(
                width: 40,
                height: 5,
                decoration: BoxDecoration(
                  color: palette.textFaint.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              s.settingsTitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: palette.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 20),
            _SettingRow(
              label: s.appearance,
              child: ValueListenableBuilder<ThemeMode>(
                valueListenable: themeController,
                builder: (context, mode, _) {
                  return _Segmented<ThemeMode>(
                    groupValue: mode == ThemeMode.light ? ThemeMode.light : ThemeMode.dark,
                    palette: palette,
                    onChanged: (v) => themeController.value = v,
                    segments: {
                      ThemeMode.light: _iconLabel(Icons.light_mode_rounded, s.themeLight),
                      ThemeMode.dark: _iconLabel(Icons.dark_mode_rounded, s.themeDark),
                    },
                  );
                },
              ),
            ),
            const SizedBox(height: 14),
            _SettingRow(
              label: s.language,
              child: ValueListenableBuilder<Locale>(
                valueListenable: localeController,
                builder: (context, locale, _) {
                  return _Segmented<String>(
                    groupValue: locale.languageCode == 'fa' ? 'fa' : 'en',
                    palette: palette,
                    onChanged: (v) => localeController.value = Locale(v),
                    segments: const {
                      'fa': Text('فارسی'),
                      'en': Text('English'),
                    },
                  );
                },
              ),
            ),
            const SizedBox(height: 22),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => Navigator.of(context).pop(),
                style: FilledButton.styleFrom(
                  backgroundColor: ToolAccents.dice.color,
                  foregroundColor: palette.onAccent,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: Text(s.done, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _iconLabel(IconData icon, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16),
        const SizedBox(width: 6),
        Text(label),
      ],
    );
  }
}

class _SettingRow extends StatelessWidget {
  final String label;
  final Widget child;

  const _SettingRow({required this.label, required this.child});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 4, bottom: 8),
          child: Text(
            label,
            style: TextStyle(
              color: palette.textSecondary,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        child,
      ],
    );
  }
}

/// Thin wrapper over [CupertinoSlidingSegmentedControl] so both settings
/// use the same iOS look and palette-aware colors.
class _Segmented<T extends Object> extends StatelessWidget {
  final T groupValue;
  final Map<T, Widget> segments;
  final ValueChanged<T> onChanged;
  final AppPalette palette;

  const _Segmented({
    required this.groupValue,
    required this.segments,
    required this.onChanged,
    required this.palette,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: CupertinoSlidingSegmentedControl<T>(
        groupValue: groupValue,
        backgroundColor: palette.background,
        thumbColor: ToolAccents.dice.color,
        padding: const EdgeInsets.all(4),
        onValueChanged: (v) {
          if (v != null) onChanged(v);
        },
        children: segments.map(
          (key, widget) => MapEntry(
            key,
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: DefaultTextStyle.merge(
                style: TextStyle(
                  color: key == groupValue ? palette.onAccent : palette.textPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
                child: IconTheme.merge(
                  data: IconThemeData(
                    color: key == groupValue ? palette.onAccent : palette.textPrimary,
                  ),
                  child: widget,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
