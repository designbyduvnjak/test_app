import 'dart:io';

import 'package:design_hub/catalog/catalog.dart';
import 'package:design_hub/catalog/code.dart';
import 'package:design_hub/catalog/docs.dart';
import 'package:design_hub/catalog/registry.dart';
import 'package:design_hub/history/history.dart';
import 'package:design_hub/pages/playground.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Repo root, seen from design_hub/ (where `flutter test` runs).
const _root = '..';

void main() {
  group('catalog stays in sync with the code', () {
    test('every component file in raptor_ui has a page in the hub', () {
      final files = Directory('$_root/packages/raptor_ui/lib/src/components')
          .listSync()
          .whereType<File>()
          .where((f) => f.path.endsWith('.dart'))
          .map((f) => 'packages/raptor_ui/lib/src/components/${f.uri.pathSegments.last}')
          .toSet();
      final covered = {for (final e in hubEntries) ...e.sourcePaths};
      final missing = files.difference(covered).toList()..sort();
      expect(missing, isEmpty, reason: 'Add a HubEntry (design_hub/lib/catalog/entries_*.dart) with sourcePaths for: $missing');
    });

    test('every source path in the hub exists', () {
      for (final e in hubEntries) {
        for (final p in e.sourcePaths) {
          expect(File('$_root/$p').existsSync(), isTrue, reason: '${e.id} points to $p, which does not exist');
        }
      }
    });

    test('entries in code have something to show; planned ones point to no code', () {
      for (final e in hubEntries) {
        if (e.inCode && e.page == null) {
          expect(e.examples.isNotEmpty || e.playground != null, isTrue, reason: '${e.id} has no examples');
          expect(e.sourcePaths, isNotEmpty, reason: '${e.id} has no source');
        }
        if (!e.inCode) expect(e.sourcePaths, isEmpty, reason: '${e.id} is planned but lists source files');
      }
    });

    test('every page has docs and sits in exactly one sidebar group', () {
      for (final e in hubEntries) {
        expect(hubDocs.containsKey(e.id), isTrue, reason: 'No docs for ${e.id}');
        expect(hubGroups.where((g) => g.entryIds.contains(e.id)).length, 1, reason: '${e.id} group');
      }
      expect(hubEntries.map((e) => e.id).toSet().length, hubEntries.length, reason: 'duplicate ids');
    });

    test('same 52 entries and Figma split as the HTML design system', () {
      expect(hubEntries.length, 52);
      expect(hubEntries.where((e) => e.figma).length, 33);
    });
  });

  group('history', () {
    test('finds GitHub and tracker references in commit messages', () {
      final refs = HubHistory.parseRefs('design: tighten chip padding (#12)\n\nCloses RAP-42', 'https://github.com/o/r', 'https://t.example/');
      expect(refs.map((r) => r.label), ['#12', 'RAP-42']);
      expect(refs.first.url, 'https://github.com/o/r/issues/12');
      expect(refs.last.url, 'https://t.example/RAP-42');
    });

    test('maps commits to components through their files', () {
      final h = HubHistory.parse({
        'repo': null,
        'commits': [
          {'hash': 'a' * 40, 'author': 'A', 'date': '2026-12-01T10:00:00Z', 'subject': 'design: x', 'files': ['packages/raptor_ui/lib/src/components/button.dart']},
          {'hash': 'b' * 40, 'author': 'B', 'date': '2026-11-01T10:00:00Z', 'subject': 'fix: y', 'files': ['packages/raptor_ui/lib/src/components/chip.dart']},
        ],
      });
      final button = entryById('button')!;
      expect(h.forFiles(button.sourcePaths).map((c) => c.author), ['A']);
    });
  });

  group('every playground shows its code', () {
    for (final e in hubEntries.where((e) => e.playground != null)) {
      testWidgets(e.id, (tester) async {
        final k = Knobs({});
        late Set<String> knobsWhenBuilt;
        await tester.pumpWidget(MaterialApp(
          home: Scaffold(
            body: Builder(builder: (c) {
              final w = e.playground!(c, k);
              knobsWhenBuilt = {for (final d in k.defs) d.label};
              return w;
            }),
          ),
        ));
        expect({for (final d in k.defs) d.label}, knobsWhenBuilt,
            reason: 'A knob read inside a builder (StateDemo …) never shows in the panel. Read it at the top of the playground.');
        expect(k.snippet, isNotNull, reason: 'Call k.code(...) in the ${e.id} playground');
        for (final lang in CodeLang.values) {
          expect(k.snippet!.render(lang), contains(e.codeName!), reason: '${lang.label} code for ${e.id}');
        }
      });
    }

    testWidgets('the panel switches language and copies', (tester) async {
      tester.view.physicalSize = const Size(1600, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      addTearDown(() => hubCodeLang.value = CodeLang.flutter);
      String? copied;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.setData') copied = (call.arguments as Map)['text'] as String;
        return null;
      });
      addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
      for (final e in hubEntries.where((e) => e.playground != null)) {
        await tester.pumpWidget(MaterialApp(home: Scaffold(body: SingleChildScrollView(child: HubPlayground(key: ValueKey(e.id), builder: e.playground!)))));
        await tester.pump(const Duration(milliseconds: 300));
        expect(tester.takeException(), isNull, reason: e.id);
      }
      await tester.tap(find.text('React Native'));
      await tester.pump();
      expect(hubCodeLang.value, CodeLang.reactNative);
      await tester.tap(find.text('Copy'));
      await tester.pump();
      expect(copied, contains("from '$rnPackage'"));
      expect(find.text('Copied'), findsOneWidget);
      await tester.pump(const Duration(seconds: 3));
      expect(find.text('Copy'), findsOneWidget);
    });
  });

  group('every overview card has a preview', () {
    test('in-code foundations and components have a thumbnail or an example', () {
      final onOverview = hubEntries.where((e) => groupOf(e).section != HubSection.patterns);
      final bare = [for (final e in onOverview) if (e.inCode && e.thumbnail == null && e.examples.isEmpty) e.id];
      expect(bare, isEmpty, reason: 'These show a placeholder icon on the overview. Add a thumbnail: $bare');
    });
    for (final e in hubEntries.where((e) => e.thumbnail != null)) {
      testWidgets(e.id, (tester) async {
        await tester.pumpWidget(MaterialApp(home: Scaffold(body: Center(child: Builder(builder: e.thumbnail!)))));
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('every component renders', () {
    for (final e in hubEntries.where((e) => e.inCode && e.page == null)) {
      testWidgets(e.id, (tester) async {
        tester.view.physicalSize = const Size(1600, 2400);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: Column(children: [
                for (final ex in e.examples) Builder(builder: ex.builder),
                if (e.playground != null) Builder(builder: (c) => e.playground!(c, Knobs({}))),
              ]),
            ),
          ),
        ));
        await tester.pump(const Duration(milliseconds: 300));
        expect(tester.takeException(), isNull);
      });
    }
  });
}
