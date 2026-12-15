import 'package:flutter/widgets.dart';

import '../foundation/foundation.dart';
import '../tokens/colors.dart';
import '../tokens/layout.dart';
import '../tokens/typography.dart';

/// Figma: Receipt Item. One line from a scanned receipt, read-only.
/// The quantity line shows only for more than 1 piece or sold by weight.
class RaptorReceiptItem extends StatelessWidget {
  const RaptorReceiptItem({
    super.key,
    required this.name,
    required this.total,
    this.quantity = 1,
    this.unitPrice,
    this.unit = 'pcs',
  });

  final String name;
  final double total;
  final double quantity;
  final double? unitPrice;

  /// "pcs" or "kg".
  final String unit;

  bool get _showQuantity => quantity != 1 || unit != 'pcs';

  String get quantityLine {
    final q = quantity == quantity.roundToDouble() ? quantity.toStringAsFixed(0) : quantity.toStringAsFixed(3);
    final p = unitPrice ?? (quantity == 0 ? 0 : total / quantity);
    return '$q $unit × ${p.toStringAsFixed(2)}';
  }

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(name, style: RaptorText.subheadline.copyWith(color: RaptorColors.textPrimary)),
              if (_showQuantity) ...[
                const SizedBox(height: 3),
                Text(quantityLine, style: RaptorText.caption1.copyWith(color: RaptorColors.textTertiary)),
              ],
            ]),
          ),
          const SizedBox(width: RaptorSpace.s16),
          Text(RaptorFormat.km(total), style: RaptorText.subheadlineMedium.copyWith(color: RaptorColors.textPrimary)),
        ]),
      ),
    );
  }
}

/// Bordered box that holds receipt items, with dashed dividers between them.
class RaptorReceiptBox extends StatelessWidget {
  const RaptorReceiptBox({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 343),
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: RaptorColors.bgSurface,
        border: Border.all(color: RaptorColors.borderDefault),
        borderRadius: BorderRadius.circular(RaptorRadius.lg),
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) const RaptorDashedLine(),
          children[i],
        ],
      ]),
    );
  }
}
