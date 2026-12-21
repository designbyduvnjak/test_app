import 'package:flutter/widgets.dart';

/// A named text style, as it is called in Figma.
@immutable
class TextStyleToken {
  const TextStyleToken(this.name, this.style, this.sample);
  final String name;
  final TextStyle style;
  final String sample;

  String get weightName => switch (style.fontWeight) {
        FontWeight.w400 => 'Regular',
        FontWeight.w500 => 'Medium',
        FontWeight.w600 => 'SemiBold',
        _ => '${style.fontWeight?.value}',
      };

  /// e.g. "Figtree Medium · 28/34 · −1%"
  String get spec {
    final size = style.fontSize!;
    final lh = (style.height! * size).round();
    final ls = style.letterSpacing ?? 0;
    final pct = ls == 0 ? '' : ' · ${(ls / size * 100).toStringAsFixed(ls / size * 100 % 1 == 0 ? 0 : 1).replaceFirst('-', '−')}%';
    return 'Figtree $weightName · ${size.round()}/$lh$pct';
  }
}

/// Figtree is the only typeface. The mobile scale is based on iOS Dynamic Type
/// default sizes, tuned one step down. 11 pt is the minimum.
///
/// Letter spacing in Figma is a percent; here it is converted to logical pixels.
abstract final class RaptorText {
  static const _f = 'Figtree';
  static const _p = 'raptor_ui';
  static const FontWeight _r = FontWeight.w400;
  static const FontWeight _m = FontWeight.w500;
  static const FontWeight _sb = FontWeight.w600;

  static const displayHero = TextStyle(fontFamily: _f, package: _p, fontWeight: _m, fontSize: 40, height: 44 / 40, letterSpacing: -0.8);
  static const displayLargeTitle = TextStyle(fontFamily: _f, package: _p, fontWeight: _m, fontSize: 28, height: 34 / 28, letterSpacing: -0.28);
  static const title1 = TextStyle(fontFamily: _f, package: _p, fontWeight: _m, fontSize: 24, height: 30 / 24, letterSpacing: -0.24);
  static const title2 = TextStyle(fontFamily: _f, package: _p, fontWeight: _m, fontSize: 20, height: 26 / 20, letterSpacing: -0.1);
  static const title3 = TextStyle(fontFamily: _f, package: _p, fontWeight: _m, fontSize: 18, height: 24 / 18, letterSpacing: -0.09);
  static const headline = TextStyle(fontFamily: _f, package: _p, fontWeight: _m, fontSize: 17, height: 22 / 17);
  static const section = TextStyle(fontFamily: _f, package: _p, fontWeight: _m, fontSize: 16, height: 21 / 16);
  static const body = TextStyle(fontFamily: _f, package: _p, fontWeight: _r, fontSize: 17, height: 22 / 17);
  static const bodyMedium = TextStyle(fontFamily: _f, package: _p, fontWeight: _m, fontSize: 17, height: 22 / 17);
  static const callout = TextStyle(fontFamily: _f, package: _p, fontWeight: _r, fontSize: 16, height: 21 / 16);
  static const subheadline = TextStyle(fontFamily: _f, package: _p, fontWeight: _r, fontSize: 15, height: 20 / 15);
  static const subheadlineMedium = TextStyle(fontFamily: _f, package: _p, fontWeight: _m, fontSize: 15, height: 20 / 15);
  static const subheadlineSemiBold = TextStyle(fontFamily: _f, package: _p, fontWeight: _sb, fontSize: 15, height: 20 / 15);
  static const labelButton = TextStyle(fontFamily: _f, package: _p, fontWeight: _m, fontSize: 15, height: 20 / 15);
  static const labelChip = TextStyle(fontFamily: _f, package: _p, fontWeight: _m, fontSize: 13, height: 18 / 13);
  static const footnote = TextStyle(fontFamily: _f, package: _p, fontWeight: _r, fontSize: 13, height: 18 / 13);
  static const caption1 = TextStyle(fontFamily: _f, package: _p, fontWeight: _r, fontSize: 12, height: 16 / 12);
  static const caption2 = TextStyle(fontFamily: _f, package: _p, fontWeight: _m, fontSize: 11, height: 13 / 11);
  static const caption2Bold = TextStyle(fontFamily: _f, package: _p, fontWeight: _sb, fontSize: 11, height: 13 / 11);

  /// Large number on Add new expense, step 1. RaptorAmountDisplay shrinks it
  /// to fit when a long amount is wider than the screen.
  static const amount = TextStyle(fontFamily: _f, package: _p, fontWeight: _m, fontSize: 72, height: 76 / 72, letterSpacing: -1.44);

  /// Keypad digits.
  static const keypad = TextStyle(fontFamily: _f, package: _p, fontWeight: _r, fontSize: 24, height: 30 / 24);

  // Brand styles: marketing and store visuals only.
  static const brandDisplay = TextStyle(fontFamily: _f, package: _p, fontWeight: _m, fontSize: 48, height: 52 / 48, letterSpacing: -0.96);
  static const brandTagline = TextStyle(fontFamily: _f, package: _p, fontWeight: _m, fontSize: 24, height: 30 / 24, letterSpacing: -0.12);
  static const brandEyebrow = TextStyle(fontFamily: _f, package: _p, fontWeight: _m, fontSize: 13, height: 16 / 13, letterSpacing: 1.04);

  /// The mobile scale, in Figma order. The design hub reads this list.
  static const List<TextStyleToken> scale = [
    TextStyleToken('Display/Hero', displayHero, '826.12 KM'),
    TextStyleToken('Display/Large Title', displayLargeTitle, 'Sunday, 29 November'),
    TextStyleToken('Title/Title 1', title1, '73.88 KM'),
    TextStyleToken('Title/Title 2', title2, 'Pekara Pongo · 4.20 KM'),
    TextStyleToken('Title/Title 3', title3, 'Pekara Pongo · 4.20 KM'),
    TextStyleToken('Title/Headline', headline, 'Filters'),
    TextStyleToken('Title/Section', section, 'Recent purchases'),
    TextStyleToken('Body/Body', body, 'Utilities'),
    TextStyleToken('Body/Body Medium', bodyMedium, 'Pekara Pongo · Groceries'),
    TextStyleToken('Body/Callout', callout, 'Pekara Pongo · Groceries · 4.20 KM'),
    TextStyleToken('Body/Subheadline', subheadline, 'Weekly shop for the house'),
    TextStyleToken('Body/Subheadline Medium', subheadlineMedium, 'Pekara Pongo · 4.20 KM'),
    TextStyleToken('Body/Subheadline SemiBold', subheadlineSemiBold, '4.70 KM'),
    TextStyleToken('Label/Button', labelButton, 'Save changes'),
    TextStyleToken('Label/Chip', labelChip, 'Groceries'),
    TextStyleToken('Caption/Footnote', footnote, 'Amer · Cash'),
    TextStyleToken('Caption/Caption 1', caption1, '2 pcs · 2.35 KM each'),
    TextStyleToken('Caption/Caption 2', caption2, 'Expenses'),
    TextStyleToken('Caption/Caption 2 Bold', caption2Bold, 'Home'),
  ];

  static const List<TextStyleToken> brand = [
    TextStyleToken('Brand/Display', brandDisplay, 'Every bill, seen.'),
    TextStyleToken('Brand/Tagline', brandTagline, 'Sharp eyes on household spending.'),
    TextStyleToken('Brand/Eyebrow', brandEyebrow, 'HOUSEHOLD SPENDING, SORTED'),
  ];
}
