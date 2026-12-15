import 'package:flutter/widgets.dart';

import 'colors.dart';

/// 4 pt base grid with 8 pt steps for layout.
abstract final class RaptorSpace {
  static const double s2 = 2;
  static const double s4 = 4;
  static const double s6 = 6;
  static const double s8 = 8;
  static const double s12 = 12;
  static const double s16 = 16;
  static const double s20 = 20;
  static const double s24 = 24;
  static const double s32 = 32;
  static const double s40 = 40;
  static const double s48 = 48;

  /// Token name → value, with where it is used. Read by the design hub.
  static const List<(String, double, String)> all = [
    ('space/2', s2, 'hairline nudges'),
    ('space/4', s4, 'label to field, icon to text'),
    ('space/6', s6, 'chip gap, text stacks'),
    ('space/8', s8, 'related items, chip rows, min between targets'),
    ('space/12', s12, 'control padding, row gap'),
    ('space/16', s16, 'screen padding (min), group gap'),
    ('space/20', s20, 'screen padding (max), large button padding'),
    ('space/24', s24, 'group gap'),
    ('space/32', s32, 'section gap'),
    ('space/40', s40, 'large section gap'),
    ('space/48', s48, 'top of screen'),
  ];
}

/// Radius grows with element size.
abstract final class RaptorRadius {
  static const double xs = 6;
  static const double sm = 8;
  static const double md = 10;
  static const double lg = 12;
  static const double xl = 16;
  static const double xxl = 20;
  static const double sheet = 28;
  static const double full = 999;

  static const List<(String, double, String)> all = [
    ('radius/xs', xs, 'Tiny tiles'),
    ('radius/sm', sm, 'Menu options'),
    ('radius/md', md, 'Inputs, small buttons'),
    ('radius/lg', lg, 'Buttons, cards in sheets'),
    ('radius/xl', xl, 'Icon tiles, cards'),
    ('radius/2xl', xxl, 'Home cards'),
    ('radius/sheet', sheet, 'Bottom sheets'),
    ('radius/full', full, 'Chips, avatars'),
  ];
}

/// Control heights. 44 is the iOS minimum touch target, 48 the Android one.
abstract final class RaptorSize {
  static const double controlSm = 32;
  static const double controlMd = 44;
  static const double controlLg = 48;

  /// Minimum hit area, even when the visual is smaller.
  static const double minTarget = 44;
}

/// Shadows only for floating things: bottom nav, menus, toasts.
abstract final class RaptorElevation {
  static const nav = [BoxShadow(offset: Offset(0, 8), blurRadius: 24, color: Color(0x140B0B0C))];
  static const menu = [BoxShadow(offset: Offset(0, 12), blurRadius: 32, color: Color(0x1F101818))];
  static const toast = [BoxShadow(offset: Offset(0, 8), blurRadius: 12, color: Color(0x29000000))];
  static const sheet = [BoxShadow(offset: Offset(0, 12), blurRadius: 32, color: Color(0x29101818))];

  /// 2 px border/focus ring with a 2 px gap, for keyboard and switch control.
  static const focusRing = [
    BoxShadow(color: RaptorColors.borderFocus, spreadRadius: 4),
    BoxShadow(color: RaptorColors.bgSurface, spreadRadius: 2),
  ];

  static const List<(String, String, List<BoxShadow>, double)> all = [
    ('Elevation/Nav', '0 8 24 · #0B0B0C 8%', nav, RaptorRadius.sheet),
    ('Elevation/Menu', '0 12 32 · #101818 12%', menu, RaptorRadius.lg),
  ];
}

abstract final class RaptorMotion {
  static const fast = Duration(milliseconds: 150);
  static const medium = Duration(milliseconds: 200);
}
