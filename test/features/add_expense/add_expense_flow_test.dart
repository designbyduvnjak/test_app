import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:raptor_ui/raptor_ui.dart';
import 'package:test_app/app.dart';
import 'package:test_app/features/add_expense/add_expense_screen.dart';
import 'package:test_app/features/add_expense/saved_receipt.dart';

/// RaptorMoney puts a thin space before KM.
String _km(String amount) => '$amount\u2009KM';

void main() {
  testWidgets('Add manually: from the + menu to a new total on Home', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const RaptorApp());
    expect(find.text(_km('826.12')), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Add expense'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add manually'));
    await tester.pumpAndSettle();
    expect(find.byType(AddExpenseScreen), findsOneWidget);

    for (final k in ['2', '4', '.', '5']) {
      await tester.tap(find.descendant(of: find.byType(RaptorKeypad), matching: find.text(k)));
    }
    await tester.pump();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Konzum');
    await tester.pump();
    await tester.tap(find.text('Save expense'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    // Step 3: the receipt over Home, which hasn't counted it yet.
    expect(find.byType(AddExpenseScreen), findsNothing);
    expect(find.byType(SavedReceiptTop), findsOneWidget);
    expect(find.text(_km('826.12')), findsOneWidget);

    // It lands in Spent so far, which counts up to the new total.
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.byType(SavedReceiptTop), findsNothing);
    expect(find.text(_km('850.62')), findsOneWidget);
    expect(find.text('Konzum'), findsOneWidget);
    expect(find.text('Today, 15:30'), findsOneWidget);
  });

  testWidgets('leaving Add expense changes nothing on Home', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const RaptorApp());
    await tester.tap(find.bySemanticsLabel('Add expense'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add manually'));
    await tester.pumpAndSettle();

    await tester.tap(find.bySemanticsLabel('Back'));
    await tester.pumpAndSettle();
    expect(find.byType(AddExpenseScreen), findsNothing);
    expect(find.byType(SavedReceiptTop), findsNothing);
    expect(find.text(_km('826.12')), findsOneWidget);
  });
}
