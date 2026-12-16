import 'package:material_ui/material_ui.dart';
import 'package:raptor_ui/raptor_ui.dart';

import 'core/demo_data.dart';
import 'core/models.dart';
import 'features/add_expense/add_expense_rules.dart';
import 'features/add_expense/add_expense_screen.dart';
import 'features/add_expense/saved_receipt.dart';
import 'features/home/home_screen.dart';
import 'features/home/home_summary.dart';

class RaptorApp extends StatefulWidget {
  const RaptorApp({super.key});

  @override
  State<RaptorApp> createState() => _RaptorAppState();
}

class _RaptorAppState extends State<RaptorApp> {
  // TODO(product): read from and save to the local database once it exists
  // (milestone 1). Until then new expenses last until the app closes.
  final List<Expense> _expenses = [...DemoData.expenses];

  /// The current user. The demo date matches Figma.
  static const Member _me = DemoData.zejneba;
  static final DateTime _now = DemoData.now;

  final GlobalKey<State<StatefulWidget>> _spentTarget = GlobalKey();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Raptor',
      debugShowCheckedModeBanner: false,
      theme: RaptorTheme.light(),
      home: Builder(
        builder: (context) => HomeScreen(
          summary: HomeSummary.compute(
            now: _now,
            household: DemoData.household,
            expenses: _expenses,
            bills: DemoData.bills,
          ),
          profileInitial: _me.initial,
          spentTarget: _spentTarget,
          // The screens these open are not built yet.
          onTab: (_) {},
          onProfile: _notBuiltYet,
          onNotifications: _notBuiltYet,
          onExpense: (_) {},
          onBill: (_) {},
          onSeeAllExpenses: _notBuiltYet,
          onSeeAllBills: _notBuiltYet,
          onSeeInsights: _notBuiltYet,
          onScanReceipt: _notBuiltYet,
          onAddManually: () => _addManually(context),
        ),
      ),
    );
  }

  /// Add expense steps 1 and 2, then the saved receipt over Home. The
  /// expense counts once the receipt has landed in Spent so far.
  Future<void> _addManually(BuildContext context) async {
    final expense = await Navigator.of(context).push(MaterialPageRoute<Expense>(
      builder: (context) => AddExpenseScreen(
        now: _now,
        members: DemoData.household.members,
        currentUser: _me,
        categories: AddExpenseRules.categories(DemoData.household),
        method: AddExpenseRules.lastMethod(_expenses, _me),
        onSave: (expense) => Navigator.of(context).pop(expense),
        onClose: () => Navigator.of(context).pop(),
      ),
    ));
    if (expense == null || !context.mounted) return;
    await showSavedReceipt(context, expense: expense, now: _now, target: _spentRect);
    if (!mounted) return;
    setState(() => _expenses.add(expense));
  }

  Rect? _spentRect() {
    final box = _spentTarget.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return null;
    return box.localToGlobal(Offset.zero) & box.size;
  }
}

void _notBuiltYet() {}
