import 'package:material_ui/material_ui.dart';

import '../foundation/foundation.dart';
import '../icons/raptor_icons.dart';
import '../tokens/colors.dart';
import '../tokens/layout.dart';
import '../tokens/typography.dart';

/// Figma: Search Bar. Search field with a filter button on the Expenses tab.
///
/// Typing: focused, Cancel replaces the filter button.
/// Searched: the query stays after the keyboard closes.
/// Filters applied: the filter button turns black with a count.
class RaptorSearchBar extends StatefulWidget {
  const RaptorSearchBar({
    super.key,
    this.controller,
    this.placeholder = 'Search store, item or category',
    this.filterCount = 0,
    this.onFilterTap,
    this.onChanged,
    this.focusNode,
  });

  final TextEditingController? controller;
  final String placeholder;
  final int filterCount;

  /// Null hides the filter button (plain search).
  final VoidCallback? onFilterTap;
  final ValueChanged<String>? onChanged;
  final FocusNode? focusNode;

  @override
  State<RaptorSearchBar> createState() => _RaptorSearchBarState();
}

class _RaptorSearchBarState extends State<RaptorSearchBar> {
  late final TextEditingController _controller = widget.controller ?? TextEditingController();
  late final FocusNode _focus = widget.focusNode ?? FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(_rebuild);
    _controller.addListener(_rebuild);
  }

  void _rebuild() => setState(() {});

  @override
  void dispose() {
    _focus.removeListener(_rebuild);
    _controller.removeListener(_rebuild);
    if (widget.controller == null) _controller.dispose();
    if (widget.focusNode == null) _focus.dispose();
    super.dispose();
  }

  void _clear() {
    _controller.clear();
    widget.onChanged?.call('');
  }

  @override
  Widget build(BuildContext context) {
    final focused = _focus.hasFocus;
    final hasText = _controller.text.isNotEmpty;
    return Row(children: [
      Expanded(
        child: GestureDetector(
          onTap: _focus.requestFocus,
          child: AnimatedContainer(
            duration: RaptorMotion.fast,
            height: RaptorSize.controlMd,
            padding: const EdgeInsets.symmetric(horizontal: RaptorSpace.s12),
            decoration: BoxDecoration(
              color: focused ? RaptorColors.bgSurface : RaptorColors.bgSubtle,
              border: Border.all(color: focused ? RaptorColors.borderFocus : const Color(0x00000000), width: 1.5),
              borderRadius: BorderRadius.circular(RaptorRadius.lg),
            ),
            child: Row(children: [
              const RaptorIcon(RaptorIcons.search, size: 18, color: RaptorColors.iconSecondary),
              const SizedBox(width: RaptorSpace.s8),
              Expanded(
                child: Material(
                  type: MaterialType.transparency,
                  child: TextField(
                    controller: _controller,
                    focusNode: _focus,
                    onChanged: widget.onChanged,
                    cursorColor: RaptorColors.borderFocus,
                    textInputAction: TextInputAction.search,
                    style: RaptorText.subheadline.copyWith(color: RaptorColors.textPrimary),
                    decoration: InputDecoration.collapsed(
                      hintText: widget.placeholder,
                      hintStyle: RaptorText.subheadline.copyWith(color: RaptorColors.textTertiary),
                    ),
                  ),
                ),
              ),
              if (hasText)
                RaptorPressable(
                  onTap: _clear,
                  semanticLabel: 'Clear search',
                  builder: (context, _) => Container(
                    width: 18,
                    height: 18,
                    decoration: const BoxDecoration(color: RaptorColors.searchClear, shape: BoxShape.circle),
                    alignment: Alignment.center,
                    child: const RaptorIcon(RaptorIcons.x, size: 10, strokeWidth: 2.4, color: RaptorColors.iconInverse),
                  ),
                ),
            ]),
          ),
        ),
      ),
      if (focused || widget.onFilterTap != null) const SizedBox(width: RaptorSpace.s8),
      if (focused)
        RaptorPressable(
          onTap: () {
            _clear();
            _focus.unfocus();
          },
          semanticLabel: 'Cancel',
          builder: (context, _) => Padding(
            padding: const EdgeInsets.only(left: 4),
            child: Text('Cancel', style: RaptorText.subheadlineMedium.copyWith(color: RaptorColors.textPrimary)),
          ),
        )
      else if (widget.onFilterTap != null)
        RaptorPressable(
          onTap: widget.onFilterTap,
          semanticLabel: widget.filterCount > 0 ? 'Filters, ${widget.filterCount} applied' : 'Filters',
          builder: (context, states) {
            final on = widget.filterCount > 0;
            return SizedBox(
              width: RaptorSize.controlMd,
              height: RaptorSize.controlMd,
              child: Stack(clipBehavior: Clip.none, children: [
                AnimatedContainer(
                  duration: RaptorMotion.fast,
                  decoration: BoxDecoration(
                    color: on ? RaptorColors.bgInverse : RaptorColors.bgSubtle,
                    borderRadius: BorderRadius.circular(RaptorRadius.lg),
                    boxShadow: states.contains(WidgetState.focused) ? RaptorElevation.focusRing : null,
                  ),
                  alignment: Alignment.center,
                  child: RaptorIcon(RaptorIcons.filter, size: 18, color: on ? RaptorColors.iconInverse : RaptorColors.iconPrimary),
                ),
                if (on)
                  Positioned(
                    left: 24,
                    top: 4,
                    child: Container(
                      constraints: const BoxConstraints(minWidth: 16),
                      height: 16,
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(color: RaptorColors.borderFocus, borderRadius: BorderRadius.circular(RaptorRadius.full)),
                      alignment: Alignment.center,
                      child: Text('${widget.filterCount}', style: RaptorText.caption2Bold.copyWith(color: RaptorColors.textInverse, height: 1)),
                    ),
                  ),
              ]),
            );
          },
        ),
    ]);
  }
}
