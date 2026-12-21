import 'dart:math' as math;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/widgets.dart';

import '../foundation/foundation.dart';
import '../tokens/colors.dart';
import '../tokens/layout.dart';
import '../tokens/typography.dart';
import 'money.dart';

@immutable
class RaptorChartBar {
  const RaptorChartBar({required this.label, required this.value, this.spokenLabel});

  /// Axis label: "M", "T", "1–7".
  final String label;
  final double value;

  /// What a screen reader says, e.g. "Monday 23 November".
  final String? spokenLabel;
}

/// Figma: Spending chart. Black bars, today/selected in blue, dashed average.
class RaptorSpendingChart extends StatelessWidget {
  const RaptorSpendingChart({
    super.key,
    required this.bars,
    this.selectedIndex,
    this.onSelect,
    this.showAverage = true,
    this.height = 144,
  });

  final List<RaptorChartBar> bars;

  /// Today, or the bar the user tapped.
  final int? selectedIndex;
  final ValueChanged<int>? onSelect;
  final bool showAverage;
  final double height;

  @override
  Widget build(BuildContext context) {
    final max = bars.fold<double>(0, (m, b) => math.max(m, b.value));
    final avg = bars.isEmpty ? 0.0 : bars.fold<double>(0, (s, b) => s + b.value) / bars.length;
    const labelH = 24.0; // 8 gap + 16 caption
    return SizedBox(
      height: height,
      child: LayoutBuilder(builder: (context, c) {
        final barArea = height - labelH;
        double h(double v) => max == 0 ? 4 : math.max(4, v / max * barArea);
        return Stack(clipBehavior: Clip.none, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            for (var i = 0; i < bars.length; i++) ...[
              if (i > 0) const SizedBox(width: 14),
              Expanded(
                child: RaptorPressable(
                  onTap: onSelect == null ? null : () => onSelect!(i),
                  selected: i == selectedIndex,
                  semanticLabel: '${bars[i].spokenLabel ?? bars[i].label}, ${RaptorFormat.km(bars[i].value)}',
                  builder: (context, states) => Column(mainAxisAlignment: MainAxisAlignment.end, children: [
                    AnimatedContainer(
                      duration: RaptorMotion.medium,
                      height: h(bars[i].value),
                      decoration: BoxDecoration(
                        color: i == selectedIndex ? RaptorColors.borderFocus : RaptorColors.bgInverse,
                        borderRadius: BorderRadius.circular(RaptorRadius.sm),
                        boxShadow: states.contains(WidgetState.focused) ? RaptorElevation.focusRing : null,
                      ),
                    ),
                    const SizedBox(height: RaptorSpace.s8),
                    Text(bars[i].label, style: RaptorText.caption1.copyWith(color: RaptorColors.textSecondary)),
                  ]),
                ),
              ),
            ],
          ]),
          if (showAverage && max > 0)
            Positioned(
              left: 0,
              right: 0,
              top: barArea - avg / max * barArea,
              child: IgnorePointer(
                child: Stack(clipBehavior: Clip.none, children: [
                  const RaptorDashedLine(color: RaptorColors.textTertiary),
                  Positioned(
                    right: 0,
                    top: -18,
                    child: Container(
                      color: RaptorColors.bgSurface,
                      padding: const EdgeInsets.only(left: 4),
                      child: Text(
                        'avg ${avg.toStringAsFixed(2)}',
                        style: RaptorText.caption1.copyWith(color: RaptorColors.textSecondary),
                      ),
                    ),
                  ),
                ]),
              ),
            ),
        ]);
      }),
    );
  }
}

@immutable
class RaptorBreakdownSlice {
  const RaptorBreakdownSlice({required this.label, required this.amount});

  /// "Groceries", or a grouped label such as "Home and Other".
  final String label;
  final double amount;
}

/// Figma: Home / Where your money went. Donut with the month's total in the
/// middle and a legend with each slice's share. Largest slice first, at most
/// five; colours follow rank ([RaptorColors.chartSeries]).
class RaptorCategoryBreakdown extends StatelessWidget {
  const RaptorCategoryBreakdown({super.key, required this.slices, this.totalLabel = 'Total'});

