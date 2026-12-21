import 'package:material_ui/material_ui.dart';
import 'package:raptor_ui/raptor_ui.dart';


/// Screens built only from raptor_ui components. This is where the Flows
/// section will grow: screens and how they connect.
class ScreensPage extends StatelessWidget {
  const ScreensPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Wrap(spacing: 32, runSpacing: 32, children: [
      PhoneFrame(label: 'Home', child: _Home()),
      PhoneFrame(label: 'Add new expense · step 1', child: _AddAmount()),
      PhoneFrame(label: 'Add new expense · step 2', child: _AddDetails()),
    ]);
  }
}

class PhoneFrame extends StatelessWidget {
  const PhoneFrame({super.key, required this.label, required this.child});
  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: RaptorText.subheadlineMedium),
      const SizedBox(height: 10),
      Container(
        width: 375,
        height: 780,
        decoration: BoxDecoration(
          color: RaptorColors.bgSurface,
          borderRadius: BorderRadius.circular(44),
          border: Border.all(color: RaptorColors.textPrimary, width: 8),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(children: [
          const _StatusBar(),
          Expanded(child: child),
        ]),
      ),
    ]);
  }
}

class _StatusBar extends StatelessWidget {
  const _StatusBar();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      padding: const EdgeInsets.fromLTRB(28, 0, 24, 0),
      child: Row(children: [
        const Text('9:41', style: RaptorText.subheadlineSemiBold),
        const Spacer(),
        Container(width: 17, height: 11, decoration: BoxDecoration(color: RaptorColors.textPrimary, borderRadius: BorderRadius.circular(4))),
      ]),
    );
  }
}

class _Home extends StatefulWidget {
  const _Home();

  @override
  State<_Home> createState() => _HomeState();
}

class _HomeState extends State<_Home> {
  RaptorTab _tab = RaptorTab.home;
  bool _addOpen = false;

  @override
  Widget build(BuildContext context) {
    return Stack(children: [
      ListView(padding: const EdgeInsets.fromLTRB(16, 0, 16, 120), children: const [
        RaptorTopBar(subtitle: 'Your household', title: 'Sunday, 29 November', profileInitial: 'Z'),
        SizedBox(height: 16),
        RaptorSpendingCard(month: 'November', spent: 826.12, plan: 900, daysLeft: 2),
        SizedBox(height: 24),
        Text('Latest', style: RaptorText.headline),
        SizedBox(height: 4),
        RaptorExpenseRow(category: RaptorCategory.groceries, title: 'Pekara Pongo', person: 'Amer', method: 'Cash', amount: 4.20, time: 'Today, 15:01', showDivider: false),
        RaptorExpenseRow(category: RaptorCategory.coffee, title: 'Caffe Ilidža', person: 'Zejneba', method: 'Cash', amount: 4.10, time: 'Today, 09:12'),
        RaptorExpenseRow(category: RaptorCategory.transport, title: 'Hifa', person: 'Zejneba', method: 'Card', amount: 25.90, time: 'Yesterday, 18:40'),
      ]),
      if (_addOpen) Positioned.fill(child: GestureDetector(onTap: () => setState(() => _addOpen = false), child: const ColoredBox(color: RaptorColors.scrim))),
      if (_addOpen)
        Positioned(
          left: 16,
          right: 16,
          bottom: 96,
          child: RaptorAddMenu(items: [
            RaptorAddMenuItem(icon: RaptorIcons.camera, title: 'Scan receipt', help: 'Raptor reads the items for you', onTap: () => setState(() => _addOpen = false)),
            RaptorAddMenuItem(icon: RaptorIcons.pen, title: 'Add manually', help: 'Type the amount and store', onTap: () => setState(() => _addOpen = false)),
          ]),
        ),
      Positioned(
        left: 0,
        right: 0,
        bottom: 0,
        child: RaptorBottomNav(current: _tab, addOpen: _addOpen, onTab: (t) => setState(() => _tab = t), onAdd: () => setState(() => _addOpen = !_addOpen)),
      ),
    ]);
  }
}

class _AddAmount extends StatefulWidget {
  const _AddAmount();

  @override
  State<_AddAmount> createState() => _AddAmountState();
}

class _AddAmountState extends State<_AddAmount> {
  final _amount = RaptorAmountController();
  String _method = 'cash', _who = 'z';

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: ValueListenableBuilder(
        valueListenable: _amount,
        builder: (context, value, _) => Column(children: [
          const RaptorFlowBar(title: 'Add new expense', onBack: _noop),
          const Spacer(),
          RaptorAmountDisplay(value: value),
          const SizedBox(height: 20),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            RaptorSegmentedControl(pill: true, segments: const {'cash': 'Cash', 'card': 'Card'}, value: _method, onChanged: (v) => setState(() => _method = v)),
            const SizedBox(width: 8),
            RaptorSegmentedControl(pill: true, segments: const {'z': 'Zejneba', 'a': 'Amer'}, value: _who, onChanged: (v) => setState(() => _who = v)),
          ]),
          const Spacer(),
          Row(children: [
            for (final (i, q) in [5, 10, 20, 50].indexed) ...[
              if (i > 0) const SizedBox(width: 8),
              Expanded(child: RaptorChip(label: '$q KM', variant: RaptorChipVariant.box, size: RaptorChipSize.large, onTap: () => _amount.set(q))),
            ],
          ]),
          const SizedBox(height: 12),
          RaptorKeypad(onKey: _amount.press),
          const SizedBox(height: 12),
          RaptorButton(label: 'Continue', fullWidth: true, onPressed: value.isEmpty ? null : _noop),
        ]),
      ),
    );
  }
}

class _AddDetails extends StatefulWidget {
  const _AddDetails();

  @override
  State<_AddDetails> createState() => _AddDetailsState();
}

class _AddDetailsState extends State<_AddDetails> {
  RaptorCategory _cat = RaptorCategory.groceries;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const RaptorFlowBar(
          title: 'Add new expense',
          onBack: _noop,
          action: RaptorButton(label: 'Today', icon: RaptorIcons.calendar, size: RaptorButtonSize.small, variant: RaptorButtonVariant.secondary, onPressed: _noop),
        ),
        const SizedBox(height: 8),
        const Center(child: RaptorMoney(24.50, size: RaptorMoneySize.medium)),
        const SizedBox(height: 24),
        const RaptorInput(label: 'Store', placeholder: 'e.g. Bingo'),
        const SizedBox(height: 20),
        Text('Category', style: RaptorText.footnote.copyWith(color: RaptorColors.textSecondary)),
        const SizedBox(height: 8),
        RaptorCategoryPicker(value: _cat, onChanged: (c) => setState(() => _cat = c)),
        const Spacer(),
        const RaptorButton(label: 'Save expense', fullWidth: true, onPressed: _noop),
      ]),
    );
  }
}

void _noop() {}
