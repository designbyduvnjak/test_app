import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../tokens/colors.dart';

/// A 24 pt line icon. [figma] is true for icons drawn in the Figma file.
@immutable
class RaptorIconData {
  const RaptorIconData(this.name, this.body, {this.figma = true});
  final String name;
  final String body;
  final bool figma;
}

const _fs = 'stroke="currentColor" fill="none" stroke-linecap="round" stroke-linejoin="round"';

/// 24 pt line icons with a 1.8 stroke. Paths copied 1:1 from Figma.
abstract final class RaptorIcons {
  static const x = RaptorIconData('x', '<path d="M6 6L18 18M18 6L6 18" $_fs/>');
  static const pen = RaptorIconData('pen', '<path d="M4 20H8L19 9L15 5L4 16V20Z" $_fs/>');
  static const repeat = RaptorIconData('repeat',
      '<path d="M4 12C3.99827 10.3743 4.49187 8.78666 5.41506 7.44853C6.33824 6.11039 7.6472 5.08526 9.16759 4.50969C10.688 3.93411 12.3477 3.8354 13.9256 4.22669C15.5035 4.61799 16.9247 5.48073 18 6.7M20 4V8H16M20 12C20.0017 13.6257 19.5081 15.2133 18.5849 16.5515C17.6618 17.8896 16.3528 18.9147 14.8324 19.4903C13.312 20.0659 11.6523 20.1646 10.0744 19.7733C8.49653 19.382 7.07529 18.5193 6 17.3M4 20V16H8" $_fs/>');
  static const cash = RaptorIconData('cash',
      '<path d="M5.5 6H18.5C19.8807 6 21 7.11929 21 8.5V15.5C21 16.8807 19.8807 18 18.5 18H5.5C4.11929 18 3 16.8807 3 15.5V8.5C3 7.11929 4.11929 6 5.5 6Z" $_fs/><path d="M14.5 12C14.5 13.3807 13.3807 14.5 12 14.5C10.6193 14.5 9.5 13.3807 9.5 12C9.5 10.6193 10.6193 9.5 12 9.5C13.3807 9.5 14.5 10.6193 14.5 12Z" $_fs/>');
  static const card = RaptorIconData('card',
      '<path d="M5.5 5.5H18.5C19.8807 5.5 21 6.61929 21 8V16C21 17.3807 19.8807 18.5 18.5 18.5H5.5C4.11929 18.5 3 17.3807 3 16V8C3 6.61929 4.11929 5.5 5.5 5.5Z" $_fs/><path d="M3 10H21M7 15H10" $_fs/>');
  static const bell = RaptorIconData('bell',
      '<path d="M6 16V11C6 9.4087 6.63214 7.88258 7.75736 6.75736C8.88258 5.63214 10.4087 5 12 5C13.5913 5 15.1174 5.63214 16.2426 6.75736C17.3679 7.88258 18 9.4087 18 11V16L19.5 18H4.5L6 16Z" $_fs/><path d="M10 20C10 20.5304 10.2107 21.0391 10.5858 21.4142C10.9609 21.7893 11.4696 22 12 22C12.5304 22 13.0391 21.7893 13.4142 21.4142C13.7893 21.0391 14 20.5304 14 20" $_fs/>');
  static const home = RaptorIconData('home', '<path d="M4 10.5L12 4L20 10.5V20H4V10.5Z" $_fs/><path d="M10 20V15H14V20" $_fs/>');
  static const plus = RaptorIconData('plus', '<path d="M12 5V19M5 12H19" $_fs/>');
  static const search = RaptorIconData('search',
      '<path d="M17.5 11C17.5 14.5899 14.5899 17.5 11 17.5C7.41015 17.5 4.5 14.5899 4.5 11C4.5 7.41015 7.41015 4.5 11 4.5C14.5899 4.5 17.5 7.41015 17.5 11Z" $_fs/><path d="M20 20L16 16" $_fs/>');
  static const chevronRight = RaptorIconData('chevron-right', '<path d="M9 6L15 12L9 18" $_fs/>');
  static const chevronDown = RaptorIconData('chevron-down', '<path d="M6 9L12 15L18 9" $_fs/>');
  static const chevronLeft = RaptorIconData('chevron-left', '<path d="M15 6L9 12L15 18" $_fs/>');
  static const chevronUp = RaptorIconData('chevron-up', '<path d="M6 15L12 9L18 15" $_fs/>');
  static const check = RaptorIconData('check', '<path d="M5 12L10 17L19 7" $_fs/>');
  static const clock = RaptorIconData('clock',
      '<path d="M20 12C20 16.4183 16.4183 20 12 20C7.58172 20 4 16.4183 4 12C4 7.58172 7.58172 4 12 4C16.4183 4 20 7.58172 20 12Z" $_fs/><path d="M12 8V12L15 14" $_fs/>');
  static const trash = RaptorIconData('trash', '<path d="M4 7H20M10 11V17M14 11V17M6 7L7 20H17L18 7M9 7V4H15V7" $_fs/>');
  static const list = RaptorIconData('list', '<path d="M9 6H20M9 12H20M9 18H20M4.5 6H4.51M4.5 12H4.51M4.5 18H4.51" $_fs/>');
  static const calendar = RaptorIconData('calendar',
      '<path d="M7 5H17C18.6569 5 20 6.34315 20 8V17C20 18.6569 18.6569 20 17 20H7C5.34315 20 4 18.6569 4 17V8C4 6.34315 5.34315 5 7 5Z" $_fs/><path d="M4 10H20M8 3V7M16 3V7" $_fs/>');
  static const chart = RaptorIconData('chart', '<path d="M5 20V12M10 20V6M15 20V11M20 20V4" $_fs/>');
  static const filter = RaptorIconData('filter',
      '<path d="M4 7H14M18 7H20M4 17H8M12 17H20" $_fs/><path d="M18 7C18 8.10457 17.1046 9 16 9C14.8954 9 14 8.10457 14 7C14 5.89543 14.8954 5 16 5C17.1046 5 18 5.89543 18 7Z" $_fs/><path d="M12 17C12 18.1046 11.1046 19 10 19C8.89543 19 8 18.1046 8 17C8 15.8954 8.89543 15 10 15C11.1046 15 12 15.8954 12 17Z" $_fs/>');
  static const more = RaptorIconData('more',
      '<path d="M6 13.2C6.66274 13.2 7.2 12.6627 7.2 12C7.2 11.3373 6.66274 10.8 6 10.8C5.33726 10.8 4.8 11.3373 4.8 12C4.8 12.6627 5.33726 13.2 6 13.2ZM12 13.2C12.6627 13.2 13.2 12.6627 13.2 12C13.2 11.3373 12.6627 10.8 12 10.8C11.3373 10.8 10.8 11.3373 10.8 12C10.8 12.6627 11.3373 13.2 12 13.2ZM18 13.2C18.6627 13.2 19.2 12.6627 19.2 12C19.2 11.3373 18.6627 10.8 18 10.8C17.3373 10.8 16.8 11.3373 16.8 12C16.8 12.6627 17.3373 13.2 18 13.2Z" fill="currentColor" stroke="currentColor" stroke-width="1.8"/>');
  static const camera = RaptorIconData('camera',
      '<path d="M4 8.5C4 7.83696 4.26339 7.20107 4.73223 6.73223C5.20107 6.26339 5.83696 6 6.5 6H8.2L10 4H14L15.8 6H17.5C18.163 6 18.7989 6.26339 19.2678 6.73223C19.7366 7.20107 20 7.83696 20 8.5V16.5C20 17.163 19.7366 17.7989 19.2678 18.2678C18.7989 18.7366 18.163 19 17.5 19H6.5C5.83696 19 5.20107 18.7366 4.73223 18.2678C4.26339 17.7989 4 17.163 4 16.5V8.5Z" $_fs/><path d="M15.5 12.5C15.5 14.433 13.933 16 12 16C10.067 16 8.5 14.433 8.5 12.5C8.5 10.567 10.067 9 12 9C13.933 9 15.5 10.567 15.5 12.5Z" $_fs/>');

