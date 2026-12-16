import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../foundation/foundation.dart';
import '../icons/raptor_icons.dart';
import '../tokens/colors.dart';
import '../tokens/layout.dart';
import '../tokens/typography.dart';

/// Holds what was typed on the keypad, as text ("24.5").
/// Dot for decimals, max 2 decimals, max 7 integer digits.
class RaptorAmountController extends ValueNotifier<String> {
  // ValueNotifier calls its parameter _value, a private name this one can't share.
  // ignore: matching_super_parameters
  RaptorAmountController([super.value = '']);

  double get amount => double.tryParse(value) ?? 0;

  void press(String key) {
    var v = value;
    if (key == '⌫') {
      v = v.isEmpty ? v : v.substring(0, v.length - 1);
    } else if (key == '.' || key == ',') {
      if (v.contains('.')) return;
      v = v.isEmpty ? '0.' : '$v.';
    } else {
      final parts = v.split('.');
      if (parts.length == 2 && parts[1].length >= 2) return;
      if (parts.length == 1 && parts[0].replaceAll('0', '').length >= 7) return;
      v = v == '0' ? key : '$v$key';
    }
    value = v;
  }

  /// Quick amounts replace what was typed.
  void set(num amount) => value = amount == amount.roundToDouble() ? '${amount.round()}' : amount.toString();
}

/// Figma: Add expense · Step 1 amount. Large number, blue caret, KM after it.
/// A long amount that doesn't fit the width shrinks, so it never overflows.
class RaptorAmountDisplay extends StatefulWidget {
  const RaptorAmountDisplay({super.key, required this.value, this.showCaret = true, this.error, this.currency = 'KM'});

  /// What was typed. Empty shows a grey 0.
  final String value;
  final bool showCaret;

  /// Extended: warns, never blocks. e.g. "50.00 KM over this month’s plan".
  final String? error;
  final String currency;

  @override
  State<RaptorAmountDisplay> createState() => _RaptorAmountDisplayState();
}

class _RaptorAmountDisplayState extends State<RaptorAmountDisplay> {
  bool _caretOn = true;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 500), (_) => setState(() => _caretOn = !_caretOn));
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final empty = widget.value.isEmpty;
    final color = empty
        ? RaptorColors.textTertiary
        : (widget.error != null ? RaptorColors.textDanger : RaptorColors.textPrimary);
    final spoken = empty ? '0' : widget.value.replaceAll('.', ' point ');
    return Semantics(
      label: 'Amount in ${widget.currency}',
      value: '$spoken ${widget.currency}',
      liveRegion: true,
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(empty ? '0' : widget.value, style: RaptorText.amount.copyWith(color: color, fontFeatures: const [FontFeature.tabularFigures()])),
              if (widget.showCaret)
                Padding(
                  padding: const EdgeInsets.only(left: 2, right: 2, bottom: 4),
                  child: Opacity(
                    opacity: _caretOn ? 1 : 0,
                    child: Container(width: 2, height: 66, color: RaptorColors.borderFocus),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.only(left: 4, bottom: 9),
                child: Text(widget.currency, style: RaptorText.subheadline.copyWith(color: RaptorColors.textTertiary)),
              ),
            ],
          ),
        ),
        if (widget.error != null) ...[
          const SizedBox(height: RaptorSpace.s8),
          Text(widget.error!, style: RaptorText.footnote.copyWith(color: RaptorColors.destructive)),
        ],
      ]),
    );
  }
}

/// Custom number keypad, so it looks the same on iOS and Android.
/// Also accepts a hardware keyboard while focused.
class RaptorKeypad extends StatelessWidget {
  const RaptorKeypad({super.key, required this.onKey});

  final ValueChanged<String> onKey;

  static const keys = ['1', '2', '3', '4', '5', '6', '7', '8', '9', '.', '0', '⌫'];

  @override
  Widget build(BuildContext context) {
    return Focus(
      autofocus: true,
      onKeyEvent: (node, event) {
        if (event is! KeyDownEvent) return KeyEventResult.ignored;
        final ch = event.character;
        if (event.logicalKey == LogicalKeyboardKey.backspace) {
          onKey('⌫');
          return KeyEventResult.handled;
        }
        if (ch != null && RegExp(r'^[0-9.,]$').hasMatch(ch)) {
          onKey(ch == ',' ? '.' : ch);
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;
      },
      child: LayoutBuilder(builder: (context, c) {
        final w = (c.maxWidth.isFinite ? c.maxWidth : 358) / 3;
        return Wrap(
          runSpacing: RaptorSpace.s4,
          children: [
            for (final k in keys)
              SizedBox(
                width: w,
                child: RaptorPressable(
                  onTap: () => onKey(k),
                  semanticLabel: k == '⌫' ? 'Delete' : (k == '.' ? 'Decimal point' : k),
                  builder: (context, states) => AnimatedContainer(
                    duration: RaptorMotion.fast,
                    height: 52,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: states.contains(WidgetState.pressed) ? RaptorColors.bgSubtle : null,
                      borderRadius: BorderRadius.circular(RaptorRadius.lg),
                    ),
                    child: k == '⌫'
                        ? const RaptorIcon(RaptorIcons.backspace, size: 24)
                        : Text(k, style: RaptorText.keypad.copyWith(color: RaptorColors.textPrimary)),
                  ),
                ),
              ),
          ],
        );
      }),
    );
  }
}
