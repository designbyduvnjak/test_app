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

/// Figma: Home / Bills / Bill row. Due-date tile, name, a status line and the
/// amount. Home lists unpaid bills first, then the latest paid one, greyed out.
class RaptorBillDueRow extends StatelessWidget {
  const RaptorBillDueRow({
    super.key,
    required this.name,
    required this.amount,
    required this.statusText,
    this.dueDate,
    this.status = RaptorBillStatus.comingUp,
    this.onTap,
  });

  final String name;
  final double amount;

  /// "Overdue · 19 days", "Due tomorrow", "Paid on 1 Nov".
  final String statusText;

  /// Shown in the tile. Null shows a calendar icon instead.
  final DateTime? dueDate;
  final RaptorBillStatus status;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final paid = status == RaptorBillStatus.paid;
    final overdue = status == RaptorBillStatus.overdue;
    final amountText = RaptorFormat.km(amount);
    return RaptorPressable(
      onTap: onTap,
      semanticLabel: '$name, $amountText, $statusText',
      builder: (context, states) {
        final hot = states.contains(WidgetState.pressed) || states.contains(WidgetState.hovered);
        return Container(
          decoration: BoxDecoration(
            color: hot ? RaptorColors.bgApp : null,
            borderRadius: BorderRadius.circular(4),
            boxShadow: hot ? const [BoxShadow(color: RaptorColors.bgApp, spreadRadius: 8)] : null,
          ),
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(children: [
            RaptorBillDateTile(date: dueDate, status: status),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: RaptorText.subheadlineMedium.copyWith(color: paid ? RaptorColors.textSecondary : RaptorColors.textPrimary),
                ),
                Text(
                  statusText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: RaptorText.footnote.copyWith(
                    color: overdue ? RaptorColors.textDanger : (paid ? RaptorColors.textTertiary : RaptorColors.textSecondary),
                  ),
                ),
              ]),
            ),
            const SizedBox(width: 14),
            Text(
              amountText,
              style: RaptorText.subheadlineMedium.copyWith(
                color: paid ? RaptorColors.textTertiary : RaptorColors.textPrimary,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ]),
        );
      },
    );
  }
}

/// 40 px tile with the month and day a bill is due. Red when overdue, grey
/// when paid.
class RaptorBillDateTile extends StatelessWidget {
  const RaptorBillDateTile({super.key, required this.date, this.status = RaptorBillStatus.comingUp});

  final DateTime? date;
  final RaptorBillStatus status;

  static const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

  @override
  Widget build(BuildContext context) {
    final (Color month, Color day) = switch (status) {
      RaptorBillStatus.overdue => (RaptorColors.textDanger, RaptorColors.textDanger),
      RaptorBillStatus.paid => (RaptorColors.textTertiary, RaptorColors.textSecondary),
      _ => (RaptorColors.textSecondary, RaptorColors.textPrimary),
    };
    final d = date;
    return ExcludeSemantics(
      child: Container(
        width: 40,
        height: 40,
        padding: d == null ? null : const EdgeInsets.only(top: 3),
        decoration: BoxDecoration(
          color: RaptorColors.bgSurface,
          border: Border.all(color: RaptorColors.borderDefault),
          borderRadius: BorderRadius.circular(RaptorRadius.md),
        ),
        alignment: Alignment.center,
        child: d == null
            ? RaptorIcon(RaptorIcons.calendar, size: 18, color: month)
            : Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Text(_months[d.month - 1], style: RaptorText.caption2.copyWith(color: month)),
                Text('${d.day}', style: RaptorText.subheadlineMedium.copyWith(color: day)),
              ]),
      ),
    );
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