  final List<RaptorBreakdownSlice> slices;
  final String totalLabel;

  /// Whole percentages that add up to 100 (largest remainder), so the
  /// legend never reads 99 % or 101 %.
  static List<int> percents(List<double> values) {
    final total = values.fold<double>(0, (s, v) => s + v);
    if (total <= 0) return [for (final _ in values) 0];
    final exact = [for (final v in values) v / total * 100];
    final whole = [for (final e in exact) e.floor()];
    var missing = 100 - whole.fold<int>(0, (s, v) => s + v);
    final order = List.generate(values.length, (i) => i)..sort((a, b) => (exact[b] - whole[b]).compareTo(exact[a] - whole[a]));
    for (final i in order) {
      if (missing <= 0) break;
      whole[i]++;
      missing--;
    }
    return whole;
  }

  @override
  Widget build(BuildContext context) {
    assert(slices.length <= RaptorColors.chartSeries.length, 'At most five slices: group the rest into the last one');
    final total = slices.fold<double>(0, (s, x) => s + x.amount);
    final pct = percents([for (final s in slices) s.amount]);
    final spoken = [for (var i = 0; i < slices.length; i++) '${slices[i].label} ${pct[i]} percent'].join(', ');
    return Semantics(
      container: true,
      label: '$totalLabel ${RaptorFormat.km(total)}. $spoken',
      child: ExcludeSemantics(
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(color: RaptorColors.bgApp, borderRadius: BorderRadius.circular(RaptorRadius.xxl)),
          child: Row(children: [
            SizedBox.square(
              dimension: 140,
              child: CustomPaint(
                painter: _DonutPainter([for (final s in slices) if (total <= 0) 0 else s.amount / total]),
                child: Center(
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Text(totalLabel, style: RaptorText.footnote.copyWith(color: RaptorColors.textSecondary)),
                    RaptorMoney(total, size: RaptorMoneySize.compact, currencySize: 12),
                  ]),
                ),
              ),
            ),
            const SizedBox(width: RaptorSpace.s20),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                for (var i = 0; i < slices.length; i++) ...[
                  if (i > 0) const SizedBox(height: RaptorSpace.s12),
                  Row(children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(color: RaptorColors.chartSeries[i], shape: BoxShape.circle),
                    ),
                    const SizedBox(width: RaptorSpace.s8),
                    Expanded(
                      child: Text(
                        slices[i].label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: RaptorText.footnote.copyWith(color: RaptorColors.textSecondary),
                      ),
                    ),
                    const SizedBox(width: RaptorSpace.s8),
                    Text(
                      '${pct[i]}%',
                      style: RaptorText.caption1.copyWith(color: RaptorColors.textPrimary, fontFeatures: const [FontFeature.tabularFigures()]),
                    ),
                  ]),
                ],
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}

/// 10 px ring, slices clockwise from 12 o'clock with a 3 px gap between them.
class _DonutPainter extends CustomPainter {
  _DonutPainter(this.fractions);

  final List<double> fractions;

  static const _stroke = 10.0;
  static const _gap = 3.0;

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.shortestSide / 2 - _stroke / 2;
    final rect = Rect.fromCircle(center: size.center(Offset.zero), radius: r);
    final drawn = [for (var i = 0; i < fractions.length; i++) if (fractions[i] > 0) i];
    final gap = drawn.length > 1 ? _gap / r : 0.0;
    var start = -math.pi / 2;
    for (final i in drawn) {
      final sweep = fractions[i] * 2 * math.pi;
      if (sweep > gap) {
        canvas.drawArc(
          rect,
          start + gap / 2,
          sweep - gap,
          false,
          Paint()
            ..color = RaptorColors.chartSeries[i]
            ..style = PaintingStyle.stroke
            ..strokeWidth = _stroke,
        );
      }
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(_DonutPainter old) => !listEquals(old.fractions, fractions);
}
