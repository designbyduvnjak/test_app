import 'package:flutter/widgets.dart';

import '../foundation/foundation.dart';
import '../tokens/colors.dart';
import '../tokens/layout.dart';
import '../tokens/typography.dart';

/// Figma: Totals notice. Shown under Items total when the items don’t add
/// up to the amount paid, with a one-tap fix.
class RaptorTotalsNotice extends StatelessWidget {
  const RaptorTotalsNotice({super.key, required this.itemsTotal, required this.amountPaid, this.onUseItemsTotal});

  final double itemsTotal;
  final double amountPaid;

  /// "Use items total" sets the amount paid to the items total.
  final VoidCallback? onUseItemsTotal;

  @override
  Widget build(BuildContext context) {
    final diff = (amountPaid - itemsTotal).abs();
    final less = itemsTotal < amountPaid;
    return Semantics(
      liveRegion: true,
      container: true,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 350),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: RaptorSpace.s12),
        decoration: BoxDecoration(color: RaptorColors.infoSoft, borderRadius: BorderRadius.circular(RaptorRadius.lg)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
          Text(
            'Items add up to ${RaptorFormat.km(itemsTotal)}, ${RaptorFormat.km(diff)} ${less ? 'less' : 'more'} than the amount paid.',
            style: RaptorText.subheadline.copyWith(color: RaptorColors.textPrimary),
          ),
          if (onUseItemsTotal != null) ...[
            const SizedBox(height: RaptorSpace.s8),
            RaptorPressable(
              onTap: onUseItemsTotal,
              semanticLabel: 'Use items total',
              builder: (context, states) => Text(
                'Use items total',
                style: RaptorText.subheadlineSemiBold.copyWith(
                  color: RaptorColors.borderFocus,
                  decoration: states.contains(WidgetState.hovered) ? TextDecoration.underline : null,
                  decorationColor: RaptorColors.borderFocus,
                ),
              ),
            ),
          ],
        ]),
      ),
    );
  }
}
