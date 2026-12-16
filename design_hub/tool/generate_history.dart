// Reads the git history of packages/raptor_ui and writes
// assets/generated/history.json for the hub's History tabs and Changelog.
//
// Run from design_hub/:
//   dart run tool/generate_history.dart
// Optional: link ticket keys like RAP-42 to your tracker:
//   dart run tool/generate_history.dart --ticket-url=https://linear.app/team/issue/
// (or set RAPTOR_TICKET_URL). Author emails are never written.

import 'dart:convert';
import 'dart:io';

const _package = 'packages/raptor_ui';
const _out = 'assets/generated/history.json';

Future<void> main(List<String> args) async {
  final root = (await _git(['rev-parse', '--show-toplevel'])).trim();
  final ticketArg = args.where((a) => a.startsWith('--ticket-url=')).map((a) => a.split('=').skip(1).join('=')).firstOrNull;
  final ticketBase = ticketArg ?? Platform.environment['RAPTOR_TICKET_URL'];

  // One record per commit: hash, author, ISO date, subject, body, then files.
  const rs = '\x1e', us = '\x1f';
  final log = await _git(
    ['log', '--no-merges', '--format=$rs%H$us%an$us%aI$us%s$us%b$us', '--name-only', '--', _package],
    cwd: root,
  );
  final commits = <Map<String, Object?>>[];
  for (final rec in log.split(rs).where((r) => r.trim().isNotEmpty)) {
    final p = rec.split(us);
    if (p.length < 6) continue;
    commits.add({
      'hash': p[0],
      'author': p[1],
      'date': p[2],
      'subject': p[3],
      'body': p[4].trim(),
      'files': p[5].split('\n').map((l) => l.trim()).where((l) => l.startsWith(_package)).toList(),
    });
  }

  // Renames: git log --name-only shows the new path. Follow each current
  // file back so commits made under an old name still count.
  final current = (await _git(['ls-files', _package], cwd: root)).split('\n').where((f) => f.endsWith('.dart')).toList();
  for (final file in current) {
    final hashes = (await _git(['log', '--follow', '--format=%H', '--', file], cwd: root)).split('\n').where((h) => h.isNotEmpty).toSet();
    for (final c in commits) {
      final files = c['files']! as List<String>;
      if (hashes.contains(c['hash']) && !files.contains(file)) files.add(file);
    }
  }

  final status = await _git(['status', '--porcelain', '--untracked-files=all', '--', _package], cwd: root);
  final uncommitted = status
      .split('\n')
      .where((l) => l.length > 3)
      .map((l) => l.substring(3).split(' -> ').last.replaceAll('"', ''))
      .toList();

  final json = {
    'repo': await _repoUrl(root),
    'ticketBaseUrl': ticketBase,
    'generatedAt': DateTime.now().toUtc().toIso8601String(),
    'commits': commits,
    'uncommitted': uncommitted,
  };
  final out = File(_out)..createSync(recursive: true);
  out.writeAsStringSync(const JsonEncoder.withIndent(' ').convert(json));
  stdout.writeln('History: ${commits.length} commits, ${uncommitted.length} uncommitted files → $_out');
}

Future<String?> _repoUrl(String root) async {
  try {
    var url = (await _git(['remote', 'get-url', 'origin'], cwd: root)).trim();
    url = url.replaceFirst(RegExp(r'^git@github\.com:'), 'https://github.com/').replaceFirst(RegExp(r'\.git$'), '');
    url = url.replaceFirst(RegExp(r'https://[^@/]+@'), 'https://'); // drop credentials if any
    return url.isEmpty ? null : url;
  } on ProcessException {
    // No git, or no origin remote: the hub links nothing.
    return null;
  }
}

Future<String> _git(List<String> args, {String? cwd}) async {
  final r = await Process.run('git', args, workingDirectory: cwd, stdoutEncoding: utf8);
  if (r.exitCode != 0) throw ProcessException('git', args, '${r.stderr}', r.exitCode);
  return r.stdout as String;
}
