import 'dart:math' as math;

import 'package:raptor_ui/raptor_ui.dart';

import '../../core/models.dart';

/// A bill as Home shows it.
class HomeBill {
  const HomeBill(this.bill, this.status, this.days);

  final Bill bill;

  /// overdue, comingUp or paid.
  final RaptorBillStatus status;

  /// Overdue: days since the due date. Coming up: days until it (0 = today).
  /// Null when the bill has no due date or is paid.
  final int? days;
}

/// One slice of "Where your money went".
class HomeSlice {
  const HomeSlice(this.categories, this.amount);

  /// One category, or the grouped rest.
  final List<RaptorCategory> categories;
  final Fening amount;
}

/// Everything Home shows, worked out from the household's data.
/// Calculations follow PRD §7.1 and §7.2.
class HomeSummary {
  HomeSummary._({
    required this.today,
    required this.plan,
    required this.spent,
    required this.daysToGo,
    required this.recent,
    required this.bills,
    required this.breakdown,
  });

  /// Latest purchases shown on Home.
  // TODO(product): Figma shows 5. Confirm the count.
  static const recentCount = 5;

  /// Unpaid bills shown before the latest paid one.
  // TODO(product): Figma shows 3 unpaid + 1 paid. Confirm the limit.
  static const unpaidBillCount = 3;

  /// Slices in "Where your money went"; the last one groups the rest.
  static const sliceCount = 5;

  factory HomeSummary.compute({
    required DateTime now,
    required Household household,
    required List<Expense> expenses,
    required List<Bill> bills,
  }) {
    final monthStart = DateTime(now.year, now.month);
    final nextMonth = DateTime(now.year, now.month + 1);
    bool inMonth(DateTime d) => !d.isBefore(monthStart) && d.isBefore(nextMonth);

    final monthExpenses = expenses.where((e) => inMonth(e.date)).toList();
    final paidBills = household.billsIncluded ? bills.where((b) => b.isPaid && inMonth(b.paidAt!)).toList() : const <Bill>[];
    final spent = monthExpenses.fold<Fening>(0, (s, e) => s + e.amount) + paidBills.fold<Fening>(0, (s, b) => s + b.amount);

    final daysInMonth = DateTime(now.year, now.month + 1, 0).day;

    final recent = [...expenses]..sort((a, b) => b.date.compareTo(a.date));

    return HomeSummary._(
      today: DateTime(now.year, now.month, now.day),
      plan: household.plan,
      spent: spent,
      daysToGo: daysInMonth - now.day + 1,
      recent: recent.take(recentCount).toList(),
      bills: _homeBills(bills, now, inMonth),
      breakdown: _breakdown([
        for (final e in monthExpenses) (e.category, e.amount),
        for (final b in paidBills) (RaptorCategory.bills, b.amount),
      ]),
    );
  }

  final DateTime today;
  final Fening plan;

  /// Expenses this month, plus paid bills when bills are included.
  final Fening spent;

  /// Days left in the month, today included.
  final int daysToGo;
  final List<Expense> recent;
  final List<HomeBill> bills;
  final List<HomeSlice> breakdown;

  bool get overPlan => spent > plan;

  /// Never below 0 on screen; the gauge turns red instead.
  Fening get left => math.max(plan - spent, 0);

  /// What can be spent per day to stay on plan.
  Fening get daily => (left / daysToGo).round();

  /// Unpaid bills first: overdue on top, then by due date, then bills with no
  /// due date. After them, the most recently paid bill this month.
  static List<HomeBill> _homeBills(List<Bill> bills, DateTime now, bool Function(DateTime) inMonth) {
    final today = DateTime.utc(now.year, now.month, now.day);
    int? daysFromToday(DateTime? d) => d == null ? null : DateTime.utc(d.year, d.month, d.day).difference(today).inDays;

    final unpaid = [
      for (final b in bills.where((b) => !b.isPaid))
        if (daysFromToday(b.dueDate) case final days?)
          days < 0 ? HomeBill(b, RaptorBillStatus.overdue, -days) : HomeBill(b, RaptorBillStatus.comingUp, days)
        else
          HomeBill(b, RaptorBillStatus.comingUp, null),
    ]..sort((a, b) {
        // Overdue first, then by due date (no date last), then by name.
        final rank = _rank(a).compareTo(_rank(b));
        if (rank != 0) return rank;
        final due = (a.bill.dueDate ?? DateTime(9999)).compareTo(b.bill.dueDate ?? DateTime(9999));
        return due != 0 ? due : a.bill.name.compareTo(b.bill.name);
      });

    final paid = bills.where((b) => b.isPaid && inMonth(b.paidAt!)).toList()..sort((a, b) => b.paidAt!.compareTo(a.paidAt!));

    return [
      ...unpaid.take(unpaidBillCount),
      if (paid.isNotEmpty) HomeBill(paid.first, RaptorBillStatus.paid, null),
    ];
  }

  static int _rank(HomeBill b) => switch (b.status) {
        RaptorBillStatus.overdue => 0,
        _ when b.bill.dueDate == null => 2,
        _ => 1,
      };

  /// Spending by category, largest first. The top four keep their own slice;
  /// the rest share the fifth.
  static List<HomeSlice> _breakdown(List<(RaptorCategory, Fening)> amounts) {
    final byCategory = <RaptorCategory, Fening>{};
    for (final (c, a) in amounts) {
      byCategory[c] = (byCategory[c] ?? 0) + a;
    }
    final ranked = byCategory.entries.where((e) => e.value > 0).toList()
      ..sort((a, b) {
        final byAmount = b.value.compareTo(a.value);
        return byAmount != 0 ? byAmount : a.key.index.compareTo(b.key.index);
      });
    if (ranked.length <= sliceCount) {
      return [for (final e in ranked) HomeSlice([e.key], e.value)];
    }
    final rest = ranked.skip(sliceCount - 1);
    return [
      for (final e in ranked.take(sliceCount - 1)) HomeSlice([e.key], e.value),
      HomeSlice([for (final e in rest) e.key], rest.fold<Fening>(0, (s, e) => s + e.value)),
    ];
  }
}
