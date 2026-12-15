import 'package:flutter_test/flutter_test.dart';
import 'package:raptor_ui/raptor_ui.dart';
import 'package:test_app/core/demo_data.dart';
import 'package:test_app/core/models.dart';
import 'package:test_app/features/add_expense/add_expense_format.dart';
import 'package:test_app/features/add_expense/add_expense_rules.dart';

void main() {
  group('parseAmount', () {
    test('reads keypad text as fening, without floating point', () {
      expect(AddExpenseRules.parseAmount(''), 0);
      expect(AddExpenseRules.parseAmount('0'), 0);
      expect(AddExpenseRules.parseAmount('0.'), 0);
      expect(AddExpenseRules.parseAmount('0.0'), 0);
      expect(AddExpenseRules.parseAmount('5'), 500);
      expect(AddExpenseRules.parseAmount('24.5'), 2450);
      expect(AddExpenseRules.parseAmount('24.05'), 2405);
      expect(AddExpenseRules.parseAmount('0.01'), 1);
      expect(AddExpenseRules.parseAmount('9999999.99'), 999999999);
    });

    test('agrees with what the keypad builds', () {
      final keypad = RaptorAmountController();
      for (final k in ['2', '4', ',', '5']) {
        keypad.press(k);
      }
      expect(AddExpenseRules.parseAmount(keypad.value), 2450);
      keypad.set(20);
      expect(AddExpenseRules.parseAmount(keypad.value), 2000);
    });
  });

  test('Continue needs an amount; Save needs a store name', () {
    expect(AddExpenseRules.canContinue(0), isFalse);
    expect(AddExpenseRules.canContinue(1), isTrue);
    expect(AddExpenseRules.canSave(''), isFalse);
    expect(AddExpenseRules.canSave('   '), isFalse);
    expect(AddExpenseRules.canSave('Konzum'), isTrue);
  });

  test('Bills is a category only when bills count towards spending', () {
    const excluded = Household(plan: 90000, billsIncluded: false, members: []);
    const included = Household(plan: 90000, billsIncluded: true, members: []);

    expect(AddExpenseRules.categories(excluded), isNot(contains(RaptorCategory.bills)));
    expect(AddExpenseRules.categories(excluded), hasLength(10));
    expect(AddExpenseRules.categories(excluded).first, RaptorCategory.groceries);
    expect(AddExpenseRules.categories(included), RaptorCategory.values);
  });

  group('lastMethod', () {
    test("is the current user's latest method", () {
      // Zejneba's latest demo expense is Caffe Ilidža, paid in cash; Amer's
      // card purchases the day before don't count.
      expect(AddExpenseRules.lastMethod(DemoData.expenses, DemoData.zejneba), PaymentMethod.cash);

      final card = Expense(
        id: 'x',
        storeName: 'Hifa',
        category: RaptorCategory.transport,
        amount: 2000,
        method: PaymentMethod.card,
        paidBy: DemoData.zejneba,
        date: DateTime(2026, 11, 29, 16),
      );
      expect(AddExpenseRules.lastMethod([...DemoData.expenses, card], DemoData.zejneba), PaymentMethod.card);
    });

    test('is Cash before the first expense', () {
      expect(AddExpenseRules.lastMethod(const [], DemoData.amer), PaymentMethod.cash);
    });
  });

  test('build keeps the picked day at the current time and tidies the text', () {
    final e = AddExpenseRules.build(
      amount: 2450,
      method: PaymentMethod.cash,
      paidBy: DemoData.zejneba,
      day: DateTime(2026, 11, 27),
      now: DateTime(2026, 11, 29, 15, 30, 12),
      storeName: '  Konzum ',
      description: ' Milk, bread, chicken ',
      category: RaptorCategory.groceries,
      id: 'e1',
    );
    expect(e.id, 'e1');
    expect(e.storeName, 'Konzum');
    expect(e.description, 'Milk, bread, chicken');
    expect(e.date, DateTime(2026, 11, 27, 15, 30, 12));
    expect((e.amount, e.method, e.paidBy, e.category), (2450, PaymentMethod.cash, DemoData.zejneba, RaptorCategory.groceries));

    final noNote = AddExpenseRules.build(
      amount: 100,
      method: PaymentMethod.card,
      paidBy: DemoData.amer,
      day: DemoData.now,
      now: DemoData.now,
      storeName: 'Bingo',
      description: '   ',
      category: RaptorCategory.other,
    );
    expect(noNote.description, isNull);
    expect(noNote.id, isNotEmpty);
  });

  group('AddExpenseFormat', () {
    final now = DateTime(2026, 12, 3, 15, 30);

    test('date button', () {
      expect(AddExpenseFormat.dateButton(DateTime(2026, 12, 3, 9), now), 'Today');
      expect(AddExpenseFormat.dateButton(DateTime(2026, 12, 2, 23), now), 'Yesterday');
      expect(AddExpenseFormat.dateButton(DateTime(2026, 11, 27), now), '27 Nov');
      expect(AddExpenseFormat.dateButton(DateTime(2025, 11, 27), now), '27 Nov 2025');
    });

    test('receipt date, as in Figma: "Today, 3 Dec"', () {
      expect(AddExpenseFormat.receiptDate(DateTime(2026, 12, 3, 15, 30), now), 'Today, 3 Dec');
      expect(AddExpenseFormat.receiptDate(DateTime(2026, 12, 2), now), 'Yesterday, 2 Dec');
      expect(AddExpenseFormat.receiptDate(DateTime(2026, 11, 27), now), '27 Nov');
      expect(AddExpenseFormat.receiptDate(DateTime(2025, 12, 3), now), '3 Dec 2025');
    });
  });
}
