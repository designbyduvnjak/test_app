import 'package:flutter/widgets.dart';

import '../foundation/foundation.dart';
import '../tokens/colors.dart';
import '../tokens/typography.dart';

enum RaptorMoneySize {
  /// Display/Hero 40/44. Spending card, summary cards.
  large,

  /// Title/Title 1 24/30. Tiles, stats.
  medium,

  /// Title/Title 2 20/26. Totals inside charts.
  compact,

  /// Subheadline Medium 15/20. Rows.
  small,
}

/// Amount with lighter decimals and a small KM: 826.12 KM.
class RaptorMoney extends StatelessWidget {
  const RaptorMoney(
    this.amount, {
    super.key,
    this.size = RaptorMoneySize.large,
    this.color = RaptorColors.textPrimary,
    this.decimalsColor,
    this.currency = 'KM',
    this.hidden = false,
    this.currencySize,
  });

  final double amount;
  final RaptorMoneySize size;
  final Color color;

  /// Defaults: tertiary at large, body at medium, same colour at compact and small.
  final Color? decimalsColor;
  final String currency;

  /// Privacy mode: •••
  final bool hidden;

  /// Overrides the KM size (the Spending card uses 18, tiles 12).
  final double? currencySize;

  @override
  Widget build(BuildContext context) {
    final base = switch (size) {
      RaptorMoneySize.large => RaptorText.displayHero,
      RaptorMoneySize.medium => RaptorText.title1,
      RaptorMoneySize.compact => RaptorText.title2,
      RaptorMoneySize.small => RaptorText.subheadlineMedium,
    };
    final dec = decimalsColor ??
        switch (size) {
          RaptorMoneySize.large => RaptorColors.textTertiary,
          RaptorMoneySize.medium => RaptorColors.textBody,
          RaptorMoneySize.compact || RaptorMoneySize.small => color,
        };
    final curSize = currencySize ?? (size == RaptorMoneySize.small ? base.fontSize! : base.fontSize! * .45);
    final (whole, cents) = RaptorFormat.split(amount);
    return Semantics(
      label: hidden ? 'Amount hidden' : RaptorFormat.km(amount),
      child: ExcludeSemantics(
        child: Text.rich(
          TextSpan(style: base.copyWith(color: color, fontFeatures: const [FontFeature.tabularFigures()]), children: [
            TextSpan(text: hidden ? '•••' : whole),
            if (!hidden) TextSpan(text: cents, style: TextStyle(color: dec)),
            TextSpan(
              text: size == RaptorMoneySize.small ? ' $currency' : ' $currency',
              style: TextStyle(fontSize: curSize, letterSpacing: 0, color: size == RaptorMoneySize.small ? color : null),
            ),
          ]),
        ),
      ),
    );
  }
}
