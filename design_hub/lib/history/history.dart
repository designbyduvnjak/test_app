import 'dart:convert';

import 'package:flutter/services.dart';

/// A ticket or PR reference found in a commit message.
class TicketRef {
  const TicketRef(this.label, this.url);

  /// "#12" or "RAP-42".
  final String label;
  final String? url;
}

class HubCommit {
  HubCommit({
    required this.hash,
    required this.author,
    required this.date,
    required this.subject,
    required this.body,
    required this.files,
    required this.refs,
  });

  final String hash;
  final String author;
  final DateTime date;
  final String subject;
  final String body;

  /// Files under packages/raptor_ui this commit changed.
  final List<String> files;
  final List<TicketRef> refs;

  String get short => hash.substring(0, 7);

  /// Conventional prefix if any: feat, fix, design, docs, chore…
  String? get kind {
    final m = RegExp(r'^(\w+)(\(.+?\))?!?:').firstMatch(subject);
    return m?.group(1);
  }
}

/// Git history of the design system, written by tool/generate_history.dart.
class HubHistory {
  HubHistory({
    required this.repoUrl,
    required this.generatedAt,
    required this.commits,
    required this.uncommitted,
    this.available = true,
  });

  HubHistory.empty()
      : repoUrl = null,
        generatedAt = null,
        commits = const [],
        uncommitted = const {},
        available = false;

  final String? repoUrl;
  final DateTime? generatedAt;

  /// Newest first. Every commit that touched packages/raptor_ui.
  final List<HubCommit> commits;

  /// Files with local changes that aren't committed yet.
  final Set<String> uncommitted;

  /// False when the generator hasn't run.
  final bool available;

  static const assetPath = 'assets/generated/history.json';

  static HubHistory instance = HubHistory.empty();

  static Future<HubHistory> load() async {
    try {
      final raw = await rootBundle.loadString(assetPath);
      return HubHistory.parse(jsonDecode(raw) as Map<String, dynamic>);
    } on Object {
      // Missing asset (FlutterError), bad JSON (FormatException) or an
      // unexpected shape (TypeError): show the hub without history.
      return HubHistory.empty();
    }
  }

  factory HubHistory.parse(Map<String, dynamic> j) {
    final repo = j['repo'] as String?;
    final ticketBase = j['ticketBaseUrl'] as String?;
    return HubHistory(
      repoUrl: repo,
      generatedAt: DateTime.tryParse(j['generatedAt'] as String? ?? ''),
      uncommitted: {for (final f in (j['uncommitted'] as List? ?? const [])) f as String},
      commits: [
        for (final c in (j['commits'] as List? ?? const []).cast<Map<String, dynamic>>())
          HubCommit(
            hash: c['hash'] as String,
            author: c['author'] as String,
            date: DateTime.parse(c['date'] as String),
            subject: c['subject'] as String,
            body: c['body'] as String? ?? '',
            files: [for (final f in c['files'] as List) f as String],
            refs: parseRefs('${c['subject']}\n${c['body'] ?? ''}', repo, ticketBase),
          ),
      ],
    );
  }

  /// "#12" links to the GitHub issue or PR (GitHub redirects issues/12 to a
  /// PR when it is one). "ABC-123" is a ticket key; it links when a ticket
  /// base URL is set.
  static List<TicketRef> parseRefs(String text, String? repo, String? ticketBase) {
    final out = <String, TicketRef>{};
    for (final m in RegExp(r'(?<![\w/])#(\d+)\b').allMatches(text)) {
      final n = m.group(1)!;
      out['#$n'] = TicketRef('#$n', repo == null ? null : '$repo/issues/$n');
    }
    for (final m in RegExp(r'\b([A-Z][A-Z0-9]{1,9}-\d+)\b').allMatches(text)) {
      final k = m.group(1)!;
      out[k] = TicketRef(k, ticketBase == null ? null : '$ticketBase$k');
    }
    return out.values.toList();
  }

  /// Commits that changed any of [paths], newest first.
  List<HubCommit> forFiles(List<String> paths) =>
      [for (final c in commits) if (c.files.any(paths.contains)) c];

  bool hasLocalChanges(List<String> paths) => paths.any(uncommitted.contains);

  String? commitUrl(HubCommit c) => repoUrl == null ? null : '$repoUrl/commit/${c.hash}';
  String? fileUrl(String path, {String branch = 'develop'}) => repoUrl == null ? null : '$repoUrl/blob/$branch/$path';
}
