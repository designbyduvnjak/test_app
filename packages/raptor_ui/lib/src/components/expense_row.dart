import 'package:flutter/widgets.dart';

import '../foundation/foundation.dart';
import '../icons/category.dart';
import '../tokens/colors.dart';
import '../tokens/layout.dart';
import '../tokens/typography.dart';
import 'category_tile.dart';

/// Figma: Expense Row. One expense in a list. Tap opens the expense preview.
///
/// Home shows day/time under the amount; the Expenses tab hides it because
/// rows are grouped by day under a [RaptorDateHeader].
class RaptorExpenseRow extends StatelessWidget {
  const RaptorExpenseRow({
    super.key,
    required this.category,
    required this.title,
    required this.person,
    required this.method,
    required this.amount,
    this.time,
    this.onTap,
    this.selected = false,
    this.showDivider = true,
  });

  final RaptorCategory category;

  /// Store name.
  final String title;
  final String person;

  /// "Cash" or "Card".
  final String method;

  /// Positive number; expenses never get a minus sign.
  final double amount;

  /// "Today, 15:01". Home only.
  final String? time;
  final VoidCallback? onTap;

  /// Extended: bulk edit on web.
  final bool selected;

  /// 1 px border/subtle from the text start. Off for the first row.
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final amountText = RaptorFormat.km(amount.abs());
    return RaptorPressable(
      onTap: onTap,
      selected: selected,
      semanticLabel: '$title, $amountText, ${category.label}, $person, $method${time != null ? ', $time' : ''}',
      builder: (context, states) {
        final hot = states.contains(WidgetState.pressed) || states.contains(WidgetState.hovered);
        final bg = selected ? RaptorColors.bgSelected : (hot ? RaptorColors.bgApp : null);
        return Stack(children: [
          if (showDivider)
            const Positioned(left: 52, right: 0, top: 0, child: SizedBox(height: 1, child: ColoredBox(color: RaptorColors.borderSubtle))),
          Container(
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(4),
              boxShadow: bg == null ? null : [BoxShadow(color: bg, spreadRadius: 8)],
            ),
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(children: [
              RaptorCategoryTile(category),
              const SizedBox(width: RaptorSpace.s12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: RaptorText.subheadlineMedium.copyWith(color: RaptorColors.textPrimary)),
                  Text('$person · $method', maxLines: 1, overflow: TextOverflow.ellipsis, style: RaptorText.footnote.copyWith(color: RaptorColors.textSecondary)),
                ]),
              ),
              const SizedBox(width: RaptorSpace.s12),
              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Text(amountText, style: RaptorText.subheadlineMedium.copyWith(color: RaptorColors.textPrimary, fontFeatures: const [FontFeature.tabularFigures()])),
                if (time != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 1),
                    child: Text(time!, style: RaptorText.footnote.copyWith(color: RaptorColors.textTertiary)),
                  ),
              ]),
            ]),
          ),
        ]);
      },
    );
  }
}

/// Date header above a day of expense rows: "Today", "27 November 2026".
class RaptorDateHeader extends StatelessWidget {
  const RaptorDateHeader(this.label, {super.key, this.first = false});

  final String label;

  /// No top padding for the first header in a list.
  final bool first;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: Padding(
        padding: EdgeInsets.only(top: first ? 0 : RaptorSpace.s16, bottom: RaptorSpace.s2),
        child: Text(label, style: RaptorText.footnote.copyWith(color: RaptorColors.textSecondary)),
      ),
    );
  }
}
