import 'package:flutter/widgets.dart';

import '../foundation/foundation.dart';
import '../icons/raptor_icons.dart';
import '../tokens/colors.dart';
import '../tokens/layout.dart';
import '../tokens/typography.dart';

enum RaptorIconButtonVariant {
  /// White with a 1 px border. Tab screens top bar.
  outline,

  /// Grey fill. Back in flows.
  soft,

  /// No background. Close in sheets, ⋯ menus.
  ghost,

  /// Black fill.
  ink,
}

enum RaptorIconButtonSize {
  small(32, 16),
  sheet(36, 22),
  medium(44, 20),
  large(56, 24);

  RaptorIconButtonSize(this.box, this.icon);
  final double box, icon;
}

/// Figma: Top bar icon button. Round button with an icon or a profile initial.
class RaptorIconButton extends StatelessWidget {
  const RaptorIconButton({
    super.key,
    required this.semanticLabel,
    required this.onPressed,
    this.icon,
    this.initial,
    this.variant = RaptorIconButtonVariant.outline,
    this.size = RaptorIconButtonSize.medium,
    this.badge = false,
  }) : assert(icon != null || initial != null, 'Give the button an icon or an initial.');

  /// Required: icon-only buttons need an accessible name.
  final String semanticLabel;
  final VoidCallback? onPressed;
  final RaptorIconData? icon;

  /// Profile initial, e.g. "Z".
  final String? initial;
  final RaptorIconButtonVariant variant;
  final RaptorIconButtonSize size;

  /// Extended: unread dot.
  final bool badge;

  @override
  Widget build(BuildContext context) {
    return RaptorPressable(
      onTap: onPressed,
      semanticLabel: badge ? '$semanticLabel, unread' : semanticLabel,
      builder: (context, states) {
        final disabled = onPressed == null;
        final pressed = states.contains(WidgetState.pressed) || states.contains(WidgetState.hovered);
        final (Color bg, Color? border, Color fg) = switch (variant) {
          _ when disabled => (
              variant == RaptorIconButtonVariant.outline ? RaptorColors.bgSurface : const Color(0x00000000),
              variant == RaptorIconButtonVariant.outline ? RaptorColors.borderDisabled : null,
              RaptorColors.textTertiary,
            ),
          RaptorIconButtonVariant.outline =>
            (pressed ? RaptorColors.bgSubtle : RaptorColors.bgSurface, RaptorColors.borderDefault, RaptorColors.iconPrimary),
          RaptorIconButtonVariant.soft => (pressed ? RaptorColors.borderDefault : RaptorColors.bgSubtle, null, RaptorColors.iconPrimary),
          RaptorIconButtonVariant.ghost => (pressed ? RaptorColors.bgSubtle : const Color(0x00000000), null, RaptorColors.iconPrimary),
          RaptorIconButtonVariant.ink => (pressed ? RaptorColors.inverseHover : RaptorColors.bgInverse, null, RaptorColors.iconInverse),
        };
        final visual = AnimatedContainer(
          duration: RaptorMotion.fast,
          width: size.box,
          height: size.box,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: bg,
            shape: BoxShape.circle,
            border: border == null ? null : Border.all(color: border),
            boxShadow: states.contains(WidgetState.focused) ? RaptorElevation.focusRing : null,
          ),
          child: icon != null
              ? RaptorIcon(icon!, size: size.icon, color: fg)
              : Text(initial!, style: RaptorText.subheadlineMedium.copyWith(color: fg)),
        );
        return SizedBox(
          width: size.box < RaptorSize.minTarget ? RaptorSize.minTarget : size.box,
          height: size.box < RaptorSize.minTarget ? RaptorSize.minTarget : size.box,
          child: Center(
            child: Stack(clipBehavior: Clip.none, children: [
              visual,
              if (badge)
                Positioned(
                  top: size.box * 0.14,
                  right: size.box * 0.16,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: RaptorColors.statusDanger,
                      shape: BoxShape.circle,
                      border: Border.all(color: RaptorColors.bgSurface, width: 2, strokeAlign: BorderSide.strokeAlignOutside),
                    ),
                  ),
                ),
            ]),
          ),
        );
      },
    );
  }
}
