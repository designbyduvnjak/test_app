import 'package:material_ui/material_ui.dart';
import 'package:raptor_ui/raptor_ui.dart';

import 'core/demo_data.dart';
import 'features/home/home_screen.dart';
import 'features/home/home_summary.dart';

class RaptorApp extends StatelessWidget {
  const RaptorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Raptor',
      debugShowCheckedModeBanner: false,
      theme: RaptorTheme.light(),
      home: HomeScreen(
        // TODO(product): read from the local database and use DateTime.now()
        // once it exists (milestone 1). The demo date matches Figma.
        summary: HomeSummary.compute(
          now: DemoData.now,
          household: DemoData.household,
          expenses: DemoData.expenses,
          bills: DemoData.bills,
        ),
        profileInitial: DemoData.zejneba.initial,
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
        onAddManually: _notBuiltYet,
      ),
    );
  }
}

void _notBuiltYet() {}
