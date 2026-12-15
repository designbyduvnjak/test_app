import 'package:flutter_test/flutter_test.dart';
import 'package:raptor_ui/raptor_ui.dart';
import 'package:test_app/core/models.dart';
import 'package:test_app/features/home/home_format.dart';
import 'package:test_app/features/home/home_summary.dart';

void main() {
  final now = DateTime(2026, 11, 29, 15, 30);

  test('header date', () {
    expect(HomeFormat.headerDate(now), 'Sunday, 29 November');
    expect(HomeFormat.month(now), 'November');
  });

  test('expense time', () {
    expect(HomeFormat.expenseTime(DateTime(2026, 11, 29, 15, 1), now), 'Today, 15:01');
    expect(HomeFormat.expenseTime(DateTime(2026, 11, 28, 9, 5), now), 'Yesterday, 09:05');
    expect(HomeFormat.expenseTime(DateTime(2026, 11, 27, 18, 19), now), '27 Nov, 18:19');
    expect(HomeFormat.expenseTime(DateTime(2025, 12, 31, 8, 0), now), '31 Dec 2025, 08:00');
  });

  test('bill status', () {
    const bill = Bill(id: 'b', name: 'Heating', amount: 100);
    expect(HomeFormat.billStatus(const HomeBill(bill, RaptorBillStatus.overdue, 19)), 'Overdue · 19 days');
    expect(HomeFormat.billStatus(const HomeBill(bill, RaptorBillStatus.overdue, 1)), 'Overdue · 1 day');
    expect(HomeFormat.billStatus(const HomeBill(bill, RaptorBillStatus.comingUp, 0)), 'Due today');
    expect(HomeFormat.billStatus(const HomeBill(bill, RaptorBillStatus.comingUp, 1)), 'Due tomorrow');
    expect(HomeFormat.billStatus(const HomeBill(bill, RaptorBillStatus.comingUp, 6)), 'Due in 6 days');
    expect(HomeFormat.billStatus(const HomeBill(bill, RaptorBillStatus.comingUp, null)), 'No due date');
    final paid = Bill(id: 'p', name: 'Internet', amount: 100, paidAt: DateTime(2026, 11, 1, 9));
    expect(HomeFormat.billStatus(HomeBill(paid, RaptorBillStatus.paid, null)), 'Paid on 1 Nov');
  });

  test('slice labels', () {
    expect(HomeFormat.sliceLabel(const HomeSlice([RaptorCategory.groceries], 1)), 'Groceries');
    expect(HomeFormat.sliceLabel(const HomeSlice([RaptorCategory.home, RaptorCategory.other], 1)), 'Home and Other');
    expect(
      HomeFormat.sliceLabel(const HomeSlice([RaptorCategory.health, RaptorCategory.kids, RaptorCategory.fun], 1)),
      'Health, Kids and Fun',
    );
  });
}
