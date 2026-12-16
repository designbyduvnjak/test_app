import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:raptor_ui/raptor_ui.dart';

import '../shell/widgets.dart';

// Every value on these pages is read from raptor_ui, so the hub can't show a
// colour or size the app doesn't use.

class BrandPage extends StatelessWidget {
  const BrandPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const HubSectionTitle('Logo'),
      Wrap(spacing: 16, runSpacing: 16, children: [
        HubStage(label: 'Lockup', width: 360, child: const RaptorLogo(height: 40)),
        HubStage(label: 'Lockup · on Midnight', width: 360, background: RaptorBrand.midnight, child: const RaptorLogo(height: 40, color: RaptorBrand.white)),
        HubStage(label: 'Mark · app icon', width: 172, child: const RaptorLogo(layout: RaptorLogoLayout.mark, height: 56)),
        HubStage(label: 'Wordmark', width: 260, child: const RaptorLogo(layout: RaptorLogoLayout.wordmark, height: 32)),
      ]),
      const HubSectionTitle('Brand colours'),
      Wrap(spacing: 12, runSpacing: 12, children: [for (final t in RaptorBrand.core) ColorSwatchCard(token: t)]),
      const HubSectionTitle('Scales'),
      for (final MapEntry(key: name, value: (colors, core)) in RaptorBrand.scales.entries) ...[
        Text(name, style: RaptorText.subheadlineMedium),
        const SizedBox(height: 8),
        Row(children: [
          for (var i = 0; i < colors.length; i++)
            Expanded(
              child: Tooltip(
                message: '$name ${(i + 1) * 100} · ${colorHex(colors[i])}',
                child: Container(
                  height: 56,
                  color: colors[i],
                  alignment: Alignment.bottomLeft,
                  padding: const EdgeInsets.all(6),
                  child: Text(
                    '${(i + 1) * 100}${(i + 1) * 100 == core ? ' ●' : ''}',
                    style: RaptorText.caption2.copyWith(color: colors[i].computeLuminance() > .4 ? RaptorColors.textPrimary : RaptorColors.textInverse),
                  ),
                ),
              ),
            ),
        ]),
        const SizedBox(height: 16),
      ],
      const HubSectionTitle('Brand type'),
      for (final t in RaptorText.brand) TypeRow(token: t),
    ]);
  }
}

class ColorsPage extends StatelessWidget {
  const ColorsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      for (final MapEntry(key: group, value: tokens) in RaptorColors.groups.entries) ...[
        HubSectionTitle(group),
        Wrap(spacing: 12, runSpacing: 12, children: [for (final t in tokens) ColorSwatchCard(token: t)]),
      ],
      const HubSectionTitle('Open points in Figma', description: 'Values drawn in Figma that are not tokens yet. Decide whether each becomes a token or is replaced.'),
      Wrap(spacing: 12, runSpacing: 12, children: [for (final t in RaptorColors.openPoints) ColorSwatchCard(token: t)]),
      const HubSectionTitle('Primitives', description: 'Raw values. Hidden from pickers; components never use them directly.'),
      Wrap(spacing: 12, runSpacing: 12, children: [for (final t in RaptorPrimitives.all) ColorSwatchCard(token: t, compact: true)]),
    ]);
  }
}

class ColorSwatchCard extends StatelessWidget {
  const ColorSwatchCard({super.key, required this.token, this.compact = false});
  final ColorToken token;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return CopyOnTap(
      value: token.hex,
      child: Container(
        width: compact ? 132 : 172,
        decoration: BoxDecoration(
          color: RaptorColors.bgSurface,
          borderRadius: BorderRadius.circular(RaptorRadius.lg),
          border: Border.all(color: RaptorColors.borderDefault),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            height: compact ? 48 : 72,
            decoration: BoxDecoration(color: token.color, border: const Border(bottom: BorderSide(color: RaptorColors.borderSubtle))),
          ),
          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(token.name, style: RaptorText.labelChip, maxLines: 2),
              Text(token.hex, style: RaptorText.caption1.copyWith(color: RaptorColors.textSecondary)),
              if (token.aliasOf != null) Text('→ ${token.aliasOf}', style: RaptorText.caption1.copyWith(color: RaptorColors.textTertiary)),
            ]),
          ),
        ]),
      ),
    );
  }
}

