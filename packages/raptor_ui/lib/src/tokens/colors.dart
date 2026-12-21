import 'package:flutter/widgets.dart';

/// A named colour, as it is called in Figma (file "RAPTOR 🔥").
@immutable
class ColorToken {
  const ColorToken(this.name, this.color, [this.aliasOf]);

  /// Figma variable name, e.g. `text/primary`.
  final String name;
  final Color color;

  /// The primitive this semantic token points to, e.g. `ink/900`.
  final String? aliasOf;

  String get hex => colorHex(color);
}

String colorHex(Color c) =>
    '#${(c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';

/// Raw values. Hidden from pickers in Figma; never used directly in components.
abstract final class RaptorPrimitives {
  static const white = Color(0xFFFFFFFF);
  static const ink900 = Color(0xFF0B0B0C);
  static const ink800 = Color(0xFF22262C);
  static const navy900 = Color(0xFF0F131C);
  static const gray700 = Color(0xFF3B4048);
  static const gray600 = Color(0xFF6B7079);
  static const gray500 = Color(0xFF80858E);
  static const gray400 = Color(0xFFA3A8AF);
  static const gray300 = Color(0xFFD3D6DB);
  static const gray250 = Color(0xFFDCDFE3);
  static const gray200 = Color(0xFFE4E6EA);
  static const gray150 = Color(0xFFF0F1F3);
  static const gray100 = Color(0xFFF2F3F5);
  static const gray50 = Color(0xFFFAFBFB);
  static const blue600 = Color(0xFF4A78C9);
  static const blue200 = Color(0xFFBFD9FF);
  static const blue50 = Color(0xFFF1F5FD);
  static const red600 = Color(0xFFD1343A);
  static const red50 = Color(0xFFFDECEC);
  static const green700 = Color(0xFF14803C);
  static const green50 = Color(0xFFE4F5EA);
  static const amber700 = Color(0xFFA15C00);
  static const amber50 = Color(0xFFFCF2E1);
  static const sky600 = Color(0xFF4583DC);
  static const sky400 = Color(0xFF95BFF9);
  static const midnight700 = Color(0xFF233A63);
  static const midnight400 = Color(0xFF6F87B3);
  static const midnight200 = Color(0xFFC6D1E5);

  static const List<ColorToken> all = [
    ColorToken('white', white),
    ColorToken('ink/900', ink900),
    ColorToken('ink/800', ink800),
    ColorToken('navy/900', navy900),
    ColorToken('gray/700', gray700),
    ColorToken('gray/600', gray600),
    ColorToken('gray/500', gray500),
    ColorToken('gray/400', gray400),
    ColorToken('gray/300', gray300),
    ColorToken('gray/250', gray250),
    ColorToken('gray/200', gray200),
    ColorToken('gray/150', gray150),
    ColorToken('gray/100', gray100),
    ColorToken('gray/50', gray50),
    ColorToken('blue/600', blue600),
    ColorToken('blue/200', blue200),
    ColorToken('blue/50', blue50),
    ColorToken('red/600', red600),
    ColorToken('red/50', red50),
    ColorToken('green/700', green700),
    ColorToken('green/50', green50),
    ColorToken('amber/700', amber700),
    ColorToken('amber/50', amber50),
    ColorToken('sky/600', sky600),
    ColorToken('sky/400', sky400),
    ColorToken('midnight/700', midnight700),
    ColorToken('midnight/400', midnight400),
    ColorToken('midnight/200', midnight200),
  ];
}

/// Semantic colours. Designs and code use these, so one change updates every screen.
abstract final class RaptorColors {
  // Text
  static const Color textPrimary = RaptorPrimitives.ink900;
  static const Color textSecondary = RaptorPrimitives.gray600;
  static const Color textTertiary = RaptorPrimitives.gray400;
  static const Color textBody = RaptorPrimitives.gray700;
  static const Color textInverse = RaptorPrimitives.white;
  static const Color textDanger = RaptorPrimitives.red600;
  static const Color textSuccess = RaptorPrimitives.green700;

  // Icon
  static const Color iconPrimary = RaptorPrimitives.ink900;
  static const Color iconSecondary = RaptorPrimitives.gray600;
  static const Color iconInverse = RaptorPrimitives.white;

  // Border
  static const Color borderDefault = RaptorPrimitives.gray200;
  static const Color borderSubtle = RaptorPrimitives.gray150;
  static const Color borderDashed = RaptorPrimitives.gray300;
  static const Color borderFocus = RaptorPrimitives.blue600;
  static const Color borderStrong = RaptorPrimitives.ink900;

  // Background
  static const Color bgApp = RaptorPrimitives.gray50;
  static const Color bgSurface = RaptorPrimitives.white;
  static const Color bgSubtle = RaptorPrimitives.gray100;
  static const Color bgInverse = RaptorPrimitives.ink900;
  static const Color bgHero = RaptorPrimitives.navy900;
  static const Color bgAccentSoft = RaptorPrimitives.blue200;
  static const Color bgSelected = RaptorPrimitives.blue50;

  // Status
  static const Color statusDanger = RaptorPrimitives.red600;
  static const Color statusDangerSoft = RaptorPrimitives.red50;
  static const Color statusSuccess = RaptorPrimitives.green700;
  static const Color statusSuccessSoft = RaptorPrimitives.green50;

  // Chart
  /// Slices of a category breakdown, largest first. Figma: Home / Where your
  /// money went. Unlike the category colours, these follow rank, not category.
  static const List<Color> chartSeries = [
    RaptorPrimitives.sky600,
    RaptorPrimitives.sky400,
    RaptorPrimitives.midnight700,
    RaptorPrimitives.midnight400,
    RaptorPrimitives.midnight200,
  ];

