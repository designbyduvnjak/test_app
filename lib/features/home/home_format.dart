import 'package:raptor_ui/raptor_ui.dart';

import 'home_summary.dart';

/// Text shown on Home. English only for now.
// TODO(product): Bosnian translations (PRD §3, milestone 8).
abstract final class HomeFormat {
  static const _months = [
    'January', 'February', 'March', 'April', 'May', 'June', //
    'July', 'August', 'September', 'October', 'November', 'December',
  ];
  static const _weekdays = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];

  /// "November"
  static String month(DateTime d) => _months[d.month - 1];

  /// "Nov"
  static String shortMonth(DateTime d) => _months[d.month - 1].substring(0, 3);

  /// "Sunday, 29 November"
  static String headerDate(DateTime d) => '${_weekdays[d.weekday - 1]}, ${d.day} ${month(d)}';

  /// "Today, 15:01", "Yesterday, 19:12", "27 Nov, 18:19", "27 Nov 2025, 18:19"
  static String expenseTime(DateTime date, DateTime now) {
    final time = '${_two(date.hour)}:${_two(date.minute)}';
    final days = DateTime.utc(now.year, now.month, now.day).difference(DateTime.utc(date.year, date.month, date.day)).inDays;
    if (days == 0) return 'Today, $time';
    if (days == 1) return 'Yesterday, $time';
    final year = date.year == now.year ? '' : ' ${date.year}';
    return '${date.day} ${shortMonth(date)}$year, $time';
  }

  /// "Overdue · 19 days", "Due tomorrow", "Paid on 1 Nov"
  static String billStatus(HomeBill b) {
    final days = b.days;
    return switch (b.status) {
      RaptorBillStatus.paid => 'Paid on ${b.bill.paidAt!.day} ${shortMonth(b.bill.paidAt!)}',
      RaptorBillStatus.overdue => 'Overdue · ${_days(days!)}',
      _ when days == null => 'No due date',
      _ when days == 0 => 'Due today',
      _ when days == 1 => 'Due tomorrow',
      _ => 'Due in ${_days(days)}',
    };
  }

  /// "Groceries", or the grouped rest: "Home and Other", "Health, Kids and Fun".
  // TODO(product): Figma shows "Home and Other". Confirm the label when the
  // rest holds three or more categories.
  static String sliceLabel(HomeSlice s) {
    final names = [for (final c in s.categories) c.label];
    if (names.length == 1) return names.first;
    return '${names.take(names.length - 1).join(', ')} and ${names.last}';
  }

  static String _days(int n) => n == 1 ? '1 day' : '$n days';
  static String _two(int n) => n.toString().padLeft(2, '0');
}
