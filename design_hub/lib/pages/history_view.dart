import 'package:material_ui/material_ui.dart';
import 'package:raptor_ui/raptor_ui.dart';

import '../catalog/catalog.dart';
import '../catalog/registry.dart';
import '../history/history.dart';
import '../shell/widgets.dart';

String formatDate(DateTime d) {
  const m = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
  final l = d.toLocal();
  return '${l.day} ${m[l.month - 1]} ${l.year}, ${l.hour.toString().padLeft(2, '0')}:${l.minute.toString().padLeft(2, '0')}';
}

/// Components a commit touched, by matching its files to catalog entries.
List<HubEntry> entriesForCommit(HubCommit c) => [
      for (final e in hubEntries)
        if (e.sourcePaths.any(c.files.contains)) e,
    ];

/// Shown when the history file hasn't been generated yet.
class HistoryMissing extends StatelessWidget {
  const HistoryMissing({super.key});

  @override
  Widget build(BuildContext context) {
    return HubCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('History isn’t loaded yet', style: Hub.label.copyWith(fontSize: 15)),
        const SizedBox(height: 6),
        const Text(
          'The history comes from git. Start the hub with the “Design hub” launch configuration or run_hub.sh; both read the git log first. Or run this in design_hub/:',
          style: Hub.body,
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: Hub.s2, borderRadius: BorderRadius.circular(10)),
          child: const SelectableText('dart run tool/generate_history.dart', style: Hub.mono),
        ),
      ]),
    );
  }
}

/// A list of commits, newest first.
class CommitList extends StatelessWidget {
  const CommitList({super.key, required this.commits, required this.history, this.showComponents = false});
  final List<HubCommit> commits;
  final HubHistory history;
  final bool showComponents;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: Hub.card,
      clipBehavior: Clip.antiAlias,
      child: Column(children: [
        for (var i = 0; i < commits.length; i++)
          Container(
            decoration: BoxDecoration(border: i == 0 ? null : const Border(top: BorderSide(color: Hub.line))),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: _CommitRow(commit: commits[i], history: history, showComponents: showComponents),
          ),
      ]),
    );
  }
}

class _CommitRow extends StatelessWidget {
  const _CommitRow({required this.commit, required this.history, required this.showComponents});
  final HubCommit commit;
  final HubHistory history;
  final bool showComponents;

  @override
  Widget build(BuildContext context) {
    final c = commit;
    final kind = c.kind;
    final comps = showComponents ? entriesForCommit(c) : const <HubEntry>[];
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      RaptorAvatar(name: c.author, tone: _tone(c.author)),
      const SizedBox(width: 14),
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Wrap(spacing: 8, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
            if (kind != null) HubTag(kind, muted: kind != 'design' && kind != 'feat', background: _kindBg(kind), color: _kindFg(kind)),
            SelectableText(c.subject.replaceFirst(RegExp(r'^\w+(\(.+?\))?!?:\s*'), ''), style: Hub.body.copyWith(color: Hub.t1, fontWeight: FontWeight.w500)),
          ]),
          const SizedBox(height: 4),
          Wrap(spacing: 12, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
            Text('${c.author} · ${formatDate(c.date)}', style: Hub.small),
            HubLink(c.short, url: history.commitUrl(c), icon: RaptorIcons.commit, style: Hub.small.copyWith(color: Hub.blue, fontWeight: FontWeight.w600)),
            for (final r in c.refs) HubLink(r.label, url: r.url, icon: RaptorIcons.tag, style: Hub.small.copyWith(color: Hub.blue, fontWeight: FontWeight.w600)),
          ]),
          if (c.body.isNotEmpty) ...[
            const SizedBox(height: 6),
            SelectableText(c.body.split('\n').where((l) => !l.startsWith('Co-Authored-By')).join('\n').trim(), style: Hub.small.copyWith(color: Hub.t2)),
          ],
          if (comps.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(spacing: 6, runSpacing: 6, children: [
              for (final e in comps)
                RaptorPressable(
                  onTap: () => Navigator.of(context).pushNamed('/${e.id}'),
                  semanticLabel: e.name,
                  builder: (context, s) => HubTag(e.name, muted: true, color: s.contains(WidgetState.hovered) ? Hub.t1 : null),
                ),
            ]),
          ],
        ]),
      ),
    ]);
  }

  static RaptorAvatarTone _tone(String author) {
    const tones = [RaptorAvatarTone.ink, RaptorAvatarTone.sky, RaptorAvatarTone.midnight, RaptorAvatarTone.grey];
    return tones[author.codeUnits.fold(0, (a, b) => a + b) % tones.length];
  }

  static Color? _kindBg(String k) => switch (k) {
        'design' => Hub.blueSoft,
        'feat' => const Color(0xFFE4F5EA),
        'fix' => const Color(0xFFFDECEC),
        _ => null,
      };
  static Color? _kindFg(String k) => switch (k) {
        'design' => Hub.blue,
        'feat' => Hub.green,
        'fix' => Hub.red,
        _ => null,
      };
}

/// History tab of a component.
class ComponentHistory extends StatelessWidget {
  const ComponentHistory({super.key, required this.entry});
  final HubEntry entry;

  @override
  Widget build(BuildContext context) {
    final h = HubHistory.instance;
    if (!h.available) return const HistoryMissing();
    final commits = h.forFiles(entry.sourcePaths);
    final local = h.hasLocalChanges(entry.sourcePaths);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (local) ...[
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(color: Hub.amberSoft, borderRadius: BorderRadius.circular(12)),
          child: Row(children: [
            const RaptorIcon(RaptorIcons.alert, size: 18, color: Hub.amber),
            const SizedBox(width: 10),
            Expanded(child: Text('This component has changes on this computer that aren’t committed yet.', style: Hub.body.copyWith(color: Hub.t1))),
          ]),
        ),
        const SizedBox(height: 16),
      ],
      if (commits.isEmpty)
        HubCard(child: Text('No commits yet. The first commit that changes ${entry.sourcePaths.map((p) => p.split('/').last).join(', ')} will show here.', style: Hub.body))
      else ...[
        Text('${commits.length} change${commits.length == 1 ? '' : 's'} · last by ${commits.first.author} on ${formatDate(commits.first.date)}', style: Hub.small),
        const SizedBox(height: 12),
        CommitList(commits: commits, history: h),
      ],
      const SizedBox(height: 16),
      const Text(
        'Link a change to a ticket by writing its number in the commit message: #12 for a GitHub issue or pull request, or a key like RAP-42.',
        style: Hub.small,
      ),
    ]);
  }
}