  // ---------------------------------------------------------------------
  // Open points: values drawn in Figma that are not tokens yet.
  // Kept here so they are used consistently until Figma decides.
  // ---------------------------------------------------------------------

  /// Destructive button, missing-price border and its error text.
  /// Figma uses #D6403A here, while red/600 is #D1343A.
  static const destructive = Color(0xFFD6403A);
  static const destructiveHover = Color(0xFFC2352F);

  /// Pressed / hover fill of the Primary button.
  static const Color inverseHover = RaptorPrimitives.ink800;

  /// Gauge fill on the Spending card. Not an app token.
  static const sky400 = Color(0xFF95BFF9);

  /// Toast action text.
  static const toastAction = Color(0xFF8CBEF0);

  /// Totals notice and info alert fill.
  static const infoSoft = Color(0xFFECF3FC);

  /// Missing-price field fill.
  static const errorFieldSoft = Color(0xFFFDF2F1);

  /// Search clear button.
  static const searchClear = Color(0xFFD1D4D9);

  /// Disabled Secondary button border.
  static const borderDisabled = Color(0xFFECEDF0);

  /// Dimmed screen behind sheets and dialogs.
  static const scrim = Color(0x730B0B0C);

  /// White veil over the screen while the Add menu is open (white at 72 %).
  static const veil = Color(0xB8FFFFFF);

  static const Map<String, List<ColorToken>> groups = {
    'Text': [
      ColorToken('text/primary', textPrimary, 'ink/900'),
      ColorToken('text/secondary', textSecondary, 'gray/600'),
      ColorToken('text/tertiary', textTertiary, 'gray/400'),
      ColorToken('text/body', textBody, 'gray/700'),
      ColorToken('text/inverse', textInverse, 'white'),
      ColorToken('text/danger', textDanger, 'red/600'),
      ColorToken('text/success', textSuccess, 'green/700'),
    ],
    'Status': [
      ColorToken('status/danger', statusDanger, 'red/600'),
      ColorToken('status/danger-soft', statusDangerSoft, 'red/50'),
      ColorToken('status/success', statusSuccess, 'green/700'),
      ColorToken('status/success-soft', statusSuccessSoft, 'green/50'),
    ],
    'Icon': [
      ColorToken('icon/primary', iconPrimary, 'ink/900'),
      ColorToken('icon/secondary', iconSecondary, 'gray/600'),
      ColorToken('icon/inverse', iconInverse, 'white'),
    ],
    'Border': [
      ColorToken('border/default', borderDefault, 'gray/200'),
      ColorToken('border/subtle', borderSubtle, 'gray/150'),
      ColorToken('border/dashed', borderDashed, 'gray/300'),
      ColorToken('border/focus', borderFocus, 'blue/600'),
      ColorToken('border/strong', borderStrong, 'ink/900'),
    ],
    'Background': [
      ColorToken('bg/app', bgApp, 'gray/50'),
      ColorToken('bg/surface', bgSurface, 'white'),
      ColorToken('bg/subtle', bgSubtle, 'gray/100'),
      ColorToken('bg/inverse', bgInverse, 'ink/900'),
      ColorToken('bg/hero', bgHero, 'navy/900'),
      ColorToken('bg/accent-soft', bgAccentSoft, 'blue/200'),
      ColorToken('bg/selected', bgSelected, 'blue/50'),
    ],
  };

  static const List<ColorToken> openPoints = [
    ColorToken('destructive (#D6403A)', destructive),
    ColorToken('toast action', toastAction),
    ColorToken('info soft', infoSoft),
    ColorToken('error field soft', errorFieldSoft),
    ColorToken('search clear', searchClear),
    ColorToken('border disabled', borderDisabled),
    ColorToken('sky/400 (gauge)', sky400),
    ColorToken('veil (white 72%)', veil),
  ];
}

/// Brand colours, for marketing surfaces. App screens use [RaptorColors].
abstract final class RaptorBrand {
  static const black = Color(0xFF0B0B0C);
  static const midnight = Color(0xFF0E1B33);
  static const sky = Color(0xFFBFD9FF);
  static const white = Color(0xFFFFFFFF);

  static const List<ColorToken> core = [
    ColorToken('Black', black),
    ColorToken('Midnight', midnight),
    ColorToken('Sky', sky),
    ColorToken('White', white),
  ];

  /// 100–900 scales. The int is the step that equals the core colour.
  static const Map<String, (List<Color>, int)> scales = {
    'Gray': ([
      Color(0xFFF5F6F7), Color(0xFFE7E9EC), Color(0xFFD1D5DA), Color(0xFFA9AFB7), Color(0xFF7D848D), //
      Color(0xFF5A6069), Color(0xFF3B4048), Color(0xFF22262C), Color(0xFF0B0B0C),
    ], 900),
    'Midnight': ([
      Color(0xFFE8EDF5), Color(0xFFC6D1E5), Color(0xFF9AACCD), Color(0xFF6F87B3), Color(0xFF4A679A), //
      Color(0xFF314E80), Color(0xFF233A63), Color(0xFF18294A), Color(0xFF0E1B33),
    ], 900),
    'Sky': ([
      Color(0xFFF4F8FE), Color(0xFFE6F0FF), Color(0xFFBFD9FF), Color(0xFF95BFF9), Color(0xFF6AA2F0), //
      Color(0xFF4583DC), Color(0xFF2E66BC), Color(0xFF234E92), Color(0xFF1A3868),
    ], 300),
  };
}
