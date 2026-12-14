import 'package:material_ui/material_ui.dart';

import '../tokens/colors.dart';
import '../tokens/layout.dart';
import '../tokens/typography.dart';
import 'button.dart';

/// Figma: Discard dialog. Confirmation as a bottom sheet: a question, one
/// sentence about the consequence, Primary on top and Secondary under it.
///
/// The title is the question, the body is the consequence, the button
/// repeats the verb. Use [destructive] only for deleting an expense.
class RaptorConfirmSheet extends StatelessWidget {
  const RaptorConfirmSheet({
    super.key,
    required this.title,
    required this.message,
    required this.confirmLabel,
    required this.cancelLabel,
    required this.onConfirm,
    required this.onCancel,
    this.destructive = false,
  });

  final String title, message, confirmLabel, cancelLabel;
  final VoidCallback onConfirm, onCancel;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
      decoration: BoxDecoration(
        color: RaptorColors.bgSurface,
        borderRadius: BorderRadius.circular(RaptorRadius.sheet),
        boxShadow: RaptorElevation.sheet,
      ),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Semantics(header: true, child: Text(title, style: RaptorText.headline.copyWith(color: RaptorColors.textPrimary))),
        const SizedBox(height: 6),
        Text(message, style: RaptorText.subheadline.copyWith(color: RaptorColors.textSecondary)),
        const SizedBox(height: RaptorSpace.s24),
        RaptorButton(
          label: confirmLabel,
          fullWidth: true,
          variant: destructive ? RaptorButtonVariant.destructive : RaptorButtonVariant.primary,
          onPressed: onConfirm,
        ),
        const SizedBox(height: RaptorSpace.s8),
        RaptorButton(label: cancelLabel, fullWidth: true, variant: RaptorButtonVariant.secondary, onPressed: onCancel),
      ]),
    );
  }
}

/// Shows [RaptorConfirmSheet] and returns true when confirmed.
Future<bool> showRaptorConfirm(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  String cancelLabel = 'Cancel',
  bool destructive = false,
}) async {
  final result = await showModalBottomSheet<bool>(
    context: context,
    backgroundColor: const Color(0x00000000),
    barrierColor: RaptorColors.scrim,
    elevation: 0,
    builder: (context) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: RaptorConfirmSheet(
          title: title,
          message: message,
          confirmLabel: confirmLabel,
          cancelLabel: cancelLabel,
          destructive: destructive,
          onConfirm: () => Navigator.of(context).pop(true),
          onCancel: () => Navigator.of(context).pop(false),
        ),
      ),
    ),
  );
  return result ?? false;
}
