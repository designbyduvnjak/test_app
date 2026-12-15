import 'package:material_ui/material_ui.dart';

import '../foundation/foundation.dart';
import '../icons/raptor_icons.dart';
import '../tokens/colors.dart';
import '../tokens/layout.dart';
import '../tokens/typography.dart';

/// Figma: Input. Label above in Footnote grey, 44 px white field, 1 px border,
/// radius 10. Focus is a blue border with a soft ring.
class RaptorInput extends StatefulWidget {
  const RaptorInput({
    super.key,
    required this.label,
    this.controller,
    this.initialValue,
    this.placeholder,
    this.optional = false,
    this.suffix,
    this.leadingIcon,
    this.helper,
    this.helperActionLabel,
    this.onHelperAction,
    this.error,
    this.enabled = true,
    this.readOnly = false,
    this.keyboardType,
    this.onChanged,
    this.focusNode,
  });

  final String label;
  final TextEditingController? controller;
  final String? initialValue;

  /// An example, never the label.
  final String? placeholder;

  /// Adds "(Optional)" to the label.
  final bool optional;

  /// e.g. "KM".
  final String? suffix;
  final RaptorIconData? leadingIcon;
  final String? helper;

  /// SemiBold blue action after the helper, e.g. "Use items total".
  final String? helperActionLabel;
  final VoidCallback? onHelperAction;

  /// Says what to do: "Enter where you paid."
  final String? error;
  final bool enabled;
  final bool readOnly;
  final TextInputType? keyboardType;
  final ValueChanged<String>? onChanged;
  final FocusNode? focusNode;

  @override
  State<RaptorInput> createState() => _RaptorInputState();
}

class _RaptorInputState extends State<RaptorInput> {
  late final TextEditingController _controller = widget.controller ?? TextEditingController(text: widget.initialValue);
  late final FocusNode _focus = widget.focusNode ?? FocusNode();
  bool _hover = false;

  @override
  void initState() {
    super.initState();
    _focus.addListener(_onFocus);
  }

  void _onFocus() => setState(() {});

  @override
  void dispose() {
    _focus.removeListener(_onFocus);
    if (widget.controller == null) _controller.dispose();
    if (widget.focusNode == null) _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final focused = _focus.hasFocus;
    final error = widget.error != null;
    final (Color bg, Color border, List<BoxShadow>? ring) = switch (null) {
      _ when !widget.enabled => (RaptorColors.bgApp, RaptorColors.borderSubtle, null),
      _ when widget.readOnly => (RaptorColors.bgSubtle, RaptorColors.bgSubtle, null),
      _ when error => (RaptorColors.bgSurface, RaptorColors.destructive, const [BoxShadow(color: Color(0x1FD6403A), spreadRadius: 3)]),
      _ when focused => (RaptorColors.bgSurface, RaptorColors.borderFocus, const [BoxShadow(color: Color(0x244A78C9), spreadRadius: 3)]),
      _ when _hover => (RaptorColors.bgSurface, RaptorColors.borderDashed, null),
      _ => (RaptorColors.bgSurface, RaptorColors.borderDefault, null),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          widget.optional ? '${widget.label} (Optional)' : widget.label,
          style: RaptorText.footnote.copyWith(color: RaptorColors.textSecondary),
        ),
        const SizedBox(height: RaptorSpace.s4),
        MouseRegion(
          onEnter: (_) => setState(() => _hover = true),
          onExit: (_) => setState(() => _hover = false),
          cursor: widget.enabled ? SystemMouseCursors.text : SystemMouseCursors.basic,
          child: GestureDetector(
            onTap: () => _focus.requestFocus(),
            child: AnimatedContainer(
              duration: RaptorMotion.fast,
              constraints: const BoxConstraints(minHeight: RaptorSize.controlMd),
              padding: const EdgeInsets.symmetric(horizontal: RaptorSpace.s12),
              decoration: BoxDecoration(
                color: bg,
                border: Border.all(color: border),
                borderRadius: BorderRadius.circular(RaptorRadius.md),
                boxShadow: ring,
              ),
              child: Row(children: [
                if (widget.leadingIcon != null) ...[
                  RaptorIcon(widget.leadingIcon!, size: 18, color: RaptorColors.iconSecondary),
                  const SizedBox(width: RaptorSpace.s8),
                ],
                Expanded(
                  child: Material(
                    type: MaterialType.transparency,
                    child: TextField(
                      controller: _controller,
                      focusNode: _focus,
                      enabled: widget.enabled,
                      readOnly: widget.readOnly,
                      keyboardType: widget.keyboardType,
                      onChanged: widget.onChanged,
                      cursorColor: RaptorColors.borderFocus,
                      style: RaptorText.subheadline.copyWith(
                        color: widget.enabled ? RaptorColors.textPrimary : RaptorColors.textTertiary,
                      ),
                      decoration: InputDecoration.collapsed(
                        hintText: widget.placeholder,
                        hintStyle: RaptorText.subheadline.copyWith(color: RaptorColors.textTertiary),
                      ).copyWith(semanticCounterText: widget.error ?? widget.helper),
                    ),
                  ),
                ),
                if (widget.suffix != null) ...[
                  const SizedBox(width: RaptorSpace.s8),
                  Text(widget.suffix!, style: RaptorText.subheadline.copyWith(color: RaptorColors.textSecondary)),
                ],
                if (!widget.enabled) ...[
                  const SizedBox(width: RaptorSpace.s8),
                  const RaptorIcon(RaptorIcons.lock, size: 16, color: RaptorColors.iconSecondary),
                ],
              ]),
            ),
          ),
        ),
        if (error) ...[
          const SizedBox(height: RaptorSpace.s4),
          Semantics(
            liveRegion: true,
            child: Text(widget.error!, style: RaptorText.footnote.copyWith(color: RaptorColors.destructive)),
          ),
        ] else if (widget.helper != null || widget.helperActionLabel != null) ...[
          const SizedBox(height: RaptorSpace.s4),
          Wrap(crossAxisAlignment: WrapCrossAlignment.center, children: [
            if (widget.helper != null)
              Text('${widget.helper!} ', style: RaptorText.caption2.copyWith(color: RaptorColors.textSecondary)),
            if (widget.helperActionLabel != null)
              RaptorPressable(
                onTap: widget.onHelperAction,
                semanticLabel: widget.helperActionLabel,
                builder: (context, states) => Text(
                  widget.helperActionLabel!,
                  style: RaptorText.caption2Bold.copyWith(
                    color: RaptorColors.borderFocus,
                    decoration: states.contains(WidgetState.hovered) ? TextDecoration.underline : null,
                    decorationColor: RaptorColors.borderFocus,
                  ),
                ),
              ),
          ]),
        ],
      ],
    );
  }
}
