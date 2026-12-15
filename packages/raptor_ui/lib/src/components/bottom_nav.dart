import 'package:flutter/widgets.dart';

import '../foundation/foundation.dart';
import '../icons/raptor_icons.dart';
import '../tokens/colors.dart';
import '../tokens/layout.dart';
import '../tokens/typography.dart';
import 'add_button.dart';

/// The four tabs of the app, in order.
enum RaptorTab {
  home('Home', RaptorIcons.home),
  expenses('Expenses', RaptorIcons.list),
  bills('Bills', RaptorIcons.calendar),
  insights('Insights', RaptorIcons.chart);

  const RaptorTab(this.label, this.icon);
  final String label;
  final RaptorIconData icon;
}

/// Figma: Bottom Nav. Floating bar, four tabs and the black Add button in the
/// middle. Active tab: black icon and bold label, no background.
class RaptorBottomNav extends StatelessWidget {
  const RaptorBottomNav({
    super.key,
    required this.current,
    required this.onTab,
    required this.onAdd,
    this.addOpen = false,
  });

  final RaptorTab current;
  final ValueChanged<RaptorTab> onTab;
  final VoidCallback onAdd;

  /// The add menu is open: + turns into ×.
  final bool addOpen;

  /// Height of the bar, without its margin.
  static const double height = 68;

  /// Space between the bar and the bottom of its slot.
  static const double bottomMargin = 16;

  @override
  Widget build(BuildContext context) {
    Widget tab(RaptorTab t) => SizedBox(
          width: 60,
          child: RaptorPressable(
            onTap: () => onTab(t),
            selected: t == current,
            semanticLabel: t.label,
            builder: (context, states) {
              final on = t == current;
              final color = on || states.contains(WidgetState.hovered) ? RaptorColors.textPrimary : RaptorColors.textSecondary;
              return Container(
                height: 56,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(RaptorRadius.lg),
                  boxShadow: states.contains(WidgetState.focused) ? RaptorElevation.focusRing : null,
                ),
                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  RaptorIcon(t.icon, size: 22, color: color),
                  const SizedBox(height: 3),
                  Text(t.label, style: (on ? RaptorText.caption2Bold : RaptorText.caption2).copyWith(color: color)),
                ]),
              );
            },
          ),
        );
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: Container(
        height: height,
        margin: const EdgeInsets.fromLTRB(12, 0, 12, bottomMargin),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: RaptorColors.bgSurface,
          borderRadius: BorderRadius.circular(RaptorRadius.sheet),
          boxShadow: RaptorElevation.nav,
        ),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          tab(RaptorTab.home),
          tab(RaptorTab.expenses),
          RaptorAddButton(onPressed: onAdd, open: addOpen),
          tab(RaptorTab.bills),
          tab(RaptorTab.insights),
        ]),
      ),
    );
  }
}

/// Figma: Bottom fade. White gradient behind the floating bottom nav, so
/// content scrolling under it fades out instead of colliding with it.
class RaptorBottomFade extends StatelessWidget {
  const RaptorBottomFade({super.key, this.height = 150});

  final double height;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        height: height,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: const [0, .45, 1],
            colors: [
              RaptorColors.bgSurface.withValues(alpha: 0),
              RaptorColors.bgSurface.withValues(alpha: .92),
              RaptorColors.bgSurface,
            ],
          ),
        ),
      ),
    );
  }
}
