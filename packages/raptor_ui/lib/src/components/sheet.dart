import 'package:material_ui/material_ui.dart';

import '../icons/raptor_icons.dart';
import '../tokens/colors.dart';
import '../tokens/layout.dart';
import '../tokens/typography.dart';
import 'icon_button.dart';

/// Figma: Sheet Header. Grabber, title left (Headline 17), plain X right.
class RaptorSheetHeader extends StatelessWidget {
  const RaptorSheetHeader({super.key, required this.title, this.onClose});

  final String title;

  /// Defaults to closing the route.
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    return Column(mainAxisSize: MainAxisSize.min, children: [
      Container(
        width: 36,
        height: 4,
        margin: const EdgeInsets.only(bottom: 6),
        decoration: BoxDecoration(color: RaptorColors.borderDefault, borderRadius: BorderRadius.circular(2)),
      ),
      SizedBox(
        height: 44,
        child: Row(children: [
          const SizedBox(width: 4),
          Expanded(
            child: Semantics(header: true, child: Text(title, style: RaptorText.headline.copyWith(color: RaptorColors.textPrimary))),
          ),
          Transform.translate(
            offset: const Offset(6, 0),
            child: RaptorIconButton(
              semanticLabel: 'Close',
              icon: RaptorIcons.x,
              variant: RaptorIconButtonVariant.ghost,
              size: RaptorIconButtonSize.sheet,
              onPressed: onClose ?? () => Navigator.of(context).maybePop(),
            ),
          ),
        ]),
      ),
      const SizedBox(height: RaptorSpace.s8),
    ]);
  }
}

/// Figma: Bottom sheet. White, top radius 28, padding 8 / 16 / 24.
class RaptorSheet extends StatelessWidget {
  const RaptorSheet({super.key, required this.child, this.title, this.onClose});

  final String? title;
  final Widget child;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(16, 8, 16, 24 + MediaQuery.paddingOf(context).bottom),
      decoration: const BoxDecoration(
        color: RaptorColors.bgSurface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(RaptorRadius.sheet)),
        boxShadow: RaptorElevation.sheet,
      ),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (title != null) RaptorSheetHeader(title: title!, onClose: onClose),
        Flexible(child: child),
      ]),
    );
  }
}

/// Opens a Raptor bottom sheet over a dimmed screen.
Future<T?> showRaptorSheet<T>(BuildContext context, {required WidgetBuilder builder, String? title}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    backgroundColor: const Color(0x00000000),
    barrierColor: RaptorColors.scrim,
    elevation: 0,
    builder: (context) => RaptorSheet(title: title, child: builder(context)),
  );
}