class TypePage extends StatelessWidget {
  const TypePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const HubSectionTitle('Mobile scale', description: 'Figtree only. Based on iOS Dynamic Type defaults.'),
      for (final t in RaptorText.scale) TypeRow(token: t),
    ]);
  }
}

class TypeRow extends StatelessWidget {
  const TypeRow({super.key, required this.token});
  final TextStyleToken token;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: RaptorColors.borderSubtle))),
      child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
        SizedBox(
          width: 220,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(token.name, style: RaptorText.subheadlineMedium),
            Text(token.spec, style: RaptorText.caption1.copyWith(color: RaptorColors.textSecondary)),
          ]),
        ),
        Expanded(child: Text(token.sample, style: token.style.copyWith(color: RaptorColors.textPrimary), overflow: TextOverflow.ellipsis)),
      ]),
    );
  }
}

class SpacingPage extends StatelessWidget {
  const SpacingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const HubSectionTitle('Spacing scale', description: '4 pt base grid with 8 pt steps for layout.'),
      for (final (name, v, use) in RaptorSpace.all)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(children: [
            SizedBox(width: 110, child: Text(name, style: RaptorText.subheadlineMedium)),
            SizedBox(width: 50, child: Text(v.toStringAsFixed(0), style: RaptorText.footnote.copyWith(color: RaptorColors.textSecondary))),
            Container(width: v * 4, height: 16, decoration: BoxDecoration(color: RaptorColors.bgAccentSoft, borderRadius: BorderRadius.circular(3))),
            const SizedBox(width: 16),
            Expanded(child: Text(use, style: RaptorText.footnote.copyWith(color: RaptorColors.textSecondary))),
          ]),
        ),
    ]);
  }
}

class RadiusPage extends StatelessWidget {
  const RadiusPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const HubSectionTitle('Radius'),
      Wrap(spacing: 16, runSpacing: 16, children: [
        for (final (name, v, use) in RaptorRadius.all)
          SizedBox(
            width: 150,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(
                width: 150,
                height: 88,
                decoration: BoxDecoration(color: RaptorColors.bgSubtle, borderRadius: BorderRadius.circular(v), border: Border.all(color: RaptorColors.borderDashed)),
              ),
              const SizedBox(height: 8),
              Text('$name · ${v >= 999 ? 'full' : v.toStringAsFixed(0)}', style: RaptorText.labelChip),
              Text(use, style: RaptorText.caption1.copyWith(color: RaptorColors.textSecondary)),
            ]),
          ),
      ]),
      const HubSectionTitle('Sizing', description: 'Controls are 44 (iOS minimum) or 48 (Android minimum, primary buttons). Small actions are 32 with a 44 hit area.'),
      Wrap(spacing: 16, crossAxisAlignment: WrapCrossAlignment.end, children: [
        for (final (n, v) in [('control/sm', RaptorSize.controlSm), ('control/md', RaptorSize.controlMd), ('control/lg', RaptorSize.controlLg)])
          Column(children: [
            Container(width: 120, height: v, decoration: BoxDecoration(color: RaptorColors.bgSubtle, borderRadius: BorderRadius.circular(RaptorRadius.md))),
            const SizedBox(height: 6),
            Text('$n · ${v.toStringAsFixed(0)}', style: RaptorText.caption1),
          ]),
      ]),
      const HubSectionTitle('Elevation'),
      Wrap(spacing: 24, runSpacing: 24, children: [
        for (final (name, spec, shadows, r) in RaptorElevation.all)
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              width: 180,
              height: 100,
              decoration: BoxDecoration(color: RaptorColors.bgSurface, borderRadius: BorderRadius.circular(r), boxShadow: shadows),
            ),
            const SizedBox(height: 12),
            Text(name, style: RaptorText.labelChip),
            Text(spec, style: RaptorText.caption1.copyWith(color: RaptorColors.textSecondary)),
          ]),
      ]),
    ]);
  }
}

