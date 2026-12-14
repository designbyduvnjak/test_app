import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../foundation/foundation.dart';
import '../tokens/colors.dart';
import '../tokens/layout.dart';
import '../tokens/typography.dart';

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
