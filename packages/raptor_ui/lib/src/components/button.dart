import 'package:flutter/widgets.dart';

import '../foundation/foundation.dart';
import '../icons/raptor_icons.dart';
import '../tokens/colors.dart';
import '../tokens/layout.dart';
import '../tokens/typography.dart';

enum RaptorButtonVariant {
  /// Main action. One per screen or sheet.
  primary,

  /// The alternative next to Primary.
  secondary,

  /// Low-emphasis action next to a title.
  ghost,

  /// Irreversible, high-risk actions only, such as deleting an expense.
  destructive,

  /// Extended: marketing and dark promo surfaces only.
  sky,
}

enum RaptorButtonSize {
  /// 48 high. Default; full width at the bottom on mobile.
  large(RaptorSize.controlLg, 20, 18),

  /// 32 high. Rows and cards. Keeps a 44 px hit area.
  small(RaptorSize.controlSm, 12, 16);

  const RaptorButtonSize(this.height, this.padding, this.iconSize);
  final double height, padding, iconSize;
}

/// Figma: Button.
class RaptorButton extends StatelessWidget {
  const RaptorButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = RaptorButtonVariant.primary,
    this.size = RaptorButtonSize.large,
    this.icon,
    this.trailingIcon,
    this.loading = false,
    this.fullWidth = false,
  });

  /// Start with a verb: "Save expense", "Mark paid".
  final String label;

  /// Null disables the button.
  final VoidCallback? onPressed;
  final RaptorButtonVariant variant;
  final RaptorButtonSize size;
  final RaptorIconData? icon;
  final RaptorIconData? trailingIcon;

  /// Replaces the content with a spinner, keeps the width and blocks taps.
  final bool loading;
  final bool fullWidth;

  @override
  Widget build(BuildContext context) {
    return RaptorPressable(
      onTap: loading ? null : onPressed,
      semanticLabel: loading ? '$label, loading' : label,
      builder: (context, states) {
        final disabled = onPressed == null;
        final active = states.contains(WidgetState.pressed) || states.contains(WidgetState.hovered);
        final (bg, fg, border) = _colors(disabled, active, states.contains(WidgetState.pressed));
        final ghost = variant == RaptorButtonVariant.ghost;
        final gap = ghost ? RaptorSpace.s4 : RaptorSpace.s8;
        final text = Text(
          label,
          maxLines: 1,
          style: (size == RaptorButtonSize.large ? RaptorText.labelButton : RaptorText.labelChip).copyWith(color: fg),
        );
        Widget content = Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[RaptorIcon(icon!, size: size.iconSize, color: fg), SizedBox(width: gap)],
            Flexible(child: text),
            if (trailingIcon != null) ...[SizedBox(width: gap), RaptorIcon(trailingIcon!, size: size.iconSize, color: fg)],
          ],
        );
        if (loading) {
          content = Stack(alignment: Alignment.center, children: [
            Opacity(opacity: 0, child: content),
            RaptorSpinner(color: fg),
          ]);
        }
        final button = AnimatedScale(
          scale: states.contains(WidgetState.pressed) ? 0.98 : 1,
          duration: RaptorMotion.fast,
          child: AnimatedContainer(
            duration: RaptorMotion.fast,
            height: size.height,
            width: fullWidth ? double.infinity : null,
            padding: EdgeInsets.symmetric(horizontal: ghost ? RaptorSpace.s8 : size.padding),
            // Only centre in a full-width button; alignment makes a box fill its parent.
            alignment: fullWidth ? Alignment.center : null,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(RaptorRadius.full),
              border: border == null ? null : Border.all(color: border),
              boxShadow: states.contains(WidgetState.focused) ? RaptorElevation.focusRing : null,
            ),
            child: content,
          ),
        );
        // Small buttons keep a 44 px hit area around a 32 px visual.
        if (size == RaptorButtonSize.small) {
          return ConstrainedBox(
            constraints: const BoxConstraints(minHeight: RaptorSize.minTarget),
            child: Align(widthFactor: 1, heightFactor: 1, child: button),
          );
        }
        return button;
      },
    );
  }

  (Color bg, Color fg, Color? border) _colors(bool disabled, bool active, bool pressed) {
    const fgDisabled = RaptorColors.textTertiary;
    switch (variant) {
      case RaptorButtonVariant.primary:
        if (disabled) return (RaptorColors.borderDefault, fgDisabled, null);
        return (active ? RaptorColors.inverseHover : RaptorColors.bgInverse, RaptorColors.textInverse, null);
      case RaptorButtonVariant.secondary:
        if (disabled) return (RaptorColors.bgSurface, fgDisabled, RaptorColors.borderDisabled);
        return (
          pressed ? RaptorColors.bgSubtle : (active ? RaptorColors.bgApp : RaptorColors.bgSurface),
          RaptorColors.textPrimary,
          RaptorColors.borderDefault,
        );
      case RaptorButtonVariant.ghost:
        if (disabled) return (const Color(0x00000000), fgDisabled, null);
        return (active ? RaptorColors.bgSubtle : const Color(0x00000000), RaptorColors.textPrimary, null);
      case RaptorButtonVariant.destructive:
        if (disabled) return (RaptorColors.borderDefault, fgDisabled, null);
        return (active ? RaptorColors.destructiveHover : RaptorColors.destructive, RaptorColors.textInverse, null);
      case RaptorButtonVariant.sky:
        if (disabled) return (RaptorColors.borderDefault, fgDisabled, null);
        return (active ? RaptorColors.sky400 : RaptorColors.bgAccentSoft, RaptorColors.textPrimary, null);
    }
  }
}