class IconsPage extends StatelessWidget {
  const IconsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final figma = RaptorIcons.all.where((i) => i.figma).length;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      HubSectionTitle('Line icons', description: '${RaptorIcons.all.length} icons, $figma from Figma. 24 pt, 1.8 stroke. Click to copy the code name.'),
      Wrap(spacing: 8, runSpacing: 8, children: [
        for (final i in RaptorIcons.all)
          CopyOnTap(
            value: 'RaptorIcons.${i.name}',
            child: Container(
              width: 112,
              height: 96,
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(RaptorRadius.lg), border: Border.all(color: RaptorColors.borderDefault)),
              child: Stack(children: [
                Center(child: Padding(padding: const EdgeInsets.only(bottom: 18), child: RaptorIcon(i))),
                Positioned(left: 0, right: 0, bottom: 10, child: Text(i.name, textAlign: TextAlign.center, style: RaptorText.caption1.copyWith(color: RaptorColors.textSecondary))),
                if (!i.figma) const Positioned(right: 6, top: 6, child: HubTag('Ext', muted: true)),
              ]),
            ),
          ),
      ]),
      const HubSectionTitle('Category glyphs and tiles', description: 'Fixed colour and glyph per category, everywhere in the app.'),
      Wrap(spacing: 16, runSpacing: 16, children: [
        for (final c in RaptorCategory.values)
          SizedBox(
            width: 96,
            child: Column(children: [
              RaptorCategoryTile(c, size: RaptorCategoryTileSize.lg),
              const SizedBox(height: 8),
              RaptorCategoryGlyph(c, size: 18, color: RaptorColors.textPrimary),
              const SizedBox(height: 4),
              Text(c.label, style: RaptorText.labelChip, textAlign: TextAlign.center),
              Text(c.token, style: RaptorText.caption1.copyWith(color: RaptorColors.textTertiary)),
            ]),
          ),
      ]),
      const HubSectionTitle('Tile sizes'),
      Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
        for (final s in RaptorCategoryTileSize.values) ...[
          Column(children: [
            RaptorCategoryTile(RaptorCategory.groceries, size: s),
            const SizedBox(height: 6),
            Text('${s.name} · ${s.size.toStringAsFixed(0)}', style: RaptorText.caption1),
          ]),
          const SizedBox(width: 24),
        ],
      ]),
    ]);
  }
}

// Previews for the overview grid, drawn with the same tokens as the pages.

Widget brandThumb(BuildContext context) => const RaptorLogo(height: 36);

Widget colorsThumb(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
      for (final c in const [RaptorBrand.black, RaptorBrand.midnight, RaptorBrand.sky, RaptorBrand.white, RaptorColors.statusSuccess, RaptorColors.statusDanger])
        Container(
          width: 40,
          height: 40,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(color: c, shape: BoxShape.circle, border: Border.all(color: RaptorColors.borderDefault)),
        ),
    ]);

Widget typeThumb(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
      const Text('Aa', style: RaptorText.brandDisplay),
      const SizedBox(width: 16),
      Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Figtree', style: RaptorText.title3),
        Text('Regular · Medium · SemiBold', style: RaptorText.footnote.copyWith(color: RaptorColors.textSecondary)),
      ]),
    ]);

Widget spacingThumb(BuildContext context) => Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
      for (final v in const [RaptorSpace.s8, RaptorSpace.s16, RaptorSpace.s24, RaptorSpace.s32, RaptorSpace.s48])
        Container(
          width: v * 4,
          height: 14,
          margin: const EdgeInsets.symmetric(vertical: 3),
          decoration: BoxDecoration(color: RaptorColors.bgAccentSoft, borderRadius: BorderRadius.circular(3)),
        ),
    ]);

Widget radiusThumb(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
      for (final r in const [RaptorRadius.sm, RaptorRadius.lg, RaptorRadius.xxl, RaptorRadius.full])
        Container(
          width: 52,
          height: 52,
          margin: const EdgeInsets.symmetric(horizontal: 5),
          decoration: BoxDecoration(color: RaptorColors.bgSubtle, borderRadius: BorderRadius.circular(r), border: Border.all(color: RaptorColors.borderDashed)),
        ),
    ]);

Widget iconsThumb(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
      for (final i in const [RaptorIcons.home, RaptorIcons.card, RaptorIcons.search, RaptorIcons.bell, RaptorIcons.clock, RaptorIcons.check])
        Padding(padding: const EdgeInsets.symmetric(horizontal: 8), child: RaptorIcon(i, size: 28, color: RaptorColors.iconPrimary)),
    ]);

/// Click to copy, with a short confirmation.
class CopyOnTap extends StatelessWidget {
  const CopyOnTap({super.key, required this.value, required this.child});
  final String value;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () {
          unawaited(Clipboard.setData(ClipboardData(text: value)));
          showRaptorToast(context, message: 'Copied $value', duration: const Duration(milliseconds: 1500), bottom: 24);
        },
        child: Tooltip(message: 'Copy $value', child: child),
      ),
    );
  }
}
