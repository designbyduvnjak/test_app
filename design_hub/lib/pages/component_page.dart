import 'package:material_ui/material_ui.dart';
import 'package:raptor_ui/raptor_ui.dart';

import '../catalog/catalog.dart';
import '../catalog/registry.dart';
import '../history/history.dart';
import '../shell/widgets.dart';
import 'history_view.dart';
import 'playground.dart';

enum _Tab { overview, specs, guidelines, accessibility, history }

/// One page per catalog entry: header, then tabs like the HTML file plus
/// History.
class ComponentPage extends StatefulWidget {
  const ComponentPage({super.key, required this.entry});
  final HubEntry entry;

  @override
  State<ComponentPage> createState() => _ComponentPageState();
}

class _ComponentPageState extends State<ComponentPage> {
  _Tab _tab = _Tab.overview;

  HubEntry get e => widget.entry;
  HubDocs get d => docsFor(e.id);

  List<_Tab> get _tabs => [
        _Tab.overview,
        if (d.specs.isNotEmpty || d.parts.isNotEmpty || d.states.isNotEmpty) _Tab.specs,
        if (d.hasGuidelines) _Tab.guidelines,
        if (d.hasA11y) _Tab.accessibility,
        if (e.inCode && e.sourcePaths.isNotEmpty) _Tab.history,
      ];

