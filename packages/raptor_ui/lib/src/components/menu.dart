import 'package:flutter/widgets.dart';

import '../foundation/foundation.dart';
import '../icons/raptor_icons.dart';
import '../tokens/colors.dart';
import '../tokens/layout.dart';
import '../tokens/typography.dart';
import 'icon_button.dart';

@immutable
class RaptorMenuOption {
  const RaptorMenuOption({required this.label, this.icon, this.onTap, this.destructive = false, this.selected = false});

  /// Verb + object: "Edit expense".
  final String label;
  final RaptorIconData? icon;
  final VoidCallback? onTap;

  /// Red and always last.
  final bool destructive;
  final bool selected;
}

/// Figma: Menu. Floating action menu opened from ⋯.
class RaptorMenu extends StatelessWidget {
  const RaptorMenu({super.key, required this.options});

  final List<RaptorMenuOption> options;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 232,
      padding: const EdgeInsets.all(RaptorSpace.s6),
      decoration: BoxDecoration(
        color: RaptorColors.bgSurface,
        border: Border.all(color: RaptorColors.borderDefault),
        borderRadius: BorderRadius.circular(RaptorRadius.lg),
        boxShadow: RaptorElevation.menu,
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        for (final o in options)
          RaptorPressable(
            onTap: o.onTap,
            selected: o.selected,
            semanticLabel: o.label,
            builder: (context, states) {
              final fg = o.destructive ? RaptorColors.textDanger : RaptorColors.textPrimary;
              final hot = states.contains(WidgetState.hovered) || states.contains(WidgetState.pressed) || states.contains(WidgetState.focused);
              return Container(
                height: RaptorSize.controlMd,
                padding: const EdgeInsets.symmetric(horizontal: RaptorSpace.s12),
                decoration: BoxDecoration(
                  color: o.selected ? RaptorColors.bgSelected : (hot ? RaptorColors.bgApp : null),
                  borderRadius: BorderRadius.circular(RaptorRadius.sm),
                ),
                child: Row(children: [
                  Expanded(child: Text(o.label, style: RaptorText.subheadline.copyWith(color: fg))),
                  if (o.icon != null)
                    RaptorIcon(o.icon!, size: 18, color: o.selected ? RaptorColors.borderFocus : fg),
                ]),
              );
            },
          ),
      ]),
    );
  }
}

/// A ⋯ button that opens a [RaptorMenu] under it, right aligned.
class RaptorMenuButton extends StatefulWidget {
  const RaptorMenuButton({super.key, required this.options, this.semanticLabel = 'More options'});

  final List<RaptorMenuOption> options;
  final String semanticLabel;

  @override
  State<RaptorMenuButton> createState() => _RaptorMenuButtonState();
}

class _RaptorMenuButtonState extends State<RaptorMenuButton> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    return RaptorPopover(
      open: _open,
      alignEnd: true,
      gap: RaptorSpace.s8,
      onDismiss: () => setState(() => _open = false),
      popover: RaptorMenu(options: [
        for (final o in widget.options)
          RaptorMenuOption(
            label: o.label,
            icon: o.icon,
            destructive: o.destructive,
            selected: o.selected,
            onTap: () {
              setState(() => _open = false);
              o.onTap?.call();
            },
          ),
      ]),
      child: RaptorIconButton(
        semanticLabel: widget.semanticLabel,
        icon: RaptorIcons.more,
        variant: RaptorIconButtonVariant.ghost,
        onPressed: () => setState(() => _open = !_open),
      ),
    );
  }
}
