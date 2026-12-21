import 'package:flutter/widgets.dart';

import '../foundation/foundation.dart';
import '../tokens/colors.dart';
import '../tokens/layout.dart';
import '../tokens/typography.dart';

/// Figma: Tag. Read-only info pill with a dashed border. Not tappable, so it
/// looks different from Chip on purpose.
class RaptorTag extends StatelessWidget {
  const RaptorTag({super.key, required this.label, this.leading});

  final String label;

  /// 16–24 px: category glyph, avatar or cash/card icon.
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: const DashedBorderPainter(color: RaptorColors.borderDashed, radius: RaptorRadius.full),
      child: Container(
        height: 28,
        padding: const EdgeInsets.symmetric(horizontal: RaptorSpace.s12),
        decoration: BoxDecoration(color: RaptorColors.bgSurface, borderRadius: BorderRadius.circular(RaptorRadius.full)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (leading != null) ...[leading!, const SizedBox(width: RaptorSpace.s6)],
          Text(label, style: RaptorText.labelChip.copyWith(color: RaptorColors.textPrimary)),
        ]),
      ),
    );
  }
}
