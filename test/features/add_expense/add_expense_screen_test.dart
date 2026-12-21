import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:raptor_ui/raptor_ui.dart';
import 'package:test_app/core/demo_data.dart';
import 'package:test_app/core/models.dart';
import 'package:test_app/features/add_expense/add_expense_rules.dart';
import 'package:test_app/features/add_expense/add_expense_screen.dart';

/// What the screen reported.
class _Spy {
  final saved = <Expense>[];
  int closed = 0;
}

Future<_Spy> _pump(WidgetTester tester, {List<Member>? members, PaymentMethod method = PaymentMethod.cash, Size size = const Size(390, 844)}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);
  final spy = _Spy();
  await tester.pumpWidget(MaterialApp(
    theme: RaptorTheme.light(),
    home: AddExpenseScreen(
      now: DemoData.now,
      members: members ?? DemoData.household.members,
      currentUser: DemoData.zejneba,
      categories: AddExpenseRules.categories(DemoData.household),
      method: method,
      onSave: spy.saved.add,
      onClose: () => spy.closed++,
    ),
  ));
  return spy;
}

Future<void> _type(WidgetTester tester, String keys) async {
  for (final k in keys.split('')) {
    await tester.tap(k == '⌫' ? find.bySemanticsLabel('Delete') : find.descendant(of: find.byType(RaptorKeypad), matching: find.text(k)));
  }
  await tester.pump();
}

/// The toggles are generic, so match them by type check.
final Finder _toggles = find.byWidgetPredicate((w) => w is RaptorSegmentedControl);

String _amount(WidgetTester tester) => tester.widget<RaptorAmountDisplay>(find.byType(RaptorAmountDisplay)).value;
bool _enabled(WidgetTester tester, String label) => tester.widget<RaptorButton>(find.widgetWithText(RaptorButton, label)).onPressed != null;