  // Extra icons used by components but not drawn in Figma yet.
  static const backspace = RaptorIconData('backspace',
      '<path d="M9 6h10.5A1.5 1.5 0 0 1 21 7.5v9a1.5 1.5 0 0 1-1.5 1.5H9l-6-6z" $_fs/><path d="m12 9.5 5 5M17 9.5l-5 5" $_fs/>', figma: false);
  static const info = RaptorIconData('info', '<circle cx="12" cy="12" r="9.5" $_fs/><path d="M12 16v-4.5M12 8h.01" $_fs/>', figma: false);
  static const alert = RaptorIconData('alert',
      '<path d="M10.3 3.9 1.8 18a2 2 0 0 0 1.7 3h17a2 2 0 0 0 1.7-3L13.7 3.9a2 2 0 0 0-3.4 0z" $_fs/><path d="M12 9v4M12 17h.01" $_fs/>', figma: false);
  static const lock = RaptorIconData('lock', '<rect x="4" y="11" width="16" height="10" rx="2.5" $_fs/><path d="M8 11V7a4 4 0 0 1 8 0v4" $_fs/>', figma: false);
  static const checkCircle = RaptorIconData('check-circle', '<circle cx="12" cy="12" r="9.5" $_fs/><path d="m8 12 3 3 5-6" $_fs/>', figma: false);
  static const xCircle = RaptorIconData('x-circle', '<circle cx="12" cy="12" r="9.5" $_fs/><path d="m15 9-6 6M9 9l6 6" $_fs/>', figma: false);
  static const user = RaptorIconData('user', '<circle cx="12" cy="8" r="4" $_fs/><path d="M4 21c0-4 4-6 8-6s8 2 8 6" $_fs/>', figma: false);
  static const receipt = RaptorIconData('receipt',
      '<path d="M5 3h14v18l-2.5-1.5L14 21l-2-1.5L10 21l-2.5-1.5L5 21z" $_fs/><path d="M9 8h6M9 12h6M9 16h3" $_fs/>', figma: false);
  static const copy = RaptorIconData('copy',
      '<rect x="9" y="9" width="12" height="12" rx="2.5" $_fs/><path d="M5 15H4.5A1.5 1.5 0 0 1 3 13.5v-9A1.5 1.5 0 0 1 4.5 3h9A1.5 1.5 0 0 1 15 4.5V5" $_fs/>', figma: false);
  static const arrowRight = RaptorIconData('arrow-right', '<path d="M5 12h14M13 6l6 6-6 6" $_fs/>', figma: false);
  static const arrowLeft = RaptorIconData('arrow-left', '<path d="M19 12H5M11 6l-6 6 6 6" $_fs/>', figma: false);
  static const arrowUpRight = RaptorIconData('arrow-up-right', '<path d="M7 17 17 7M8 7h9v9" $_fs/>', figma: false);
  static const commit = RaptorIconData('commit', '<circle cx="12" cy="12" r="3.5" $_fs/><path d="M3 12h5.5M15.5 12H21" $_fs/>', figma: false);
  static const tag = RaptorIconData('tag',
      '<path d="M20.6 13.4 13.4 20.6a2 2 0 0 1-2.8 0L3 13V3h10l7.6 7.6a2 2 0 0 1 0 2.8z" $_fs/><circle cx="7.5" cy="7.5" r="1.5" $_fs/>', figma: false);

  static const List<RaptorIconData> all = [
    x, pen, repeat, cash, card, bell, home, plus, search, chevronRight, chevronDown, chevronLeft, check, clock, //
    trash, list, calendar, chart, filter, more, camera,
    chevronUp, backspace, info, alert, lock, checkCircle, xCircle, user, receipt, copy, arrowRight, arrowLeft,
    arrowUpRight, commit, tag,
  ];
}

/// Draws a [RaptorIconData]. Colour follows the icon/* tokens.
class RaptorIcon extends StatelessWidget {
  const RaptorIcon(this.icon, {super.key, this.size = 24, this.color, this.strokeWidth = 1.8, this.semanticLabel});

  final RaptorIconData icon;
  final double size;
  final Color? color;
  final double strokeWidth;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final c = color ?? DefaultTextStyle.of(context).style.color ?? RaptorColors.iconPrimary;
    final svg = '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" stroke-width="$strokeWidth">${icon.body}</svg>';
    return SvgPicture.string(
      svg,
      width: size,
      height: size,
      theme: SvgTheme(currentColor: c),
      semanticsLabel: semanticLabel,
      excludeFromSemantics: semanticLabel == null,
    );
  }
}
