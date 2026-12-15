import 'package:flutter/widgets.dart';

import '../foundation/foundation.dart';
import '../icons/category.dart';
import '../icons/raptor_icons.dart';
import '../tokens/colors.dart';
import '../tokens/layout.dart';
import '../tokens/typography.dart';

enum RaptorChipVariant {
  /// Filter pills: active is black with white text.
  filter,

  /// Filters sheet and quick amounts: selected is grey with a black border.
  box,
}

enum RaptorChipSize {
  /// 34 high, Label/Chip 13/18. Filters, sheets, pickers.
  regular(34, RaptorText.labelChip),

  /// 44 high, Label/Button 15/20. Quick amounts, stretched to share a row.
  large(RaptorSize.controlMd, RaptorText.labelButton);

  const RaptorChipSize(this.height, this.label);
  final double height;
  final TextStyle label;
}

/// Figma: Chip. Selectable pill for every choice. 34 high, wraps in rows
/// with 8 gap. Given a fixed width (e.g. in an [Expanded]) it centres its
/// label, and shrinks the label if it doesn't fit.
class RaptorChip extends StatelessWidget {
  const RaptorChip({
    super.key,
    required this.label,
    this.selected = false,
    this.onTap,
    this.variant = RaptorChipVariant.filter,
    this.size = RaptorChipSize.regular,
    this.category,
    this.count,
    this.onRemove,
  });

  final String label;
  final bool selected;

  /// Null disables the chip.
  final VoidCallback? onTap;
  final RaptorChipVariant variant;
  final RaptorChipSize size;

  /// Shows the 16 px category glyph before the label.
  final RaptorCategory? category;

  /// Grey number after the label, e.g. how many expenses.
  final int? count;

  /// Removable chip (applied filter) with an × at the end.
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final removable = onRemove != null;
    return RaptorPressable(
      onTap: removable ? onRemove : onTap,
      selected: selected,
      semanticLabel: removable ? 'Remove $label' : label,
      builder: (context, states) {
        final disabled = states.contains(WidgetState.disabled) && !removable;
        final hover = states.contains(WidgetState.hovered);
        final active = selected && variant == RaptorChipVariant.filter && !removable;
        final boxed = removable || (selected && variant == RaptorChipVariant.box);
        final (Color bg, Color border, double bw, Color fg) = switch (null) {
          _ when disabled => (RaptorColors.bgSurface, RaptorColors.borderSubtle, 1.0, RaptorColors.textTertiary),
          _ when active => (RaptorColors.bgInverse, RaptorColors.borderStrong, 1.5, RaptorColors.textInverse),
          _ when boxed => (RaptorColors.bgSubtle, RaptorColors.borderStrong, 1.5, RaptorColors.textPrimary),
          _ when hover => (RaptorColors.bgApp, RaptorColors.borderDefault, 1.0, RaptorColors.textPrimary),
          _ => (RaptorColors.bgSurface, RaptorColors.borderDefault, 1.0, RaptorColors.textPrimary),
        };
        return AnimatedContainer(
          duration: RaptorMotion.fast,
          height: size.height,
          padding: EdgeInsets.only(left: RaptorSpace.s12, right: removable ? 10 : RaptorSpace.s12),
          decoration: BoxDecoration(
            color: bg,
            border: Border.all(color: border, width: bw),
            borderRadius: BorderRadius.circular(RaptorRadius.full),
            boxShadow: states.contains(WidgetState.focused) ? RaptorElevation.focusRing : null,
          ),
          child: Row(mainAxisSize: MainAxisSize.min, mainAxisAlignment: MainAxisAlignment.center, children: [
            if (category != null) ...[
              RaptorCategoryGlyph(category!, size: 16, color: fg, cutColor: bg),
              const SizedBox(width: RaptorSpace.s6),
            ],
            Flexible(
              child: FittedBox(fit: BoxFit.scaleDown, child: Text(label, style: size.label.copyWith(color: fg))),
            ),
            if (count != null) ...[
              const SizedBox(width: RaptorSpace.s6),
              Text(
                '$count',
                style: RaptorText.footnote.copyWith(color: active ? RaptorColors.textTertiary : RaptorColors.textSecondary),
              ),
            ],
            if (removable) ...[
              const SizedBox(width: RaptorSpace.s6),
              RaptorIcon(RaptorIcons.x, size: 14, strokeWidth: 2.2, color: fg),
            ],
          ]),
        );
      },
    );
  }
}
