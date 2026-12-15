import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:raptor_ui/raptor_ui.dart';
import 'package:test_app/app.dart';
import 'package:test_app/core/demo_data.dart';
import 'package:test_app/core/models.dart';
import 'package:test_app/features/home/home_screen.dart';
import 'package:test_app/features/home/home_summary.dart';

HomeSummary _demo({List<Expense>? expenses, List<Bill>? bills}) => HomeSummary.compute(
      now: DemoData.now,
      household: DemoData.household,
      expenses: expenses ?? DemoData.expenses,
      bills: bills ?? DemoData.bills,
    );

/// Figma's full-page frame, so every section is built.
void _fullPage(WidgetTester tester) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(390, 1627);
  addTearDown(tester.view.reset);
}

Future<void> _pump(WidgetTester tester, HomeScreen screen) async {
  _fullPage(tester);
  await tester.pumpWidget(MaterialApp(theme: RaptorTheme.light(), home: screen));
}

void main() {
  testWidgets('shows the Figma Home content', (tester) async {
    await _pump(tester, HomeScreen(summary: _demo(), profileInitial: 'Z', onSeeAllExpenses: () {}, onSeeAllBills: () {}, onSeeInsights: () {}));

    expect(find.text('Your household'), findsOneWidget);
    expect(find.text('Sunday, 29 November'), findsOneWidget);
    expect(find.text('73.88 KM'), findsOneWidget); // Left, on the gauge
    expect(find.text('900.00 KM'), findsOneWidget);
    expect(find.text('2 days to go'), findsOneWidget);

    expect(find.text('Recent purchases'), findsOneWidget);
    expect(find.byType(RaptorExpenseRow), findsNWidgets(5));
    expect(find.text('Today, 15:01'), findsOneWidget);
    expect(find.text('27 Nov, 18:19'), findsOneWidget);

    expect(find.text('Bills'), findsWidgets);
    expect(find.text('Overdue · 19 days'), findsOneWidget);
    expect(find.text('Due tomorrow'), findsNWidgets(2));
    expect(find.text('Paid on 1 Nov'), findsOneWidget);
    expect(find.byType(RaptorDashedLine), findsOneWidget);

    expect(find.text('Where your money went'), findsOneWidget);
    expect(find.text('Home and Other'), findsOneWidget);
    expect(find.text('50%'), findsOneWidget);
    expect(find.text('See all'), findsNWidgets(3));
  });

  testWidgets('a new household: no purchases, no bills, nothing to break down', (tester) async {
    await _pump(tester, HomeScreen(summary: _demo(expenses: [], bills: []), profileInitial: 'Z', onSeeAllExpenses: () {}, onSeeAllBills: () {}, onSeeInsights: () {}));

    expect(find.text('No purchases yet. Tap + to add the first one.'), findsOneWidget);
    expect(find.text('See all'), findsNothing);
    expect(find.text('Where your money went'), findsNothing);
    expect(find.byType(RaptorBillDueRow), findsNothing);
    expect(find.text('900.00 KM'), findsNWidgets(2)); // Left and Plan
  });

  testWidgets('+ opens the Add menu; a tap outside closes it', (tester) async {
    await _pump(tester, HomeScreen(summary: _demo(), profileInitial: 'Z'));
    expect(find.text('Scan receipt'), findsNothing);

    await tester.tap(find.bySemanticsLabel('Add expense'));
    await tester.pumpAndSettle();
    expect(find.text('Scan receipt'), findsOneWidget);
    expect(find.text('Add manually'), findsOneWidget);
    expect(find.bySemanticsLabel('Close'), findsOneWidget); // + turned into ×

    await tester.tapAt(const Offset(195, 200));
    await tester.pumpAndSettle();
    expect(find.text('Scan receipt'), findsNothing);
  });

  testWidgets('× closes the Add menu', (tester) async {
    await _pump(tester, HomeScreen(summary: _demo(), profileInitial: 'Z'));
    await tester.tap(find.bySemanticsLabel('Add expense'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Close'));
    await tester.pumpAndSettle();
    expect(find.text('Scan receipt'), findsNothing);
  });

  testWidgets('choosing an option closes the menu and starts that flow', (tester) async {
    var manual = 0, scan = 0;
    await _pump(tester, HomeScreen(summary: _demo(), profileInitial: 'Z', onAddManually: () => manual++, onScanReceipt: () => scan++));

    await tester.tap(find.bySemanticsLabel('Add expense'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add manually'));
    await tester.pumpAndSettle();
    expect((manual, scan), (1, 0));
    expect(find.text('Add manually'), findsNothing);

    await tester.tap(find.bySemanticsLabel('Add expense'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Scan receipt'));
    await tester.pumpAndSettle();
    expect((manual, scan), (1, 1));
  });

  testWidgets('rows, links and tabs report what was tapped', (tester) async {
    final tapped = <String>[];
    await _pump(
      tester,
      HomeScreen(
        summary: _demo(),
        profileInitial: 'Z',
        onExpense: (e) => tapped.add('expense ${e.storeName}'),
        onBill: (b) => tapped.add('bill ${b.name}'),
        onSeeAllExpenses: () => tapped.add('all expenses'),
        onSeeAllBills: () => tapped.add('all bills'),
        onSeeInsights: () => tapped.add('insights'),
        onTab: (t) => tapped.add('tab ${t.name}'),
        onProfile: () => tapped.add('profile'),
      ),
    );

    await tester.tap(find.text('Bingo'));
    await tester.tap(find.text('Utilities'));
    await tester.tap(find.text('See all').at(0));
    await tester.tap(find.text('See all').at(1));
    await tester.tap(find.text('See all').at(2));
    await tester.tap(find.text('Expenses'));
    await tester.tap(find.text('Home')); // already here: nothing to report
    await tester.tap(find.text('Z'));

    expect(tapped, ['expense Bingo', 'bill Utilities', 'all expenses', 'all bills', 'insights', 'tab expenses', 'profile']);
  });

  testWidgets('the app opens on Home', (tester) async {
    _fullPage(tester);
    await tester.pumpWidget(const RaptorApp());
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text('Sunday, 29 November'), findsOneWidget);
  });
}
