import 'package:flutter_test/flutter_test.dart';
import 'package:raptor_ui/raptor_ui.dart';
import 'package:test_app/core/demo_data.dart';
import 'package:test_app/core/models.dart';
import 'package:test_app/features/home/home_summary.dart';

const _plan = Household(plan: 90000, billsIncluded: false, members: [DemoData.zejneba, DemoData.amer]);

Expense _expense(int amount, DateTime date, {RaptorCategory category = RaptorCategory.groceries, String store = 'Bingo'}) => Expense(
      id: '${date.millisecondsSinceEpoch}-$store',
      storeName: store,
      category: category,
      amount: amount,
      method: PaymentMethod.card,
      paidBy: DemoData.amer,
      date: date,
    );

HomeSummary _compute({DateTime? now, Household household = _plan, List<Expense> expenses = const [], List<Bill> bills = const []}) =>
    HomeSummary.compute(now: now ?? DateTime(2026, 11, 29, 15, 30), household: household, expenses: expenses, bills: bills);

void main() {
  group('monthly numbers (PRD §7.1)', () {
    test('match the Figma Home screen', () {
      final s = HomeSummary.compute(now: DemoData.now, household: DemoData.household, expenses: DemoData.expenses, bills: DemoData.bills);
      expect(s.spent, 82612);
      expect(s.plan, 90000);
      expect(s.left, 7388);
      expect(s.daysToGo, 2);
      expect(s.daily, 3694);
      expect(s.overPlan, isFalse);
    });

    test('count only expenses in the current calendar month', () {
      final s = _compute(expenses: [
        _expense(1000, DateTime(2026, 11, 1)),
        _expense(500, DateTime(2026, 11, 29, 23, 59)),
        _expense(9999, DateTime(2026, 10, 31, 23, 59)),
        _expense(9999, DateTime(2026, 12, 1)),
      ]);
      expect(s.spent, 1500);
    });

    test('days to go include today', () {
      expect(_compute(now: DateTime(2026, 11, 30, 23)).daysToGo, 1);
      expect(_compute(now: DateTime(2026, 11, 1)).daysToGo, 30);
      expect(_compute(now: DateTime(2028, 2, 1)).daysToGo, 29);
    });

    test('over plan: left and daily stay at 0', () {
      final s = _compute(expenses: [_expense(95000, DateTime(2026, 11, 5))]);
      expect(s.overPlan, isTrue);
      expect(s.left, 0);
      expect(s.daily, 0);
    });

    test('nothing spent: daily is the whole plan spread over the days left', () {
      final s = _compute();
      expect(s.spent, 0);
      expect(s.left, 90000);
      expect(s.daily, 45000);
    });
  });

  group('bills included vs excluded (PRD §7.2)', () {
    final bills = [
      Bill(id: 'paid', name: 'Internet', amount: 4990, dueDate: DateTime(2026, 11, 1), paidAt: DateTime(2026, 11, 1)),
      Bill(id: 'old', name: 'Water', amount: 2000, dueDate: DateTime(2026, 10, 20), paidAt: DateTime(2026, 10, 20)),
      Bill(id: 'unpaid', name: 'Heating', amount: 11200, dueDate: DateTime(2026, 11, 30)),
    ];

    test('excluded: bills do not change the Home numbers', () {
      expect(_compute(bills: bills).spent, 0);
    });

    test('included: bills paid this month count as spent and as a Bills slice', () {
      final s = _compute(household: const Household(plan: 90000, billsIncluded: true, members: []), bills: bills);
      expect(s.spent, 4990);
      expect(s.breakdown.single.categories, [RaptorCategory.bills]);
    });
  });

  test('recent purchases: the latest five, newest first, from any month', () {
    final s = HomeSummary.compute(now: DemoData.now, household: DemoData.household, expenses: DemoData.expenses.reversed.toList(), bills: const []);
    expect(s.recent.map((e) => e.storeName), ['Pekara Pongo', 'Caffe Ilidža', 'Bingo', 'Restoran Kibe', 'Hifa']);
  });

  group('bills on Home', () {
    test('match Figma: overdue first, then by due date, then the latest paid bill', () {
      final s = HomeSummary.compute(now: DemoData.now, household: DemoData.household, expenses: const [], bills: DemoData.bills);
      expect([for (final b in s.bills) (b.bill.name, b.status, b.days)], [
        ('Utilities', RaptorBillStatus.overdue, 19),
        ('Electricity', RaptorBillStatus.comingUp, 1),
        ('Heating', RaptorBillStatus.comingUp, 1),
        ('Internet', RaptorBillStatus.paid, null),
      ]);
    });

    test('show at most three unpaid bills, and bills without a due date last', () {
      final s = _compute(bills: [
        const Bill(id: '1', name: 'No date', amount: 100),
        Bill(id: '2', name: 'Later', amount: 100, dueDate: DateTime(2026, 12, 15)),
        Bill(id: '3', name: 'Today', amount: 100, dueDate: DateTime(2026, 11, 29)),
        Bill(id: '4', name: 'Overdue', amount: 100, dueDate: DateTime(2026, 11, 28)),
      ]);
      expect([for (final b in s.bills) (b.bill.name, b.days)], [('Overdue', 1), ('Today', 0), ('Later', 16)]);
    });

    test('a bill paid last month is not shown', () {
      final s = _compute(bills: [Bill(id: '1', name: 'Water', amount: 100, paidAt: DateTime(2026, 10, 30))]);
      expect(s.bills, isEmpty);
    });
  });

  group('where your money went', () {
    test('matches Figma: four categories and the rest grouped', () {
      final s = HomeSummary.compute(now: DemoData.now, household: DemoData.household, expenses: DemoData.expenses, bills: const []);
      expect([for (final x in s.breakdown) x.categories], [
        [RaptorCategory.groceries],
        [RaptorCategory.eatingOut],
        [RaptorCategory.coffee],
        [RaptorCategory.transport],
        [RaptorCategory.home, RaptorCategory.other],
      ]);
      expect(s.breakdown.fold<int>(0, (t, x) => t + x.amount), s.spent);
      expect(RaptorCategoryBreakdown.percents([for (final x in s.breakdown) x.amount.toDouble()]), [50, 18, 10, 9, 13]);
    });

    test('up to five categories each keep their own slice', () {
      final s = _compute(expenses: [
        _expense(300, DateTime(2026, 11, 2), category: RaptorCategory.fun),
        _expense(200, DateTime(2026, 11, 3), category: RaptorCategory.kids),
      ]);
      expect([for (final x in s.breakdown) x.categories], [
        [RaptorCategory.fun],
        [RaptorCategory.kids],
      ]);
    });

    test('percentages always add up to 100', () {
      expect(RaptorCategoryBreakdown.percents([1, 1, 1]), [34, 33, 33]);
      expect(RaptorCategoryBreakdown.percents([0, 0]), [0, 0]);
    });
  });
}
