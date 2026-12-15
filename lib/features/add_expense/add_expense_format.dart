import '../home/home_format.dart';

/// Text shown in Add expense. English only for now.
// TODO(product): Bosnian translations (PRD §3, milestone 8).
abstract final class AddExpenseFormat {
  /// The date button in the top bar: "Today", "Yesterday", "27 Nov",
  /// "27 Nov 2025".
  static String dateButton(DateTime date, DateTime now) => switch (_daysAgo(date, now)) {
        0 => 'Today',
        1 => 'Yesterday',
        _ => _dayMonth(date, now),
      };

  /// The Date row on the saved receipt: "Today, 3 Dec", "Yesterday, 2 Dec",
  /// "27 Nov", "27 Nov 2025".
  static String receiptDate(DateTime date, DateTime now) => switch (_daysAgo(date, now)) {
        0 => 'Today, ${_dayMonth(date, now)}',
        1 => 'Yesterday, ${_dayMonth(date, now)}',
        _ => _dayMonth(date, now),
      };

  static String _dayMonth(DateTime date, DateTime now) {
    final year = date.year == now.year ? '' : ' ${date.year}';
    return '${date.day} ${HomeFormat.shortMonth(date)}$year';
  }

  static int _daysAgo(DateTime date, DateTime now) =>
      DateTime.utc(now.year, now.month, now.day).difference(DateTime.utc(date.year, date.month, date.day)).inDays;
}
