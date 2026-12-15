import 'package:raptor_ui/raptor_ui.dart';

import 'models.dart';

/// Sample household until the local database exists (PRD milestone 1).
/// Matches the Figma Home screen on Sunday 29 November 2026: 826.12 KM spent
/// of a 900.00 KM plan.
abstract final class DemoData {
  static final now = DateTime(2026, 11, 29, 15, 30);

  static const zejneba = Member(id: 'm1', name: 'Zejneba');
  static const amer = Member(id: 'm2', name: 'Amer');

  static const household = Household(plan: 90000, billsIncluded: false, members: [zejneba, amer]);

  static final expenses = <Expense>[
    _e('Pekara Pongo', RaptorCategory.groceries, 420, PaymentMethod.cash, amer, DateTime(2026, 11, 29, 15, 1)),
    _e('Caffe Ilidža', RaptorCategory.coffee, 410, PaymentMethod.cash, zejneba, DateTime(2026, 11, 29, 11, 40)),
    _e('Bingo', RaptorCategory.groceries, 5230, PaymentMethod.card, amer, DateTime(2026, 11, 28, 19, 12)),
    _e('Restoran Kibe', RaptorCategory.eatingOut, 4600, PaymentMethod.card, zejneba, DateTime(2026, 11, 28, 13, 30)),
    _e('Hifa', RaptorCategory.transport, 2590, PaymentMethod.card, zejneba, DateTime(2026, 11, 27, 18, 19)),
    _e('Ministry of Ćejf', RaptorCategory.coffee, 1240, PaymentMethod.card, zejneba, DateTime(2026, 11, 26, 9, 5)),
    _e('Pekara Pongo', RaptorCategory.groceries, 360, PaymentMethod.cash, amer, DateTime(2026, 11, 25, 7, 50)),
    _e('Caffe Ilidža', RaptorCategory.coffee, 410, PaymentMethod.cash, zejneba, DateTime(2026, 11, 24, 10, 15)),
    _e('Konzum', RaptorCategory.groceries, 9640, PaymentMethod.card, amer, DateTime(2026, 11, 22, 18, 40)),
    _e('Ćevabdžinica Željo', RaptorCategory.eatingOut, 2450, PaymentMethod.cash, amer, DateTime(2026, 11, 21, 14, 0)),
    _e('Kafeterija', RaptorCategory.coffee, 850, PaymentMethod.cash, zejneba, DateTime(2026, 11, 20, 16, 30)),
    _e('Caffe Ilidža', RaptorCategory.coffee, 410, PaymentMethod.cash, zejneba, DateTime(2026, 11, 18, 10, 20)),
    _e('Ikea', RaptorCategory.home, 7000, PaymentMethod.card, zejneba, DateTime(2026, 11, 16, 12, 10)),
    _e('Amko', RaptorCategory.groceries, 6125, PaymentMethod.card, amer, DateTime(2026, 11, 15, 17, 45)),
    _e('Pizzeria Galija', RaptorCategory.eatingOut, 3820, PaymentMethod.card, zejneba, DateTime(2026, 11, 14, 20, 0)),
    _e('Hifa', RaptorCategory.transport, 3000, PaymentMethod.card, amer, DateTime(2026, 11, 13, 8, 30)),
    _e('Café Tito', RaptorCategory.coffee, 1860, PaymentMethod.cash, zejneba, DateTime(2026, 11, 12, 17, 0)),
    _e('BH Pošta', RaptorCategory.other, 3740, PaymentMethod.cash, amer, DateTime(2026, 11, 11, 11, 0)),
    _e('Kafeterija', RaptorCategory.coffee, 920, PaymentMethod.cash, zejneba, DateTime(2026, 11, 10, 9, 40)),
    _e('Taxi', RaptorCategory.transport, 1845, PaymentMethod.cash, zejneba, DateTime(2026, 11, 9, 23, 10)),
    _e('Bingo', RaptorCategory.groceries, 11891, PaymentMethod.card, amer, DateTime(2026, 11, 8, 18, 0)),
    _e('Klopa', RaptorCategory.eatingOut, 4000, PaymentMethod.card, zejneba, DateTime(2026, 11, 6, 19, 30)),
    _e('Ministry of Ćejf', RaptorCategory.coffee, 2161, PaymentMethod.card, zejneba, DateTime(2026, 11, 4, 10, 0)),
    _e('Mercator', RaptorCategory.groceries, 7640, PaymentMethod.card, amer, DateTime(2026, 11, 3, 18, 20)),
    // Last month: not counted on Home.
    _e('Bingo', RaptorCategory.groceries, 8420, PaymentMethod.card, amer, DateTime(2026, 10, 30, 18, 0)),
  ];

  static final bills = <Bill>[
    Bill(id: 'b1', name: 'Utilities', amount: 3820, dueDate: DateTime(2026, 11, 10)),
    Bill(id: 'b2', name: 'Electricity', amount: 9640, dueDate: DateTime(2026, 11, 30)),
    Bill(id: 'b3', name: 'Heating', amount: 11200, dueDate: DateTime(2026, 11, 30)),
    Bill(id: 'b4', name: 'Internet', amount: 4990, dueDate: DateTime(2026, 11, 1), paidAt: DateTime(2026, 11, 1, 9)),
  ];

  static Expense _e(String store, RaptorCategory category, Fening amount, PaymentMethod method, Member who, DateTime date) =>
      Expense(id: 'e${date.millisecondsSinceEpoch}', storeName: store, category: category, amount: amount, method: method, paidBy: who, date: date);
}
