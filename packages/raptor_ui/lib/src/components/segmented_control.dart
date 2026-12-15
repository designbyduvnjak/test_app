import 'package:flutter/widgets.dart';

import '../foundation/foundation.dart';
import '../tokens/colors.dart';
import '../tokens/layout.dart';
import '../tokens/typography.dart';

/// Figma: Segmented Control. Switch between 2–3 views of the same data.
/// [pill] is the rounded version on Add new expense (Cash · Card).
class RaptorSegmentedControl<T> extends StatelessWidget {
  const RaptorSegmentedControl({
    super.key,
    required this.segments,
    required this.value,
    required this.onChanged,
    this.pill = false,
    this.fullWidth = false,
    this.disabled = const {},
    this.semanticLabel,
  });

  /// value → label, in display order.
  final Map<T, String> segments;
  final T value;
  final ValueChanged<T> onChanged;
  final bool pill;
  final bool fullWidth;

  /// Extended: segments that can't be chosen right now.
  final Set<T> disabled;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final r = pill ? RaptorRadius.full : RaptorRadius.lg;
    final children = [
      for (final e in segments.entries)
        _wrap(
          RaptorPressable(
            onTap: disabled.contains(e.key) ? null : () => onChanged(e.key),
            selected: e.key == value,
            semanticLabel: e.value,
            builder: (context, states) {
              final on = e.key == value;
              final off = states.contains(WidgetState.disabled);
              return AnimatedContainer(
                duration: RaptorMotion.medium,
                height: 34,
                padding: EdgeInsets.symmetric(horizontal: pill ? 14 : RaptorSpace.s16),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: on ? RaptorColors.bgSurface : const Color(0x00FFFFFF),
                  borderRadius: BorderRadius.circular(pill ? RaptorRadius.full : 9),
                  boxShadow: states.contains(WidgetState.focused) ? RaptorElevation.focusRing : null,
                ),
                child: Text(
                  e.value,
                  maxLines: 1,
                  style: RaptorText.labelChip.copyWith(
                    color: off
                        ? RaptorColors.textTertiary
                        : (on || states.contains(WidgetState.hovered) ? RaptorColors.textPrimary : RaptorColors.textSecondary),
                  ),
                ),
              );
            },
          ),
        ),
    ];
    return Semantics(
      label: semanticLabel,
      container: true,
      child: Container(
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(color: RaptorColors.bgSubtle, borderRadius: BorderRadius.circular(r)),
        child: Row(mainAxisSize: fullWidth ? MainAxisSize.max : MainAxisSize.min, children: children),
      ),
    );
  }

  Widget _wrap(Widget w) => fullWidth ? Expanded(child: w) : w;
}
