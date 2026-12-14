import 'dart:async';

import 'package:flutter/widgets.dart';

import '../foundation/foundation.dart';
import '../icons/raptor_icons.dart';
import '../tokens/colors.dart';
import '../tokens/layout.dart';
import '../tokens/typography.dart';

/// Figma: Toast. Short confirmation at the bottom of the screen, e.g.
/// "Item removed · Undo".
class RaptorToast extends StatelessWidget {
  const RaptorToast({
    super.key,
    required this.message,
    this.actionLabel,
    this.onAction,
    this.icon,
    this.light = false,
  });

  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final RaptorIconData? icon;

  /// Extended: white toast for dark screens.
  final bool light;

  @override
  Widget build(BuildContext context) {
    final fg = light ? RaptorColors.textPrimary : RaptorColors.textInverse;
    return Semantics(
      liveRegion: true,
      container: true,
      child: Container(
        constraints: const BoxConstraints(minHeight: 50),
        padding: EdgeInsets.fromLTRB(16, 6, actionLabel == null ? 16 : 6, 6),
        decoration: BoxDecoration(
          color: light ? RaptorColors.bgSurface : RaptorColors.bgInverse,
          borderRadius: BorderRadius.circular(14),
          boxShadow: light ? RaptorElevation.menu : RaptorElevation.toast,
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (icon != null) ...[
            RaptorIcon(icon!, size: 20, color: light ? RaptorColors.borderFocus : RaptorColors.sky400),
            const SizedBox(width: 10),
          ],
          Flexible(child: Text(message, style: RaptorText.subheadline.copyWith(color: fg))),
          if (actionLabel != null) ...[
            const SizedBox(width: 10),
            RaptorPressable(
              onTap: onAction,
              semanticLabel: actionLabel,
              builder: (context, states) => Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                decoration: BoxDecoration(
                  color: states.contains(WidgetState.hovered) || states.contains(WidgetState.pressed)
                      ? fg.withValues(alpha: .08)
                      : null,
                  borderRadius: BorderRadius.circular(RaptorRadius.md),
                ),
                child: Text(
                  actionLabel!,
                  style: RaptorText.subheadlineSemiBold.copyWith(color: light ? RaptorColors.borderFocus : RaptorColors.toastAction),
                ),
              ),
            ),
          ],
        ]),
      ),
    );
  }
}

/// Shows a toast above the bottom nav for [duration] (4 s with an action,
/// so there is time to Undo).
void showRaptorToast(
  BuildContext context, {
  required String message,
  String? actionLabel,
  VoidCallback? onAction,
  RaptorIconData? icon,
  Duration? duration,
  double bottom = 100,
}) {
  final overlay = Overlay.of(context);
  late final OverlayEntry entry;
  var removed = false;
  void remove() {
    if (removed) return;
    removed = true;
    entry.remove();
  }

  entry = OverlayEntry(
    builder: (context) => Positioned(
      left: 16,
      right: 16,
      bottom: bottom,
      child: Center(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: RaptorMotion.medium,
          builder: (context, t, child) => Opacity(
            opacity: t,
            child: Transform.translate(offset: Offset(0, 12 * (1 - t)), child: child),
          ),
          child: RaptorToast(
            message: message,
            icon: icon,
            actionLabel: actionLabel,
            onAction: onAction == null
                ? null
                : () {
                    onAction();
                    remove();
                  },
          ),
        ),
      ),
    ),
  );
  overlay.insert(entry);
  Timer(duration ?? Duration(seconds: actionLabel == null ? 3 : 4), remove);
}
