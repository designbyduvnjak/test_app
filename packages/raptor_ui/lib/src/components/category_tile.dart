import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../icons/category.dart';
import '../icons/raptor_icons.dart';
import '../tokens/colors.dart';

enum RaptorCategoryTileSize {
  xs(24),
  sm(32),
  md(40),
  lg(48);

  const RaptorCategoryTileSize(this.size);
  final double size;
}

/// Figma: Category Tile. A rounded square in the category colour with two
/// soft blurred blobs and the white category glyph. Radius is 20.83 % of size.
class RaptorCategoryTile extends StatelessWidget {
  const RaptorCategoryTile(this.category, {super.key, this.size = RaptorCategoryTileSize.md});

  final RaptorCategory category;
  final RaptorCategoryTileSize size;

  @override
  Widget build(BuildContext context) {
    final s = size.size;
    return Semantics(
      label: category.label,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(s * .2083),
        child: SizedBox.square(
          dimension: s,
          child: Stack(children: [
            Positioned.fill(child: ColoredBox(color: category.base)),
            _blob(left: -.125 * s, top: .375 * s, d: .708 * s, opacity: .75, blur: .208 * s),
            _blob(left: .542 * s, top: -.167 * s, d: .458 * s, opacity: .6, blur: .167 * s),
            Positioned.fill(child: ColoredBox(color: category.base.withValues(alpha: .35))),
            Center(child: RaptorCategoryGlyph(category, size: s * .46, color: RaptorColors.textInverse, cutColor: category.base)),
          ]),
        ),
      ),
    );
  }

  Widget _blob({required double left, required double top, required double d, required double opacity, required double blur}) {
    return Positioned(
      left: left,
      top: top,
      width: d,
      height: d,
      child: ImageFiltered(
        imageFilter: ui.ImageFilter.blur(sigmaX: blur / 2, sigmaY: blur / 2, tileMode: TileMode.decal),
        child: DecoratedBox(
          decoration: BoxDecoration(color: category.blob.withValues(alpha: opacity), shape: BoxShape.circle),
        ),
      ),
    );
  }
}

/// 44 px grey circle with a 20 px line icon: bills, settings rows.
class RaptorIconCircle extends StatelessWidget {
  const RaptorIconCircle(this.icon, {super.key, this.size = 44, this.color = RaptorColors.iconPrimary});

  final RaptorIconData icon;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(color: RaptorColors.bgSubtle, shape: BoxShape.circle),
      alignment: Alignment.center,
      child: RaptorIcon(icon, size: size * 20 / 44, color: color),
    );
  }
}
