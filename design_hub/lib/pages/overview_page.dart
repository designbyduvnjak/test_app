import 'package:material_ui/material_ui.dart';
import 'package:raptor_ui/raptor_ui.dart';

import '../catalog/catalog.dart';
import '../catalog/registry.dart';
import '../history/history.dart';
import '../shell/widgets.dart';
import 'history_view.dart';

const _principles = [
  ('Black does the work', 'Primary actions, the Spending card and the Add button are black. Sky is the accent: the gauge, the Daily tile, highlights.'),
  ('What’s left comes first', 'Home leads with Left to spend and Daily; Bills leads with Left to pay.'),
  ('Colour means something', 'Red only for overdue, errors and deleting. Category colours live only inside category tiles and charts.'),
  ('Calm numbers', 'Figtree Medium for amounts, decimals in a lighter tone, KM after the number.'),
  ('Plain words', 'Calm, clear and a little watchful. Short sentences, money talked about plainly, never shame.'),
  ('Undo over confirm', 'Removing an item shows a toast with Undo; dialogs only when changes would be lost.'),
];

const _openPoints = [
  'Two reds: Destructive button, missing-price border and its error use #D6403A, while red/600 is #D1343A.',
  'The Chip description says Selected is Sky with Midnight text, but the Selected variant is grey with a 1.5 px black border.',
  'Chip uses tokens that are not on Foundations: bg/selected-strong, border-selected, text-on-selected.',
  'Hard-coded colours: Toast action #8CBEF0, Totals notice #ECF3FC, missing-price #FDF2F1, search clear #D1D4D9, disabled secondary border #ECEDF0.',
  'Brand Gray 100 (#F5F6F7) differs from app gray/100 (#F2F3F5); bg/hero navy/900 (#0F131C) differs from brand Midnight (#0E1B33).',
  'sky/400 #95BFF9 (gauge) is not an app token.',
  'Add new expense uses a pill segmented control while the Segmented Control component has radius 12. Dropdown Option is 46 high, not 44. Category Tile lists sizes 22 / 40 / 48 but Dropdown uses 24.',
];

class OverviewPage extends StatelessWidget {
  const OverviewPage({super.key});

  @override
  Widget build(BuildContext context) {
    final all = hubEntries;
    final figma = all.where((e) => e.figma).length;
    final inCode = all.where((e) => e.inCode).length;
    final h = HubHistory.instance;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 44),
        decoration: BoxDecoration(color: RaptorColors.bgInverse, borderRadius: BorderRadius.circular(28)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const RaptorLogo(height: 40, color: RaptorBrand.white),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(color: const Color(0x1FFFFFFF), borderRadius: BorderRadius.circular(99)),
              child: Text('v2.0 · ${all.length} components · $figma from Figma', style: RaptorText.labelChip.copyWith(color: RaptorColors.textInverse)),
            ),
          ]),
          const SizedBox(height: 40),
          Text('Design system', style: RaptorText.displayHero.copyWith(color: RaptorColors.textInverse, fontSize: 48, height: 52 / 48)),
          const SizedBox(height: 10),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Text(
              'Every component on these pages is the real Flutter widget from packages/raptor_ui, the same code the app uses. History comes from git.',
              style: Hub.lead.copyWith(color: RaptorColors.textTertiary),
            ),
          ),
          const SizedBox(height: 28),
          Wrap(spacing: 10, runSpacing: 10, children: [
            _stat('$inCode', 'in code'),
            _stat('${all.length - inCode}', 'planned'),
            _stat(h.available ? '${h.commits.length}' : '–', 'design system commits'),
          ]),
        ]),
      ),
      const HubSectionTitle('Principles'),
      LayoutBuilder(builder: (context, c) {
        final cols = (c.maxWidth / 260).floor().clamp(1, 3);
        final w = (c.maxWidth - (cols - 1) * 12) / cols;
        return Wrap(spacing: 12, runSpacing: 12, children: [
          for (final (t, b) in _principles)
            SizedBox(
              width: w,
              child: HubCard(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(t, style: Hub.label.copyWith(fontSize: 15)),
                  const SizedBox(height: 6),
                  Text(b, style: Hub.body),
                ]),
              ),
            ),
        ]);
      }),
      const HubSectionTitle('Open points in Figma', description: 'Found while aligning the HTML file with Figma. The code follows what is drawn; decide these before development.'),
      const HubCard(child: HubBullets(_openPoints)),
      if (h.available && h.commits.isNotEmpty) ...[
        const HubSectionTitle('Recent changes'),
        CommitList(commits: h.commits.take(5).toList(), history: h, showComponents: true),
      ],
      for (final section in [HubSection.foundations, HubSection.components]) ...[
        HubSectionTitle(section.label),
        for (final g in hubGroups.where((g) => g.section == section)) ...[
          Padding(padding: const EdgeInsets.only(top: 8, bottom: 10), child: Text(g.label, style: Hub.label.copyWith(color: Hub.t3))),
          LayoutBuilder(builder: (context, c) {
            final cols = (c.maxWidth / 250).floor().clamp(1, 5);
            final w = (c.maxWidth - (cols - 1) * 14) / cols;
            return Wrap(spacing: 14, runSpacing: 14, children: [
              for (final id in g.entryIds) SizedBox(width: w, child: _EntryCard(entry: entryById(id)!)),
            ]);
          }),
          const SizedBox(height: 14),
        ],
      ],
    ]);
  }

  Widget _stat(String n, String l) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(color: const Color(0x14FFFFFF), borderRadius: BorderRadius.circular(14)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Text(n, style: RaptorText.title2.copyWith(color: RaptorColors.textInverse)),
          const SizedBox(width: 8),
          Text(l, style: RaptorText.footnote.copyWith(color: RaptorColors.textTertiary)),
        ]),
      );
}

class _EntryCard extends StatelessWidget {
  const _EntryCard({required this.entry});
  final HubEntry entry;

  @override
  Widget build(BuildContext context) {
    final e = entry;
    final preview = e.thumbnail ?? (e.examples.isNotEmpty ? e.examples.first.builder : null);
    return RaptorPressable(
      onTap: () => Navigator.of(context).pushNamed('/${e.id}'),
      semanticLabel: e.name,
      builder: (context, s) => AnimatedContainer(
        duration: RaptorMotion.fast,
        transform: Matrix4.translationValues(0, s.contains(WidgetState.hovered) ? -2 : 0, 0),
        decoration: Hub.card.copyWith(
          borderRadius: BorderRadius.circular(22),
          boxShadow: s.contains(WidgetState.hovered)
              ? const [BoxShadow(color: Color(0x140E1B33), blurRadius: 28, offset: Offset(0, 10))]
              : Hub.card.boxShadow,
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Container(
            height: 130,
            color: Hub.stage,
            padding: const EdgeInsets.all(10),
            child: preview == null
                ? Center(child: RaptorIcon(groupOf(e).icon, size: 32, color: Hub.t4))
                : IgnorePointer(child: ClipRect(child: FittedBox(fit: BoxFit.scaleDown, child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 400), child: Builder(builder: preview))))),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            child: Row(children: [
              Expanded(child: Text(e.name, style: Hub.label.copyWith(fontSize: 14))),
              if (!e.inCode) const HubTag('Planned', muted: true) else if (e.figma) const HubTag('Figma'),
            ]),
          ),
        ]),
      ),
    );
  }
}
