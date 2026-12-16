import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../foundation/foundation.dart';
import '../tokens/colors.dart';
import '../tokens/layout.dart';
import '../tokens/typography.dart';
import 'money.dart';

/// Figma: Home / Spending card. Black card with a gauge and two tiles:
/// Left to spend (white) and Daily (sky). Leads with what is left.
class RaptorSpendingCard extends StatelessWidget {
  const RaptorSpendingCard({
    super.key,
    required this.month,
    required this.spent,
    required this.plan,
    required this.daysLeft,
    this.hidden = false,
  });

  /// "November".
  final String month;
  final double spent;
  final double plan;
  final int daysLeft;

  /// Privacy mode: amounts show as •••.
  final bool hidden;

  @override
  Widget build(BuildContext context) {
    final left = math.max<double>(plan - spent, 0);
    final daily = left > 0 && daysLeft > 0 ? left / daysLeft : 0.0;
    final over = spent > plan;
    String h(double v) => hidden ? '•••' : RaptorFormat.km(v);
    const grey = TextStyle(color: RaptorColors.textTertiary);
    return Container(
      constraints: const BoxConstraints(maxWidth: 358),
      padding: const EdgeInsets.fromLTRB(8, 20, 8, 8),
      decoration: BoxDecoration(color: RaptorColors.bgInverse, borderRadius: BorderRadius.circular(RaptorRadius.sheet)),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        SizedBox(
          height: 236,
          child: Stack(children: [
            Positioned(
              left: 10,
              right: 10,
              top: 0,
              child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text('Month', style: RaptorText.footnote.merge(grey)),
                Text(month, style: RaptorText.subheadlineMedium.copyWith(color: RaptorColors.textInverse)),
              ]),
            ),
            Positioned(
              top: 47,
              left: 0,
              right: 0,
              child: Center(
                child: Semantics(
                  label: over ? 'Over plan' : '${plan <= 0 ? 0 : (spent / plan * 100).round()} percent of plan spent',
                  child: CustomPaint(size: const Size(250, 140), painter: RaptorGaugePainter(plan <= 0 ? 0 : spent / plan)),
                ),
              ),
            ),
            Positioned(
              top: 100,
              left: 0,
              right: 0,
              child: Column(children: [
                Text('Spent so far', style: RaptorText.footnote.merge(grey)),
                RaptorMoney(spent, color: RaptorColors.textInverse, hidden: hidden, currencySize: 18),
              ]),
            ),
            Positioned(left: 26, top: 186, child: _lp('Left', h(left), CrossAxisAlignment.start)),
            Positioned(right: 22, top: 186, child: _lp('Plan', h(plan), CrossAxisAlignment.end)),
          ]),
        ),
        const SizedBox(height: RaptorSpace.s12),
        Row(children: [
          Expanded(child: _tile('Left to spend', left, daysLeft == 1 ? '1 day to go' : '$daysLeft days to go', RaptorColors.bgSurface)),
          const SizedBox(width: RaptorSpace.s8),
          Expanded(child: _tile('Daily', daily, 'to stay on plan', RaptorColors.bgAccentSoft)),
        ]),
      ]),
    );
  }

  Widget _lp(String label, String value, CrossAxisAlignment align) => Column(crossAxisAlignment: align, children: [
        Text(label, style: RaptorText.footnote.copyWith(color: RaptorColors.textTertiary)),
        const SizedBox(height: 2),
        Text(value, style: RaptorText.subheadlineMedium.copyWith(color: RaptorColors.textInverse)),
      ]);

  Widget _tile(String label, double v, String caption, Color bg) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(RaptorRadius.xxl)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: RaptorText.footnote.copyWith(color: RaptorColors.textBody)),
          const SizedBox(height: 14),
          RaptorMoney(v, size: RaptorMoneySize.medium, hidden: hidden, currencySize: 12),
          const SizedBox(height: 2),
          Text(caption, style: RaptorText.caption1.copyWith(color: RaptorColors.textBody)),
        ]),
      );
}

/// The Spending card gauge: an arc from about 8 o'clock to 4 o'clock.
/// Spent in sky/400, the rest white, red when over plan. 16 stroke, r 108.
class RaptorGaugePainter extends CustomPainter {
  RaptorGaugePainter(this.progress);

  /// spent / plan. Above 1 turns red.
  final double progress;

