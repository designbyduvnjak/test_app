import 'package:flutter/widgets.dart';

import '../foundation/foundation.dart';
import '../icons/category.dart';
import '../tokens/colors.dart';
import '../tokens/layout.dart';
import '../tokens/typography.dart';
import 'category_tile.dart';
import 'chip.dart';

enum RaptorCategoryPickerLayout {
  /// Add new expense, step 2: chips with their glyph. The active one is black.
  chips,

  /// Onboarding: 48 px tiles with a label underneath.
  tiles,
}

/// Figma: Category picker. One category is always active.
class RaptorCategoryPicker extends StatelessWidget {
  const RaptorCategoryPicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.categories = RaptorCategory.values,
    this.layout = RaptorCategoryPickerLayout.chips,
  });

  final RaptorCategory value;
  final ValueChanged<RaptorCategory> onChanged;
  final List<RaptorCategory> categories;
  final RaptorCategoryPickerLayout layout;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Category',
      container: true,
      child: switch (layout) {
        RaptorCategoryPickerLayout.chips => Wrap(
            spacing: RaptorSpace.s8,
            runSpacing: RaptorSpace.s8,
            children: [
              for (final c in categories)
                RaptorChip(label: c.label, category: c, selected: c == value, onTap: () => onChanged(c)),
            ],
          ),
        RaptorCategoryPickerLayout.tiles => Wrap(
            spacing: RaptorSpace.s12,
            runSpacing: RaptorSpace.s16,
            children: [
              for (final c in categories)
                RaptorPressable(
                  onTap: () => onChanged(c),
                  selected: c == value,
                  semanticLabel: c.label,
                  builder: (context, states) => SizedBox(
                    width: 72,
                    child: Column(children: [
                      AnimatedContainer(
                        duration: RaptorMotion.fast,
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(RaptorRadius.lg + 2),
                          border: Border.all(
                            color: c == value ? RaptorColors.borderStrong : const Color(0x00000000),
                            width: 1.5,
                          ),
                        ),
                        child: RaptorCategoryTile(c, size: RaptorCategoryTileSize.lg),
                      ),
                      const SizedBox(height: RaptorSpace.s6),
                      Text(
                        c.label.split(' ').first,
                        style: RaptorText.labelChip.copyWith(
                          color: c == value ? RaptorColors.textPrimary : RaptorColors.textSecondary,
                        ),
                      ),
                    ]),
                  ),
                ),
            ],
          ),
      },
    );
  }
}
