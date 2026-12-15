import 'package:flutter/widgets.dart' show StringCharacters;
import 'package:raptor_ui/raptor_ui.dart';

/// Money is stored in fening (1 KM = 100 fening), never as a double.
/// Convert to KM only to show it (PRD §7.3).
typedef Fening = int;

double toKm(Fening amount) => amount / 100;

enum PaymentMethod {
  cash('Cash'),
  card('Card');

  const PaymentMethod(this.label);
  final String label;
}

class Member {
  const Member({required this.id, required this.name});

  final String id;
  final String name;

  String get initial => name.isEmpty ? '?' : name.characters.first.toUpperCase();
}

class Household {
  const Household({required this.plan, required this.billsIncluded, required this.members});

  /// Monthly plan.
  final Fening plan;

  /// Paid bills count towards Spent so far (PRD §7.2).
  final bool billsIncluded;
  final List<Member> members;
}

class Expense {
  const Expense({
    required this.id,
    required this.storeName,
    required this.category,
    required this.amount,
    required this.method,
    required this.paidBy,
    required this.date,
    this.description,
  });

  final String id;
  final String storeName;
  final RaptorCategory category;
  final Fening amount;
  final PaymentMethod method;
  final Member paidBy;
  final DateTime date;

  /// What was bought, e.g. "Milk, bread, chicken". Optional (PRD ADD-5).
  final String? description;
}

class Bill {
  const Bill({required this.id, required this.name, required this.amount, this.dueDate, this.paidAt});

  final String id;
  final String name;
  final Fening amount;

  /// Optional when the bill is added (PRD ONB-3).
  final DateTime? dueDate;
  final DateTime? paidAt;

  bool get isPaid => paidAt != null;
}