  static const double _start = math.pi * 1.06; // maths angle, counter-clockwise from 3 o'clock
  static const double _end = -math.pi * .06;

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 250;
    canvas.scale(sx);
    final rect = Rect.fromCircle(center: const Offset(125, 116), radius: 108);
    Paint p(Color c) => Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = 16
      ..strokeCap = StrokeCap.round;
    // Canvas angles run clockwise, so negate the maths angles.
    const total = _start - _end;
    canvas.drawArc(rect, -_start, total, false, p(RaptorColors.textInverse));
    final f = progress.clamp(.001, 1.0);
    canvas.drawArc(rect, -_start, total * f, false, p(progress > 1 ? RaptorColors.destructive : RaptorColors.sky400));
  }

  @override
  bool shouldRepaint(RaptorGaugePainter old) => old.progress != progress;
}

/// Grey summary card at the top of Bills: Left to pay, paid count, progress.
class RaptorBillsSummary extends StatelessWidget {
  const RaptorBillsSummary({
    super.key,
    required this.month,
    required this.paid,
    required this.total,
    required this.paidCount,
    required this.billCount,
  });

  final String month;
  final double paid, total;
  final int paidCount, billCount;

  @override
  Widget build(BuildContext context) {
    final left = math.max<double>(total - paid, 0);
    final lab = RaptorText.footnote.copyWith(color: RaptorColors.textBody);
    return _SummaryShell(children: [
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Flexible(child: Text('Left to pay in $month', style: lab)),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(color: RaptorColors.bgSurface, borderRadius: BorderRadius.circular(RaptorRadius.full)),
          child: Text('$paidCount of $billCount paid', style: RaptorText.labelChip.copyWith(color: RaptorColors.textPrimary)),
        ),
      ]),
      RaptorMoney(left, decimalsColor: RaptorColors.textBody),
      Text('${paid.toStringAsFixed(2)} KM paid of ${total.toStringAsFixed(2)} KM', style: lab),
      RaptorProgressBar(value: total == 0 ? 0 : paid / total),
    ]);
  }
}

/// Grey summary card at the top of Insights: everyday spending and change.
class RaptorInsightsSummary extends StatelessWidget {
  const RaptorInsightsSummary({
    super.key,
    required this.month,
    required this.previousMonth,
    required this.amount,
    required this.changePercent,
  });

  final String month, previousMonth;
  final double amount;

  /// Negative = spent less (green, ▼).
  final int changePercent;

  @override
  Widget build(BuildContext context) {
    final down = changePercent <= 0;
    final lab = RaptorText.footnote.copyWith(color: RaptorColors.textBody);
    return _SummaryShell(children: [
      Text('Everyday spending · $month', style: lab),
      RaptorMoney(amount, decimalsColor: RaptorColors.textBody),
      Text.rich(TextSpan(style: lab, children: [
        TextSpan(
          text: '${down ? '▼' : '▲'} ${changePercent.abs()}%',
          semanticsLabel: '${down ? 'down' : 'up'} ${changePercent.abs()} percent',
          style: TextStyle(color: down ? RaptorColors.textSuccess : RaptorColors.textDanger, fontWeight: FontWeight.w600),
        ),
        TextSpan(text: ' vs the same point in $previousMonth. Bills excluded.'),
      ])),
    ]);
  }
}

class _SummaryShell extends StatelessWidget {
  const _SummaryShell({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 358),
      padding: const EdgeInsets.all(RaptorSpace.s16),
      decoration: BoxDecoration(color: RaptorColors.bgSubtle, borderRadius: BorderRadius.circular(RaptorRadius.xxl)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < children.length; i++) ...[if (i > 0) const SizedBox(height: 10), children[i]],
        ],
      ),
    );
  }
}

/// 6 px progress bar. Black fill, or blue with [accent].
class RaptorProgressBar extends StatelessWidget {
  const RaptorProgressBar({super.key, required this.value, this.accent = false});

  final double value;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      value: '${(value * 100).round()}%',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(RaptorRadius.full),
        child: SizedBox(
          height: 6,
          child: Stack(children: [
            const Positioned.fill(child: ColoredBox(color: RaptorColors.borderDefault)),
            FractionallySizedBox(
              widthFactor: value.clamp(0.0, 1.0),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: accent ? RaptorColors.borderFocus : RaptorColors.bgInverse,
                  borderRadius: BorderRadius.circular(RaptorRadius.full),
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}
