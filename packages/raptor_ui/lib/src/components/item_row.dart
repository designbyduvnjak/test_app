import 'package:material_ui/material_ui.dart';

import '../foundation/foundation.dart';
import '../icons/raptor_icons.dart';
import '../tokens/colors.dart';
import '../tokens/layout.dart';
import '../tokens/typography.dart';

/// One receipt item while editing. Plain data, so screens can keep a list.
@immutable
class RaptorItemData {
  const RaptorItemData({this.name = '', this.quantity = 1, this.price});

  final String name;
  final double quantity;

  /// Unit price. Null = missing (shown as an error).
  final double? price;

  double get total => (price ?? 0) * quantity;

  RaptorItemData copyWith({String? name, double? quantity, double? price}) =>
      RaptorItemData(name: name ?? this.name, quantity: quantity ?? this.quantity, price: price ?? this.price);
}

enum RaptorItemRowLayout {
  /// Figma: Item Inline Row. Name on top, then quantity × price = total.
  inline,

  /// Figma: Item Edit Row. Compact grey fields in one block.
  compact,
}

/// Figma: Item Inline Row / Item Edit Row. Name, quantity, unit price and
/// item total are edited in place; every row has a remove button.
class RaptorItemRow extends StatelessWidget {
  const RaptorItemRow({
    super.key,
    required this.item,
    required this.onChanged,
    required this.onRemove,
    this.layout = RaptorItemRowLayout.inline,
    this.missingPriceMessage = 'Add a price',
  });

  final RaptorItemData item;
  final ValueChanged<RaptorItemData> onChanged;
  final VoidCallback onRemove;
  final RaptorItemRowLayout layout;
  final String missingPriceMessage;

  @override
  Widget build(BuildContext context) {
    final missing = item.price == null;
    final remove = SizedBox(
      width: 36,
      height: 36,
      child: RaptorPressable(
        onTap: onRemove,
        semanticLabel: 'Remove ${item.name.isEmpty ? 'item' : item.name}',
        builder: (context, states) => Center(
          child: RaptorIcon(
            RaptorIcons.trash,
            size: 18,
            color: states.contains(WidgetState.hovered) ? RaptorColors.textDanger : RaptorColors.iconSecondary,
          ),
        ),
      ),
    );
    final name = _Field(
      value: item.name,
      placeholder: 'Item name',
      semanticLabel: 'Item name',
      onChanged: (v) => onChanged(item.copyWith(name: v)),
      compact: layout == RaptorItemRowLayout.compact,
    );
    final qty = _Field(
      value: _num(item.quantity),
      suffix: 'pcs',
      semanticLabel: 'Quantity',
      numeric: true,
      onChanged: (v) => onChanged(item.copyWith(quantity: double.tryParse(v.replaceAll(',', '.')) ?? item.quantity)),
      compact: layout == RaptorItemRowLayout.compact,
    );
    final price = _Field(
      value: item.price == null ? '' : item.price!.toStringAsFixed(2),
      placeholder: '0.00',
      suffix: 'KM',
      semanticLabel: 'Unit price',
      numeric: true,
      error: missing,
      onChanged: (v) => onChanged(RaptorItemData(name: item.name, quantity: item.quantity, price: double.tryParse(v.replaceAll(',', '.')))),
      compact: layout == RaptorItemRowLayout.compact,
    );
    final total = Text(
      RaptorFormat.km(item.total),
      style: RaptorText.subheadlineSemiBold.copyWith(color: RaptorColors.textPrimary),
      textAlign: TextAlign.right,
    );
    final times = Text('×', style: RaptorText.subheadline.copyWith(color: RaptorColors.textTertiary));

    return switch (layout) {
      RaptorItemRowLayout.inline => Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
            Row(children: [Expanded(child: name), const SizedBox(width: 4), remove]),
            const SizedBox(height: RaptorSpace.s8),
            Row(children: [
              SizedBox(width: 68, child: qty),
              const SizedBox(width: 6),
              SizedBox(width: 8, child: Center(child: times)),
              const SizedBox(width: 6),
              SizedBox(width: 90, child: price),
              const Spacer(),
              total,
            ]),
            if (missing) ...[
              const SizedBox(height: RaptorSpace.s8),
              Text(missingPriceMessage, style: RaptorText.footnote.copyWith(color: RaptorColors.destructive)),
            ],
          ]),
        ),
      RaptorItemRowLayout.compact => Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Row(children: [Expanded(child: name), const SizedBox(width: 4), remove]),
            const SizedBox(height: RaptorSpace.s8),
            Row(children: [
              SizedBox(width: 80, child: qty),
              const SizedBox(width: RaptorSpace.s8),
              times,
              const SizedBox(width: RaptorSpace.s8),
              SizedBox(width: 100, child: price),
              const SizedBox(width: RaptorSpace.s8),
              Expanded(child: total),
            ]),
          ]),
        ),
    };
  }

  static String _num(double v) => v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toString();
}

