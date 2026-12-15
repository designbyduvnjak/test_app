import 'package:flutter/widgets.dart';

import '../icons/raptor_icons.dart';
import '../tokens/colors.dart';
import '../tokens/layout.dart';
import '../tokens/typography.dart';
import 'icon_button.dart';

/// Figma: Top bar (tab screens). Profile initial left, notifications right,
/// then a small context line and a Large Title.
class RaptorTopBar extends StatelessWidget {
  const RaptorTopBar({
    super.key,
    required this.subtitle,
    required this.title,
    required this.profileInitial,
    this.onProfile,
    this.onNotifications,
    this.hasNotifications = false,
  });

  /// Small line above the title: "Your household", "November 2026".
  final String subtitle;
  final String title;
  final String profileInitial;
  final VoidCallback? onProfile;
  final VoidCallback? onNotifications;
  final bool hasNotifications;

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
      Padding(
        padding: const EdgeInsets.only(top: RaptorSpace.s8, bottom: RaptorSpace.s20),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          RaptorIconButton(semanticLabel: 'Profile', initial: profileInitial, onPressed: onProfile),
          RaptorIconButton(
            semanticLabel: hasNotifications ? 'Notifications, new' : 'Notifications',
            icon: RaptorIcons.bell,
            badge: hasNotifications,
            onPressed: onNotifications,
          ),
        ]),
      ),
      Text(subtitle, style: RaptorText.footnote.copyWith(color: RaptorColors.textSecondary)),
      Semantics(
        header: true,
        child: Text(title, style: RaptorText.displayLargeTitle.copyWith(color: RaptorColors.textPrimary)),
      ),
    ]);
  }
}

/// Figma: Flow bar. Grey Back, Headline title and an optional small action.
class RaptorFlowBar extends StatelessWidget {
  const RaptorFlowBar({super.key, required this.title, this.onBack, this.action});

  final String title;

  /// Null hides Back.
  final VoidCallback? onBack;

  /// e.g. a small secondary "Today" button.
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      margin: const EdgeInsets.symmetric(vertical: RaptorSpace.s8),
      child: Row(children: [
        if (onBack != null) ...[
          RaptorIconButton(
            semanticLabel: 'Back',
            icon: RaptorIcons.chevronLeft,
            variant: RaptorIconButtonVariant.soft,
            onPressed: onBack,
          ),
          const SizedBox(width: RaptorSpace.s12),
        ],
        Expanded(
          child: Semantics(
            header: true,
            child: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: RaptorText.headline.copyWith(color: RaptorColors.textPrimary)),
          ),
        ),
        if (action != null) ...[const SizedBox(width: RaptorSpace.s12), action!],
      ]),
    );
  }
}
