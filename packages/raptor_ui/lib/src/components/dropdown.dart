import 'package:flutter/widgets.dart';

import '../foundation/foundation.dart';
import '../icons/raptor_icons.dart';
import '../tokens/colors.dart';
import '../tokens/layout.dart';
import '../tokens/typography.dart';

@immutable
class RaptorDropdownOption<T> {
  const RaptorDropdownOption({required this.value, required this.label, this.leading});
  final T value;
  final String label;

  /// 24 px: category tile, cash/card icon or avatar.
  final Widget? leading;
}

/// Figma: Dropdown + Dropdown List. Custom select for Category, Paid with and
/// Paid by. Opens a list 6 px below the field, same width, max 6 rows.
class RaptorDropdown<T> extends StatefulWidget {
  const RaptorDropdown({
    super.key,
    required this.label,
    required this.options,
    required this.value,
    required this.onChanged,
    this.placeholder = 'Choose',
    this.error,
  });

  final String label;
  final List<RaptorDropdownOption<T>> options;
  final T? value;

  /// Null disables the field (shows a lock).
  final ValueChanged<T>? onChanged;
  final String placeholder;
  final String? error;

  @override
  State<RaptorDropdown<T>> createState() => _RaptorDropdownState<T>();
}

class _RaptorDropdownState<T> extends State<RaptorDropdown<T>> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onChanged != null;
    final selected = widget.options.where((o) => o.value == widget.value).firstOrNull;
    final error = widget.error != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(widget.label, style: RaptorText.footnote.copyWith(color: RaptorColors.textSecondary)),
        const SizedBox(height: RaptorSpace.s4),
        RaptorPopover(
          open: _open,
          matchWidth: true,
          onDismiss: () => setState(() => _open = false),
          popover: _list(),
          child: RaptorPressable(
            onTap: enabled ? () => setState(() => _open = !_open) : null,
            semanticLabel: '${widget.label}, ${selected?.label ?? widget.placeholder}',
            selected: _open,
            builder: (context, states) {
              final border = switch (null) {
                _ when !enabled => RaptorColors.borderSubtle,
                _ when _open || states.contains(WidgetState.focused) => RaptorColors.borderFocus,
                _ when error => RaptorColors.destructive,
                _ when states.contains(WidgetState.hovered) => RaptorColors.borderDashed,
                _ => RaptorColors.borderDefault,
              };
              return AnimatedContainer(
                duration: RaptorMotion.fast,
                height: RaptorSize.controlMd,
                padding: const EdgeInsets.symmetric(horizontal: RaptorSpace.s12),
                decoration: BoxDecoration(
                  color: enabled ? RaptorColors.bgSurface : RaptorColors.bgApp,
                  border: Border.all(color: border),
                  borderRadius: BorderRadius.circular(RaptorRadius.md),
                ),
                child: Row(children: [
                  if (selected?.leading != null) ...[
                    SizedBox(width: 24, height: 24, child: Center(child: selected!.leading)),
                    const SizedBox(width: 10),
                  ],
                  Expanded(
                    child: Text(
                      selected?.label ?? widget.placeholder,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: RaptorText.subheadline.copyWith(
                        color: selected == null || !enabled ? RaptorColors.textTertiary : RaptorColors.textPrimary,
                      ),
                    ),
                  ),
                  RaptorIcon(
                    !enabled ? RaptorIcons.lock : (_open ? RaptorIcons.chevronUp : RaptorIcons.chevronDown),
                    size: 16,
                    color: RaptorColors.iconSecondary,
                  ),
                ]),
              );
            },
          ),
        ),
        if (error) ...[
          const SizedBox(height: RaptorSpace.s4),
          Text(widget.error!, style: RaptorText.footnote.copyWith(color: RaptorColors.destructive)),
        ],
      ],
    );
  }

  Widget _list() {
    return Container(
      constraints: const BoxConstraints(maxHeight: 46 * 6 + 12),
      padding: const EdgeInsets.all(RaptorSpace.s6),
      decoration: BoxDecoration(
        color: RaptorColors.bgSurface,
        border: Border.all(color: RaptorColors.borderDefault),
        borderRadius: BorderRadius.circular(RaptorRadius.lg),
        boxShadow: RaptorElevation.menu,
      ),
      child: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          for (final o in widget.options)
            RaptorPressable(
              selected: o.value == widget.value,
              semanticLabel: o.label,
              onTap: () {
                setState(() => _open = false);
                widget.onChanged?.call(o.value);
              },
              builder: (context, states) {
                final on = o.value == widget.value;
                final hot = states.contains(WidgetState.hovered) || states.contains(WidgetState.focused);
                return Container(
                  height: 46,
                  padding: const EdgeInsets.only(left: 10, right: RaptorSpace.s12),
                  decoration: BoxDecoration(
                    color: on ? RaptorColors.bgSelected : (hot ? RaptorColors.bgApp : null),
                    borderRadius: BorderRadius.circular(RaptorRadius.sm),
                  ),
                  child: Row(children: [
                    if (o.leading != null) ...[
                      SizedBox(width: 24, height: 24, child: Center(child: o.leading)),
                      const SizedBox(width: 10),
                    ],
                    Expanded(child: Text(o.label, style: RaptorText.subheadline.copyWith(color: RaptorColors.textPrimary))),
                    if (on) const RaptorIcon(RaptorIcons.check, size: 16, color: RaptorColors.borderFocus),
                  ]),
                );
              },
            ),
        ]),
      ),
    );
  }
}