class _Field extends StatefulWidget {
  const _Field({
    required this.value,
    required this.onChanged,
    required this.semanticLabel,
    required this.compact,
    this.placeholder,
    this.suffix,
    this.numeric = false,
    this.error = false,
  });

  final String value;
  final ValueChanged<String> onChanged;
  final String semanticLabel;
  final bool compact;
  final String? placeholder;
  final String? suffix;
  final bool numeric;
  final bool error;

  @override
  State<_Field> createState() => _FieldState();
}

class _FieldState extends State<_Field> {
  late final _c = TextEditingController(text: widget.value);
  final _f = FocusNode();

  @override
  void initState() {
    super.initState();
    _f.addListener(() => setState(() {}));
  }

  @override
  void didUpdateWidget(_Field old) {
    super.didUpdateWidget(old);
    if (!_f.hasFocus && widget.value != _c.text) _c.text = widget.value;
  }

  @override
  void dispose() {
    _c.dispose();
    _f.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final focus = _f.hasFocus;
    final (Color bg, Color border) = switch (null) {
      _ when focus => (RaptorColors.bgSurface, RaptorColors.borderFocus),
      _ when widget.error => (RaptorColors.errorFieldSoft, RaptorColors.destructive),
      _ => (RaptorColors.bgSubtle, const Color(0x00000000)),
    };
    return GestureDetector(
      onTap: _f.requestFocus,
      child: AnimatedContainer(
        duration: RaptorMotion.fast,
        height: widget.compact ? 36 : 30,
        padding: EdgeInsets.symmetric(horizontal: widget.compact ? RaptorSpace.s12 : 10),
        decoration: BoxDecoration(
          color: bg,
          border: Border.all(color: border, width: 1.5),
          borderRadius: BorderRadius.circular(widget.compact ? RaptorRadius.md : RaptorRadius.sm),
        ),
        child: Row(children: [
          Expanded(
            child: Material(
              type: MaterialType.transparency,
              child: Semantics(
                label: widget.semanticLabel,
                child: TextField(
                  controller: _c,
                  focusNode: _f,
                  onChanged: widget.onChanged,
                  keyboardType: widget.numeric ? const TextInputType.numberWithOptions(decimal: true) : null,
                  cursorColor: RaptorColors.borderFocus,
                  cursorWidth: 1.5,
                  style: RaptorText.subheadline.copyWith(color: RaptorColors.textPrimary),
                  decoration: InputDecoration.collapsed(
                    hintText: widget.placeholder,
                    hintStyle: RaptorText.subheadline.copyWith(color: RaptorColors.textTertiary),
                  ),
                ),
              ),
            ),
          ),
          if (widget.suffix != null)
            Flexible(
              child: Text(
                ' ${widget.suffix}',
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.clip,
                style: RaptorText.footnote.copyWith(color: focus ? RaptorColors.textTertiary : RaptorColors.textSecondary),
              ),
            ),
        ]),
      ),
    );
  }
}
