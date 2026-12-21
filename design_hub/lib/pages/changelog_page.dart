import 'package:material_ui/material_ui.dart';

import '../history/history.dart';
import '../shell/widgets.dart';
import 'history_view.dart';

/// Every commit that changed the design system, grouped by month.
class ChangelogPage extends StatelessWidget {
  const ChangelogPage({super.key});

  @override
  Widget build(BuildContext context) {
    final h = HubHistory.instance;
    const months = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];
    final byMonth = <String, List<HubCommit>>{};
    for (final c in h.commits) {
      final d = c.date.toLocal();
      byMonth.putIfAbsent('${months[d.month - 1]} ${d.year}', () => []).add(c);
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Semantics(header: true, child: const Text('Changelog', style: Hub.title)),
      const SizedBox(height: 10),
      ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: const Text(
          'Every commit that changed packages/raptor_ui, newest first, with the components it touched. Commit messages that mention #12 or a ticket key like RAP-42 link to the ticket.',
          style: Hub.lead,
        ),
      ),
      if (h.generatedAt != null) ...[
        const SizedBox(height: 10),
        Text('Read from git ${formatDate(h.generatedAt!)}${h.uncommitted.isEmpty ? '' : ' · ${h.uncommitted.length} files with uncommitted changes'}', style: Hub.small),
      ],
      const SizedBox(height: 12),
      if (!h.available)
        const Padding(padding: EdgeInsets.only(top: 20), child: HistoryMissing())
      else if (h.commits.isEmpty)
        const Padding(padding: EdgeInsets.only(top: 20), child: HubCard(child: Text('No commits to the design system yet.', style: Hub.body)))
      else
        for (final MapEntry(key: month, value: commits) in byMonth.entries) ...[
          HubSectionTitle(month),
          CommitList(commits: commits, history: h, showComponents: true),
        ],
    ]);
  }
}
