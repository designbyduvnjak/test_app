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

/// Figma: Chip. Selectable pill for every choice. 34 high, wraps in rows
/// with 8 gap.
class RaptorChip extends StatelessWidget {
  const RaptorChip({
    super.key,
    required this.label,
    this.selected = false,
    this.onTap,
    this.variant = RaptorChipVariant.filter,
    this.category,
    this.count,
    this.onRemove,
  });

  final String label;
  final bool selected;

  /// Null disables the chip.
  final VoidCallback? onTap;
  final RaptorChipVariant variant;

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
          height: 34,
          padding: EdgeInsets.only(left: RaptorSpace.s12, right: removable ? 10 : RaptorSpace.s12),
          decoration: BoxDecoration(
            color: bg,
            border: Border.all(color: border, width: bw),
            borderRadius: BorderRadius.circular(RaptorRadius.full),
            boxShadow: states.contains(WidgetState.focused) ? RaptorElevation.focusRing : null,
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            if (category != null) ...[
              RaptorCategoryGlyph(category!, size: 16, color: fg, cutColor: bg),
              const SizedBox(width: RaptorSpace.s6),
            ],
            Text(label, style: RaptorText.labelChip.copyWith(color: fg)),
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
