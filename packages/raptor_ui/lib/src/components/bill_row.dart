import 'package:flutter/widgets.dart';

import '../foundation/foundation.dart';
import '../icons/raptor_icons.dart';
import '../tokens/colors.dart';
import '../tokens/layout.dart';
import '../tokens/typography.dart';
import 'button.dart';
import 'category_tile.dart';

enum RaptorBillStatus { comingUp, recurring, overdue, paid }

/// Figma: Bill row. Icon, name, amount · due text, and a small Mark paid.
class RaptorBillRow extends StatelessWidget {
  const RaptorBillRow({
    super.key,
    required this.name,
    required this.amount,
    required this.dueText,
    this.status = RaptorBillStatus.comingUp,
    this.onMarkPaid,
    this.onTap,
    this.showDivider = true,
  });

  final String name;
  final double amount;

  /// "Due in 1 day", "Overdue since 10 Nov", "Paid 2 Nov".
  final String dueText;
  final RaptorBillStatus status;
  final VoidCallback? onMarkPaid;
  final VoidCallback? onTap;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final paid = status == RaptorBillStatus.paid;
    final icon = switch (status) {
      RaptorBillStatus.recurring => RaptorIcons.repeat,
      RaptorBillStatus.paid => RaptorIcons.check,
      _ => RaptorIcons.bell,
    };
    final amountText = RaptorFormat.km(amount);
    final row = Container(
      padding: const EdgeInsets.symmetric(vertical: RaptorSpace.s12),
      decoration: BoxDecoration(
        border: showDivider ? const Border(top: BorderSide(color: RaptorColors.borderSubtle)) : null,
      ),
      child: Row(children: [
        RaptorIconCircle(icon, color: paid ? RaptorColors.iconSecondary : RaptorColors.iconPrimary),
        const SizedBox(width: RaptorSpace.s12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(name, style: RaptorText.body.copyWith(color: paid ? RaptorColors.textSecondary : RaptorColors.textPrimary)),
            Text.rich(
              TextSpan(style: RaptorText.footnote.copyWith(color: RaptorColors.textSecondary), children: [
                TextSpan(text: '$amountText · '),
                TextSpan(
                  text: dueText,
                  style: status == RaptorBillStatus.overdue ? const TextStyle(color: RaptorColors.textDanger) : null,
                ),
              ]),
            ),
          ]),
        ),
        if (!paid) ...[
          const SizedBox(width: RaptorSpace.s12),
          RaptorButton(label: 'Mark paid', size: RaptorButtonSize.small, onPressed: onMarkPaid),
        ],
      ]),
    );
    return MergeSemantics(child: GestureDetector(onTap: onTap, behavior: HitTestBehavior.opaque, child: row));
  }
}

/// Section of bills with a Headline title and a Footnote explanation.
class RaptorBillsSection extends StatelessWidget {
  const RaptorBillsSection({super.key, required this.title, this.description, required this.children});

  final String title;
  final String? description;
  final List<RaptorBillRow> children;

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
      Semantics(header: true, child: Text(title, style: RaptorText.headline.copyWith(color: RaptorColors.textPrimary))),
      if (description != null)
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Text(description!, style: RaptorText.footnote.copyWith(color: RaptorColors.textSecondary)),
        ),
      const SizedBox(height: RaptorSpace.s4),
      ...children,
    ]);
  }
}
