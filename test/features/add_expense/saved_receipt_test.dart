import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:raptor_ui/raptor_ui.dart';
import 'package:test_app/core/demo_data.dart';
import 'package:test_app/core/models.dart';
import 'package:test_app/features/add_expense/saved_receipt.dart';

final _konzum = Expense(
  id: 'e1',
  storeName: 'Konzum',
  category: RaptorCategory.groceries,
  amount: 2450,
  method: PaymentMethod.cash,
  paidBy: DemoData.zejneba,
  date: DemoData.now,
  description: 'Milk, bread, chicken',
);

/// Opens the receipt from a button and reports when it is gone.
Future<bool Function()> _open(WidgetTester tester) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(390, 844);
  addTearDown(tester.view.reset);
  var done = false;
  await tester.pumpWidget(MaterialApp(
    theme: RaptorTheme.light(),
    home: Builder(
      builder: (context) => Center(
        child: TextButton(
          onPressed: () async {
            await showSavedReceipt(context, expense: _konzum, now: DemoData.now);
            done = true;
          },
          child: const Text('Open'),
        ),
      ),
    ),
  ));
  await tester.tap(find.text('Open'));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
  return () => done;
}

void main() {
  testWidgets('shows the saved expense as in Figma, then goes by itself', (tester) async {
    final done = await _open(tester);
    for (final text in ['24.50\u2009KM', 'Konzum', 'Milk, bread, chicken', 'Today, 29 Nov', 'Cash', 'Zejneba', 'Groceries']) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
    expect(find.text('Paid with'), findsOneWidget);
    // Screen readers hear it as one announcement, in reading order.
    expect(find.bySemanticsLabel(RegExp(r'^Expense saved\nGroceries\n24\.50 KM\nKonzum\nMilk, bread, chicken\nDate')), findsOneWidget);

    await tester.pump(const Duration(seconds: 1));
    expect(done(), isFalse, reason: 'still showing after 1.5 s');

    await tester.pump(const Duration(seconds: 2));
    await tester.pump();
    expect(done(), isTrue);
    expect(find.text('Konzum'), findsNothing);
  });

  testWidgets('a tap tears it straight away', (tester) async {
    final done = await _open(tester);
    await tester.tap(find.text('Konzum'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1100)); // tear + fly
    await tester.pump();
    expect(done(), isTrue);
  });

  testWidgets('with a screen reader on, it waits for a tap', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(accessibleNavigation: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final done = await _open(tester);

    await tester.pump(const Duration(seconds: 10));
    expect(done(), isFalse);
    expect(find.text('Konzum'), findsOneWidget);

    await tester.tap(find.text('Konzum'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1100));
    await tester.pump();
    expect(done(), isTrue);
  });

  testWidgets('with reduced motion it fades out instead of tearing', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final done = await _open(tester);

    await tester.pump(const Duration(milliseconds: 1800)); // into the tear
    final stub = tester.widget<Transform>(find.ancestor(of: find.byType(SavedReceiptStub), matching: find.byType(Transform)).first);
    expect(stub.transform.getRotation().isIdentity(), isTrue, reason: 'no tilt');

    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    expect(done(), isTrue);
  });
}