Future<void> _toDetails(WidgetTester tester, [String amount = '24.5']) async {
  await _type(tester, amount);
  await tester.tap(find.text('Continue'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('step 1: Continue waits for an amount; quick amounts replace it', (tester) async {
    await _pump(tester);
    expect(find.text('Add new expense'), findsOneWidget);
    expect(_amount(tester), '');
    expect(_enabled(tester, 'Continue'), isFalse);

    await _type(tester, '0.0');
    expect(_enabled(tester, 'Continue'), isFalse, reason: '0.0 is still nothing');

    await _type(tester, '⌫⌫⌫24.5');
    expect(_amount(tester), '24.5');
    expect(_enabled(tester, 'Continue'), isTrue);

    await tester.tap(find.text('10 KM'));
    await tester.pump();
    expect(_amount(tester), '10');
    expect(tester.widget<RaptorChip>(find.widgetWithText(RaptorChip, '10 KM')).selected, isTrue);
  });

  testWidgets('quick amounts are large and span the width of Continue', (tester) async {
    for (final size in const [Size(390, 844), Size(320, 640)]) {
      await _pump(tester, size: size);
      final button = tester.getRect(find.widgetWithText(RaptorButton, 'Continue'));
      final chips = find.byType(RaptorChip).evaluate().map((e) => tester.getRect(find.byWidget(e.widget))).toList();
      expect(chips, hasLength(4));
      expect(chips.first.left, button.left, reason: '$size');
      expect(chips.last.right, moreOrLessEquals(button.right), reason: '$size');
      expect(chips.map((r) => r.height).toSet(), {RaptorSize.controlMd}, reason: '$size');
      expect(chips.map((r) => r.width.round()).toSet(), hasLength(1), reason: 'equal widths at $size');
    }
  });

  testWidgets('step 1 starts on the last method, the current user and today', (tester) async {
    await _pump(tester, method: PaymentMethod.card);
    final toggles = tester.widgetList<RaptorSegmentedControl<Object?>>(_toggles).toList();
    expect(toggles.map((t) => t.value), [PaymentMethod.card, DemoData.zejneba.id]);
    expect(find.text('Today'), findsOneWidget);
  });

  testWidgets('a household of one has nobody else to pick', (tester) async {
    await _pump(tester, members: [DemoData.zejneba]);
    expect(_toggles, findsOneWidget);
    expect(find.text('Zejneba'), findsNothing);
  });

  testWidgets('step 2: Save waits for a store name, then hands over the expense', (tester) async {
    final spy = await _pump(tester);
    await tester.tap(find.text('Card'));
    await tester.tap(find.text('Amer'));
    await _toDetails(tester);

    expect(find.text('24.50 KM'), findsOneWidget);
    expect(find.text('Bills'), findsNothing, reason: 'the demo household leaves bills out');
    expect(find.byType(RaptorChip), findsNWidgets(10));
    expect(_enabled(tester, 'Save expense'), isFalse);

    await tester.enterText(find.byType(TextField).first, '   ');
    await tester.pump();
    expect(_enabled(tester, 'Save expense'), isFalse);

    await tester.enterText(find.byType(TextField).first, 'Konzum');
    await tester.enterText(find.byType(TextField).last, 'Milk, bread, chicken');
    await tester.tap(find.text('Eating out'));
    await tester.pump();
    expect(_enabled(tester, 'Save expense'), isTrue);

    await tester.tap(find.text('Save expense'));
    await tester.tap(find.text('Save expense'));
    expect(spy.saved, hasLength(1), reason: 'a double tap saves once');
    final e = spy.saved.single;
    expect(e.storeName, 'Konzum');
    expect(e.description, 'Milk, bread, chicken');
    expect(e.amount, 2450);
    expect(e.method, PaymentMethod.card);
    expect(e.paidBy.id, DemoData.amer.id);
    expect(e.category, RaptorCategory.eatingOut);
    expect(e.date, DemoData.now);
  });

  testWidgets('Groceries starts selected; the description is optional', (tester) async {
    final spy = await _pump(tester);
    await _toDetails(tester, '5');
    await tester.enterText(find.byType(TextField).first, 'Pekara Pongo');
    await tester.pump();
    await tester.tap(find.text('Save expense'));

    final e = spy.saved.single;
    expect(e.category, RaptorCategory.groceries);
    expect(e.description, isNull);
    expect(e.method, PaymentMethod.cash);
    expect(e.paidBy.id, DemoData.zejneba.id);
  });

  testWidgets('the date button picks an earlier day', (tester) async {
    final spy = await _pump(tester);
    await tester.tap(find.text('Today'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('27'));
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.text('27 Nov'), findsOneWidget);

    await _toDetails(tester);
    await tester.enterText(find.byType(TextField).first, 'Konzum');
    await tester.pump();
    await tester.tap(find.text('Save expense'));
    expect(spy.saved.single.date, DateTime(2026, 11, 27, 15, 30));
  });

  testWidgets('Back on step 2 returns to step 1 and keeps what was typed', (tester) async {
    await _pump(tester);
    await _toDetails(tester);
    await tester.enterText(find.byType(TextField).first, 'Konzum');
    await tester.tap(find.bySemanticsLabel('Back'));
    await tester.pumpAndSettle();
    expect(_amount(tester), '24.5');

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Konzum'), findsOneWidget);
  });

  testWidgets('Back on step 1 leaves; with an amount it asks first', (tester) async {
    var spy = await _pump(tester);
    await tester.tap(find.bySemanticsLabel('Back'));
    await tester.pumpAndSettle();
    expect(spy.closed, 1, reason: 'nothing typed: nothing to lose');

    spy = await _pump(tester);
    await _type(tester, '12');
    await tester.tap(find.bySemanticsLabel('Back'));
    await tester.pumpAndSettle();
    expect(find.text('Discard this expense?'), findsOneWidget);

    await tester.tap(find.text('Keep editing'));
    await tester.pumpAndSettle();
    expect((spy.closed, _amount(tester)), (0, '12'));

    await tester.tap(find.bySemanticsLabel('Back'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Discard expense'));
    await tester.pumpAndSettle();
    expect(spy.closed, 1);
  });
}
