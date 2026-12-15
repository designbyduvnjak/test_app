import 'package:raptor_ui/raptor_ui.dart';

import '../../core/models.dart';

/// Rules for Add expense (PRD §6.5). No widgets here, so they are easy to test.
abstract final class AddExpenseRules {
  /// Quick amounts under the Continue button, in KM (PRD ADD-1).
  static const quickAmounts = [5, 10, 20, 50];

  /// Keypad text to fening without floating point (PRD §7.3):
  /// "24.5" → 2450, "0." → 0, "" → 0.
  static Fening parseAmount(String text) {
    if (text.isEmpty) return 0;
    final parts = text.split('.');
    final whole = parts[0].isEmpty ? 0 : int.parse(parts[0]);
    final cents = parts.length < 2 ? 0 : int.parse('${parts[1]}00'.substring(0, 2));
    return whole * 100 + cents;
  }

  /// Continue stays disabled while the amount is 0 (PRD ADD-4).
  static bool canContinue(Fening amount) => amount > 0;

  /// Save stays disabled until a store name is entered (PRD ADD-5).
  static bool canSave(String storeName) => storeName.trim().isNotEmpty;

  /// Bills can be picked only when paid bills count towards spending.
  /// When they are left out, Home already treats bills on their own
  /// (PRD §7.2), so they don't belong among everyday purchases.
  static List<RaptorCategory> categories(Household household) => [
        for (final c in RaptorCategory.values)
          if (household.billsIncluded || c != RaptorCategory.bills) c,
      ];

  /// Paid with defaults to the method [user] used last; Cash before their
  /// first expense (PRD ADD-2).
  static PaymentMethod lastMethod(List<Expense> expenses, Member user) {
    Expense? last;
    for (final e in expenses) {
      if (e.paidBy.id == user.id && (last == null || e.date.isAfter(last.date))) last = e;
    }
    return last?.method ?? PaymentMethod.cash;
  }

  /// The expense to save. It takes the picked [day] at the time of [now],
  /// so it sorts with the rest of that day's purchases.
  static Expense build({
    required Fening amount,
    required PaymentMethod method,
    required Member paidBy,
    required DateTime day,
    required DateTime now,
    required String storeName,
    required String description,
    required RaptorCategory category,
    String? id,
  }) {
    final date = DateTime(day.year, day.month, day.day, now.hour, now.minute, now.second);
    final note = description.trim();
    return Expense(
      id: id ?? 'e${DateTime.now().microsecondsSinceEpoch}',
      storeName: storeName.trim(),
      category: category,
      amount: amount,
      method: method,
      paidBy: paidBy,
      date: date,
      description: note.isEmpty ? null : note,
    );
  }
}
