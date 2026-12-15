import 'package:flutter/widgets.dart';

import '../foundation/foundation.dart';
import '../icons/raptor_icons.dart';
import '../tokens/colors.dart';
import '../tokens/layout.dart';
import '../tokens/typography.dart';

/// Figma: Bottom Nav / Add. The black 56 px circle in the centre of the
/// bottom nav. When [open], + turns into × and the add menu is shown above.
class RaptorAddButton extends StatelessWidget {
  const RaptorAddButton({super.key, required this.onPressed, this.open = false, this.lift = false});

  final VoidCallback? onPressed;
  final bool open;

  /// Shadow when it floats over content.
  final bool lift;

  @override
  Widget build(BuildContext context) {
    return RaptorPressable(
      onTap: onPressed,
      semanticLabel: open ? 'Close' : 'Add expense',
      builder: (context, states) => AnimatedScale(
        scale: states.contains(WidgetState.pressed) ? 0.94 : 1,
        duration: RaptorMotion.fast,
        child: Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: states.contains(WidgetState.pressed) ? RaptorColors.inverseHover : RaptorColors.bgInverse,
            shape: BoxShape.circle,
            boxShadow: [
              if (lift) const BoxShadow(offset: Offset(0, 8), blurRadius: 24, color: Color(0x290B0B0C)),
              if (states.contains(WidgetState.focused)) ...RaptorElevation.focusRing,
            ],
          ),
          alignment: Alignment.center,
          child: AnimatedRotation(
            turns: open ? 0.125 : 0,
            duration: RaptorMotion.medium,
            child: const RaptorIcon(RaptorIcons.plus, size: 24, color: RaptorColors.iconInverse),
          ),
        ),
      ),
    );
  }
}

@immutable
class RaptorAddMenuItem {
  const RaptorAddMenuItem({required this.icon, required this.title, required this.help, required this.onTap});
  final RaptorIconData icon;
  final String title;

  /// One line of help: what happens when chosen.
  final String help;
  final VoidCallback? onTap;
}

/// The menu that opens above the bottom nav from the Add button:
/// Scan receipt or Add manually.
class RaptorAddMenu extends StatelessWidget {
  const RaptorAddMenu({super.key, required this.items});

  final List<RaptorAddMenuItem> items;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 351),
        padding: const EdgeInsets.all(RaptorSpace.s8),
        decoration: BoxDecoration(
          color: RaptorColors.bgInverse,
          borderRadius: BorderRadius.circular(24),
          boxShadow: const [BoxShadow(offset: Offset(0, 12), blurRadius: 32, color: Color(0x3D0B0B0C))],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final item in items)
              RaptorPressable(
                onTap: item.onTap,
                semanticLabel: '${item.title}. ${item.help}',
                builder: (context, states) => AnimatedContainer(
                  duration: RaptorMotion.fast,
                  padding: const EdgeInsets.symmetric(vertical: 14, horizontal: RaptorSpace.s16),
                  decoration: BoxDecoration(
                    color: states.contains(WidgetState.pressed) || states.contains(WidgetState.hovered) || states.contains(WidgetState.focused)
                        ? const Color(0x14FFFFFF)
                        : const Color(0x00000000),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Row(children: [
                    RaptorIcon(item.icon, size: 24, color: RaptorColors.iconInverse),
                    const SizedBox(width: RaptorSpace.s16),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(item.title, style: RaptorText.bodyMedium.copyWith(color: RaptorColors.textInverse)),
                        const SizedBox(height: 2),
                        Text(item.help, style: RaptorText.footnote.copyWith(color: RaptorColors.textTertiary)),
                      ]),
                    ),
                  ]),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
