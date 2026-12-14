import 'package:flutter/widgets.dart';

import '../tokens/colors.dart';
import '../tokens/layout.dart';
import '../tokens/typography.dart';
import 'money.dart';

/// Figma: Stat tiles. Small facts under the Insights chart.
class RaptorStatTile extends StatelessWidget {
  const RaptorStatTile({super.key, required this.label, required this.amount, this.caption});

  /// "Average per day".
  final String label;
  final double amount;

  /// "last 7 days", "Monday, 23 November".
  final String? caption;

  @override
  Widget build(BuildContext context) {
    final body = RaptorText.footnote.copyWith(color: RaptorColors.textBody);
    return MergeSemantics(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: RaptorSpace.s16, vertical: 14),
        decoration: BoxDecoration(color: RaptorColors.bgSubtle, borderRadius: BorderRadius.circular(RaptorRadius.xxl)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
          Text(label, style: body),
          const SizedBox(height: 14),
          RaptorMoney(amount, size: RaptorMoneySize.medium, currencySize: 12),
          if (caption != null)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(caption!, style: RaptorText.caption1.copyWith(color: RaptorColors.textBody)),
            ),
        ]),
      ),
    );
  }
}