  @override
  Widget build(BuildContext context) {
    final tabs = _tabs;
    final tab = tabs.contains(_tab) ? _tab : _Tab.overview;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _Header(entry: e, docs: d),
      const SizedBox(height: 28),
      Container(
        decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Hub.line))),
        child: Row(children: [
          for (final t in tabs) _tabButton(t, t == tab),
        ]),
      ),
      const SizedBox(height: 8),
      switch (tab) {
        _Tab.overview => _overview(),
        _Tab.specs => _specs(),
        _Tab.guidelines => _guidelines(),
        _Tab.accessibility => _a11y(),
        _Tab.history => Padding(padding: const EdgeInsets.only(top: 28), child: ComponentHistory(entry: e)),
      },
      const SizedBox(height: 56),
      _PrevNext(entry: e),
    ]);
  }

  Widget _tabButton(_Tab t, bool on) {
    final count = t == _Tab.history ? HubHistory.instance.forFiles(e.sourcePaths).length : null;
    final label = switch (t) {
      _Tab.overview => 'Overview',
      _Tab.specs => 'Specs',
      _Tab.guidelines => 'Guidelines',
      _Tab.accessibility => 'Accessibility',
      _Tab.history => 'History',
    };
    return Padding(
      padding: const EdgeInsets.only(right: 28),
      child: RaptorPressable(
        onTap: () => setState(() => _tab = t),
        selected: on,
        semanticLabel: label,
        builder: (context, s) => Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(border: Border(bottom: BorderSide(color: on ? Hub.t1 : const Color(0x00000000), width: 2))),
          child: Row(children: [
            Text(label, style: RaptorText.subheadlineMedium.copyWith(color: on || s.contains(WidgetState.hovered) ? Hub.t1 : RaptorColors.textSecondary)),
            if (count != null && count > 0) ...[const SizedBox(width: 6), HubTag('$count', muted: true)],
          ]),
        ),
      ),
    );
  }

  Widget _overview() {
    if (!e.inCode) {
      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const SizedBox(height: 28),
        HubCard(
          child: Row(children: [
            const RaptorIcon(RaptorIcons.clock, color: Hub.t3),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Not in code yet. This page shows the guidance from the HTML design system; the component is planned for the Extended set.',
                style: Hub.body,
              ),
            ),
          ]),
        ),
      ]);
    }
    if (e.page != null) {
      return Padding(padding: const EdgeInsets.only(bottom: 8), child: e.page!(context));
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      if (e.playground != null) ...[
        const HubSectionTitle('Playground', description: 'The real widget from raptor_ui. Change the options to see every combination.'),
        HubPlayground(key: ValueKey(e.id), builder: e.playground!),
      ],
      if (e.examples.isNotEmpty) ...[
        const HubSectionTitle('Examples and states'),
        LayoutBuilder(builder: (context, c) {
          final cols = (c.maxWidth / 340).floor().clamp(1, 4);
          final w = (c.maxWidth - (cols - 1) * 16) / cols;
          return Wrap(spacing: 16, runSpacing: 16, children: [
            for (final ex in e.examples)
              SizedBox(
                width: ex.wide ? (cols >= 2 ? w * 2 + 16 : w) : w,
                child: HubStage(
                  label: ex.label,
                  note: ex.note,
                  background: ex.dark ? RaptorColors.bgInverse : null,
                  minHeight: ex.height ?? 180,
                  child: Builder(builder: ex.builder),
                ),
              ),
          ]);
        }),
      ],
    ]);
  }

  Widget _specs() {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      if (d.parts.isNotEmpty) ...[
        const HubSectionTitle('Anatomy'),
        HubTable(headers: const ['Part', 'Description'], rows: [for (final (a, b) in d.parts) [a, b]], widths: const {0: FixedColumnWidth(220)}),
      ],
      if (d.specs.isNotEmpty) ...[
        const HubSectionTitle('Specs'),
        HubTable(headers: const ['Property', 'Value'], rows: [for (final (a, b) in d.specs) [a, b]], widths: const {0: FixedColumnWidth(220)}),
      ],
      if (d.states.isNotEmpty) ...[
        const HubSectionTitle('Interaction states'),
        HubTable(headers: const ['State', 'What changes', 'Token'], rows: [for (final (a, b, c) in d.states) [a, b, c]], widths: const {0: FixedColumnWidth(160), 2: FixedColumnWidth(200)}),
      ],
    ]);
  }

  Widget _guidelines() {
    Widget list(String t, List<String> items) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          HubSectionTitle(t),
          HubCard(child: HubBullets(items)),
        ]);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      if (d.use.isNotEmpty || d.avoid.isNotEmpty) ...[
        const HubSectionTitle('When to use'),
        DoDont(dos: d.use, donts: d.avoid, doTitle: 'Use for', dontTitle: 'Don’t use for'),
      ],
      if (d.dos.isNotEmpty || d.donts.isNotEmpty) ...[
        const HubSectionTitle('Usage'),
        DoDont(dos: d.dos, donts: d.donts),
      ],
      if (d.place.isNotEmpty) list('Placement', d.place),
      if (d.content.isNotEmpty) list('Content', d.content),
      if (d.notes.isNotEmpty) list('UX notes', d.notes),
    ]);
  }

  Widget _a11y() {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      if (d.role != null || d.label != null) ...[
        const HubSectionTitle('Semantics'),
        HubTable(
          headers: const ['', ''],
          rows: [if (d.role != null) ['Role', d.role!], if (d.label != null) ['Accessible name', d.label!]],
          widths: const {0: FixedColumnWidth(220)},
        ),
      ],
      if (d.keyboard.isNotEmpty) ...[
        const HubSectionTitle('Keyboard'),
        HubTable(headers: const ['Key', 'Action'], rows: [for (final (a, b) in d.keyboard) [a, b]], widths: const {0: FixedColumnWidth(220)}),
      ],
      if (d.a11y.isNotEmpty) ...[
        const HubSectionTitle('Notes'),
        HubCard(child: HubBullets(d.a11y)),
      ],
    ]);
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.entry, required this.docs});
  final HubEntry entry;
  final HubDocs docs;

  @override
  Widget build(BuildContext context) {
    final e = entry;
    final h = HubHistory.instance;
    final commits = h.forFiles(e.sourcePaths);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Text(groupOf(e).section.label, style: RaptorText.footnote.copyWith(color: Hub.t3, fontWeight: FontWeight.w500)),
        const SizedBox(width: 8),
        const RaptorIcon(RaptorIcons.chevronRight, size: 14, color: Hub.t3),
        const SizedBox(width: 8),
        Text(groupOf(e).label, style: RaptorText.footnote.copyWith(color: Hub.t3, fontWeight: FontWeight.w500)),
      ]),
      const SizedBox(height: 14),
      Semantics(header: true, child: Text(e.name, style: Hub.title)),
      const SizedBox(height: 10),
      if (docs.desc.isNotEmpty) ConstrainedBox(constraints: const BoxConstraints(maxWidth: 720), child: SelectableText(docs.desc, style: Hub.lead)),
      const SizedBox(height: 16),
      Wrap(spacing: 8, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
        e.figma ? const HubTag('Figma') : const HubTag('Extended', muted: true),
        if (e.inCode)
          const HubTag('In code', color: Hub.green, background: Color(0xFFE4F5EA))
        else
          const HubTag('Planned', muted: true),
        if (h.hasLocalChanges(e.sourcePaths)) const HubTag('Uncommitted changes', color: Hub.amber, background: Hub.amberSoft),
        if (e.codeName != null) Text(e.codeName!, style: Hub.mono.copyWith(color: Hub.t1)),
        if (commits.isNotEmpty) Text('· last changed by ${commits.first.author}, ${formatDate(commits.first.date)}', style: Hub.small),
      ]),
      if (e.sourcePaths.isNotEmpty) ...[
        const SizedBox(height: 10),
        Wrap(spacing: 16, runSpacing: 4, children: [
          for (final p in e.sourcePaths)
            HubLink(p.replaceFirst('packages/raptor_ui/lib/src/', 'raptor_ui/'), url: h.fileUrl(p), icon: RaptorIcons.receipt, style: Hub.small.copyWith(color: Hub.blue, fontWeight: FontWeight.w500)),
        ]),
      ],
    ]);
  }
}

class _PrevNext extends StatelessWidget {
  const _PrevNext({required this.entry});
  final HubEntry entry;

  @override
  Widget build(BuildContext context) {
    final i = hubEntries.indexOf(entry);
    final prev = i > 0 ? hubEntries[i - 1] : null;
    final next = i < hubEntries.length - 1 ? hubEntries[i + 1] : null;
    Widget link(HubEntry e, bool back) => RaptorButton(
          label: e.name,
          variant: RaptorButtonVariant.ghost,
          icon: back ? RaptorIcons.arrowLeft : null,
          trailingIcon: back ? null : RaptorIcons.arrowRight,
          onPressed: () => Navigator.of(context).pushNamed('/${e.id}'),
        );
    return Container(
      padding: const EdgeInsets.only(top: 20),
      decoration: const BoxDecoration(border: Border(top: BorderSide(color: Hub.line))),
      child: Row(children: [
        if (prev != null) link(prev, true),
        const Spacer(),
        if (next != null) link(next, false),
      ]),
    );
  }
}
