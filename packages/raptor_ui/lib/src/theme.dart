import 'package:material_ui/material_ui.dart';

import 'tokens/colors.dart';
import 'tokens/typography.dart';

/// App-wide theme so plain Material widgets (scaffold, scrollbars, text
/// selection) match Raptor. Raptor components style themselves and don't
/// depend on it.
abstract final class RaptorTheme {
  static ThemeData light() {
    final base = ThemeData(useMaterial3: true, brightness: Brightness.light);
    return base.copyWith(
      scaffoldBackgroundColor: RaptorColors.bgSurface,
      colorScheme: base.colorScheme.copyWith(
        primary: RaptorColors.bgInverse,
        onPrimary: RaptorColors.textInverse,
        secondary: RaptorColors.borderFocus,
        error: RaptorColors.destructive,
        surface: RaptorColors.bgSurface,
        onSurface: RaptorColors.textPrimary,
      ),
      textTheme: base.textTheme.apply(fontFamily: 'Figtree', package: 'raptor_ui', bodyColor: RaptorColors.textPrimary, displayColor: RaptorColors.textPrimary),
      textSelectionTheme: const TextSelectionThemeData(
        cursorColor: RaptorColors.borderFocus,
        selectionColor: RaptorColors.bgAccentSoft,
        selectionHandleColor: RaptorColors.borderFocus,
      ),
      splashFactory: NoSplash.splashFactory,
      highlightColor: const Color(0x00000000),
    );
  }

  /// Default text style for places without a Raptor style.
  static const TextStyle defaultText = RaptorText.subheadline;
}
