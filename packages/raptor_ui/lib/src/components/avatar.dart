import 'package:flutter/widgets.dart';

import '../foundation/foundation.dart';
import '../tokens/colors.dart';
import '../tokens/typography.dart';

enum RaptorAvatarSize {
  /// Inline: Paid by, tags.
  small(24),

  /// Headers.
  medium(36),

  /// Extended: profile.
  large(56);

  const RaptorAvatarSize(this.size);
  final double size;
}

/// Each household member has a fixed colour.
enum RaptorAvatarTone {
  ink(RaptorColors.bgInverse, RaptorColors.textInverse),
  sky(RaptorColors.bgAccentSoft, RaptorColors.textPrimary),
  grey(RaptorColors.bgSubtle, RaptorColors.textPrimary),
  midnight(RaptorBrand.midnight, RaptorColors.textInverse);

  const RaptorAvatarTone(this.background, this.foreground);
  final Color background, foreground;
}

/// Figma: Avatar. Household member initial.
class RaptorAvatar extends StatelessWidget {
  const RaptorAvatar({
    super.key,
    required this.name,
    this.tone = RaptorAvatarTone.grey,
    this.size = RaptorAvatarSize.medium,
    this.ring = false,
    this.pending = false,
  });

  /// Full name; the first letter is shown and the name is read aloud.
  final String name;
  final RaptorAvatarTone tone;
  final RaptorAvatarSize size;

  /// Current user / selected.
  final bool ring;

  /// Invited, not joined yet: dashed outline.
  final bool pending;

  @override
  Widget build(BuildContext context) {
    final s = size.size;
    final style = switch (size) {
      RaptorAvatarSize.small => RaptorText.caption2Bold,
      RaptorAvatarSize.medium => RaptorText.footnote.copyWith(fontWeight: FontWeight.w600),
      RaptorAvatarSize.large => RaptorText.title2,
    };
    Widget a = Container(
      width: s,
      height: s,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: pending ? RaptorColors.bgSurface : tone.background,
        shape: BoxShape.circle,
        boxShadow: ring
            ? const [
                BoxShadow(color: RaptorColors.borderStrong, spreadRadius: 4),
                BoxShadow(color: RaptorColors.bgSurface, spreadRadius: 2),
              ]
            : null,
      ),
      child: Text(
        name.isEmpty ? '?' : name.characters.first.toUpperCase(),
        style: style.copyWith(color: pending ? RaptorColors.textSecondary : tone.foreground, height: 1),
      ),
    );
    if (pending) {
      a = CustomPaint(
        foregroundPainter: DashedBorderPainter(color: RaptorColors.borderDashed, radius: s / 2, strokeWidth: 1.5, dash: 3, gap: 3),
        child: a,
      );
    }
    return Semantics(label: pending ? '$name, invited' : name, child: ExcludeSemantics(child: a));
  }
}
