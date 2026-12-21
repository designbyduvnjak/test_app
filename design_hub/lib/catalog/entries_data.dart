import 'package:material_ui/material_ui.dart';
import 'package:raptor_ui/raptor_ui.dart';

import 'catalog.dart';
import 'code.dart';
import 'demo.dart';

const _c = 'packages/raptor_ui/lib/src/components';

void _noop() {}

const _week = [
  RaptorChartBar(label: 'Mo', value: 92, spokenLabel: 'Monday'),
  RaptorChartBar(label: 'Tu', value: 5, spokenLabel: 'Tuesday'),
  RaptorChartBar(label: 'We', value: 11, spokenLabel: 'Wednesday'),
  RaptorChartBar(label: 'Th', value: 76, spokenLabel: 'Thursday'),
  RaptorChartBar(label: 'Fr', value: 20, spokenLabel: 'Friday'),
  RaptorChartBar(label: 'Sa', value: 3, spokenLabel: 'Saturday'),
  RaptorChartBar(label: 'Su', value: 8, spokenLabel: 'Sunday'),
];
const _month = [
  RaptorChartBar(label: 'W1', value: 61, spokenLabel: 'Week 1'),
  RaptorChartBar(label: 'W2', value: 48, spokenLabel: 'Week 2'),
  RaptorChartBar(label: 'W3', value: 77, spokenLabel: 'Week 3'),
  RaptorChartBar(label: 'W4', value: 33, spokenLabel: 'Week 4'),
];

RaptorAvatarTone _tone(String name) => name == 'Zejneba' ? RaptorAvatarTone.ink : RaptorAvatarTone.sky;

final dataEntries = <HubEntry>[
  HubEntry(
    id: 'expense-row',
    name: 'Expense row',
    codeName: 'RaptorExpenseRow',
    sourcePaths: const ['$_c/expense_row.dart'],
    examples: [
      HubExample(
        'Expenses tab · grouped by day',
        (_) => const Phone(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            RaptorDateHeader('Today', first: true),
            RaptorExpenseRow(category: RaptorCategory.groceries, title: 'Pekara Pongo', person: 'Amer', method: 'Cash', amount: 4.20, showDivider: false, onTap: _noop),
            RaptorExpenseRow(category: RaptorCategory.coffee, title: 'Caffe Ilidža', person: 'Zejneba', method: 'Cash', amount: 4.10, onTap: _noop),
            RaptorDateHeader('27 November 2026'),
            RaptorExpenseRow(category: RaptorCategory.transport, title: 'Hifa', person: 'Zejneba', method: 'Card', amount: 25.90, showDivider: false, onTap: _noop),
          ]),
        ),
        wide: true,
      ),
      HubExample('Home · with time', (_) => const Phone(child: RaptorExpenseRow(category: RaptorCategory.groceries, title: 'Pekara Pongo', person: 'Amer', method: 'Cash', amount: 4.20, time: 'Today, 15:01', showDivider: false, onTap: _noop)), wide: true),
      HubExample('Selected · extended', (_) => const Phone(child: RaptorExpenseRow(category: RaptorCategory.groceries, title: 'Pekara Pongo', person: 'Amer', method: 'Cash', amount: 4.20, selected: true, showDivider: false, onTap: _noop)), wide: true, note: 'Bulk edit on web'),
    ],
    playground: (context, k) {
      final category = k.choice('Category', RaptorCategory.values, name: (c) => c.label);
      final title = k.text('Store', 'Pekara Pongo');
      final person = k.choice('Person', Sample.people);
      final method = k.choice('Method', Sample.methods);
      final amount = k.number('Amount', 4.2, max: 500);
      final time = k.boolean('Show time (Home)') ? 'Today, 15:01' : null;
      final selected = k.boolean('Selected');
      k.code(CodeNode('RaptorExpenseRow', [
        P.en('category', 'RaptorCategory', category),
        P.str('title', title),
        P.str('person', person),
        P.str('method', method),
        P.number('amount', amount),
        P.str('time', time),
        P.flag('selected', selected),
        P.flag('showDivider', false, def: true),
        P.cb('onTap'),
      ]));
      return Phone(
        child: RaptorExpenseRow(
          category: category,
          title: title,
          person: person,
          method: method,
          amount: amount,
          time: time,
          selected: selected,
          showDivider: false,
          onTap: _noop,
        ),
      );
    },
  ),
  HubEntry(
    id: 'tag',
    name: 'Tag',
    codeName: 'RaptorTag',
    sourcePaths: const ['$_c/tag.dart'],
    examples: [
      HubExample('Category', (_) => const RaptorTag(label: 'Groceries', leading: RaptorCategoryGlyph(RaptorCategory.groceries, size: 16))),
      HubExample('Who paid', (_) => const RaptorTag(label: 'Amer', leading: RaptorAvatar(name: 'Amer', tone: RaptorAvatarTone.sky, size: RaptorAvatarSize.small))),
      HubExample('Payment method', (_) => const RaptorTag(label: 'Cash', leading: RaptorIcon(RaptorIcons.cash, size: 16))),
    ],
    playground: (context, k) {
      final lead = k.choice('Leading', ['none', 'category', 'avatar', 'icon']);
      final label = k.text('Label', 'Groceries');
      k.code(CodeNode('RaptorTag', [
        P.str('label', label),
        P.node('leading', switch (lead) {
          'category' => CodeNode('RaptorCategoryGlyph', [P.positional(P.en('category', 'RaptorCategory', RaptorCategory.groceries)), P.number('size', 16)]),
          'avatar' => CodeNode('RaptorAvatar', [
              P.str('name', 'Amer'),
              P.en('tone', 'RaptorAvatarTone', RaptorAvatarTone.sky),
              P.en('size', 'RaptorAvatarSize', RaptorAvatarSize.small),
            ]),
          'icon' => CodeNode('RaptorIcon', [P.positional(P.icon('icon', RaptorIcons.card, rn: 'name')), P.number('size', 16)]),
          _ => null,
        }),
      ]));
      return RaptorTag(
        label: label,
        leading: switch (lead) {
          'category' => const RaptorCategoryGlyph(RaptorCategory.groceries, size: 16),
          'avatar' => const RaptorAvatar(name: 'Amer', tone: RaptorAvatarTone.sky, size: RaptorAvatarSize.small),
          'icon' => const RaptorIcon(RaptorIcons.card, size: 16),
          _ => null,
        },
      );
    },
  ),
  const HubEntry(id: 'table', name: 'Transactions table', figma: false, status: HubStatus.planned),
  HubEntry(
    id: 'summary',
    name: 'Spending summary',
    codeName: 'RaptorSpendingCard',
    sourcePaths: const ['$_c/spending_summary.dart', '$_c/money.dart'],
    examples: [
      HubExample('Home · Spending card', (_) => const RaptorSpendingCard(month: 'November', spent: 826.12, plan: 900, daysLeft: 2)),
      HubExample('Over plan · extended', (_) => const RaptorSpendingCard(month: 'November', spent: 948.40, plan: 900, daysLeft: 2), note: 'Gauge turns red'),
      HubExample('Hidden amounts · extended', (_) => const RaptorSpendingCard(month: 'November', spent: 826.12, plan: 900, daysLeft: 2, hidden: true), note: 'Privacy mode'),
      HubExample('Bills', (_) => const RaptorBillsSummary(month: 'November', paid: 84.90, total: 345.49, paidCount: 2, billCount: 6), note: 'bg/subtle card with progress'),
      HubExample('Insights', (_) => const RaptorInsightsSummary(month: 'November', previousMonth: 'October', amount: 826.12, changePercent: -8), note: 'Change vs last month'),
    ],
    playground: (context, k) {
      final spent = k.number('Spent', 826.12, max: 1200);
      final plan = k.number('Plan', 900, min: 100, max: 1500);
      final daysLeft = k.number('Days left', 2, max: 30, divisions: 30).round();
      final hidden = k.boolean('Hide amounts');
      k.code(CodeNode('RaptorSpendingCard', [
        P.str('month', 'November'),
        P.number('spent', spent),
        P.number('plan', plan),
        P.number('daysLeft', daysLeft),
        P.flag('hidden', hidden),
      ]));
      return RaptorSpendingCard(month: 'November', spent: spent, plan: plan, daysLeft: daysLeft, hidden: hidden);
    },
  ),
  HubEntry(
    id: 'bill-card',
    name: 'Bill row',
    codeName: 'RaptorBillRow',
    sourcePaths: const ['$_c/bill_row.dart'],
    examples: [
      HubExample(
        'Bills screen',
        (_) => const Phone(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            RaptorBillsSummary(month: 'November', paid: 84.90, total: 345.49, paidCount: 2, billCount: 6),
            SizedBox(height: 24),
            RaptorBillsSection(
              title: 'Overdue',
              description: 'Not paid yet. If a bill stays unpaid at the end of the month, it moves to next month.',
              children: [RaptorBillRow(name: 'Utilities', amount: 38.20, dueText: 'Overdue since 10 Nov', status: RaptorBillStatus.overdue, showDivider: false, onMarkPaid: _noop)],
            ),
            SizedBox(height: 24),
            RaptorBillsSection(title: 'Coming up', children: [
              RaptorBillRow(name: 'Electricity', amount: 96.40, dueText: 'Due in 1 day', status: RaptorBillStatus.recurring, showDivider: false, onMarkPaid: _noop),
              RaptorBillRow(name: 'Heating', amount: 112, dueText: 'Due in 1 day', onMarkPaid: _noop),
            ]),
          ]),
        ),
        wide: true,
      ),
      HubExample('Paid · extended', (_) => const Phone(child: RaptorBillRow(name: 'Internet', amount: 49, dueText: 'Paid 2 Nov', status: RaptorBillStatus.paid, showDivider: false)), wide: true),
      HubExample(
        'Home · due dates',
        (_) => Phone(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            RaptorBillDueRow(name: 'Utilities', amount: 38.20, statusText: 'Overdue · 19 days', dueDate: DateTime(2026, 11, 10), status: RaptorBillStatus.overdue, onTap: _noop),
            RaptorBillDueRow(name: 'Electricity', amount: 96.40, statusText: 'Due tomorrow', dueDate: DateTime(2026, 11, 30), onTap: _noop),
            const SizedBox(height: 8, child: Center(child: RaptorDashedLine())),
            RaptorBillDueRow(name: 'Internet', amount: 49.90, statusText: 'Paid on 1 Nov', dueDate: DateTime(2026, 11, 1), status: RaptorBillStatus.paid, onTap: _noop),
          ]),
        ),
        wide: true,
        note: 'RaptorBillDueRow · unpaid first, then the latest paid',
      ),
    ],
    playground: (context, k) {
      final name = k.text('Name', 'Electricity');
      final amount = k.number('Amount', 96.4, max: 500);
      final dueText = k.text('Due text', 'Due in 1 day');
      final status = k.choice('Status', RaptorBillStatus.values);
      k.code(CodeNode('RaptorBillRow', [
        P.str('name', name),
        P.number('amount', amount),
        P.str('dueText', dueText),
        P.en('status', 'RaptorBillStatus', status, def: RaptorBillStatus.comingUp),
        P.flag('showDivider', false, def: true),
        P.cb('onMarkPaid'),
      ]));
      return Phone(child: RaptorBillRow(name: name, amount: amount, dueText: dueText, status: status, showDivider: false, onMarkPaid: _noop));
    },
  ),
  HubEntry(
    id: 'stats',
    name: 'Stat tiles',
    codeName: 'RaptorStatTile',
    sourcePaths: const ['$_c/stat_tile.dart'],
    examples: [
      HubExample(
        'Under the Insights chart',
        (_) => const Phone(
          child: Row(children: [
            Expanded(child: RaptorStatTile(label: 'Average per day', amount: 33.79, caption: 'last 7 days')),
            SizedBox(width: 8),
            Expanded(child: RaptorStatTile(label: 'Busiest day', amount: 98.02, caption: 'Monday, 23 November')),
          ]),
        ),
        wide: true,
      ),
    ],
    playground: (context, k) {
      final label = k.text('Label', 'Average per day');
      final amount = k.number('Amount', 33.79, max: 500);
      final caption = k.boolean('Caption', initial: true) ? 'last 7 days' : null;
      k.code(CodeNode('RaptorStatTile', [P.str('label', label), P.number('amount', amount), P.str('caption', caption)]));
      return SizedBox(width: 175, child: RaptorStatTile(label: label, amount: amount, caption: caption));
    },
  ),
  const HubEntry(id: 'budget', name: 'Budget progress', figma: false, status: HubStatus.planned),
  HubEntry(
    id: 'chart',
    name: 'Spending chart',
    codeName: 'RaptorSpendingChart',
    sourcePaths: const ['$_c/spending_chart.dart'],
    examples: [
      HubExample('Last 7 days', (_) => const Phone(child: RaptorSpendingChart(bars: _week, selectedIndex: 6)), wide: true, note: 'Today in blue'),
      HubExample(
        'Home · where your money went',
        (_) => const Phone(
          child: RaptorCategoryBreakdown(slices: [
            RaptorBreakdownSlice(label: 'Groceries', amount: 413.06),
            RaptorBreakdownSlice(label: 'Eating out', amount: 148.70),
            RaptorBreakdownSlice(label: 'Coffee out', amount: 82.61),
            RaptorBreakdownSlice(label: 'Transport', amount: 74.35),
            RaptorBreakdownSlice(label: 'Home and Other', amount: 107.40),
          ]),
        ),
        wide: true,
        note: 'RaptorCategoryBreakdown · colours follow rank',
      ),
      HubExample(
        'Try it · period and selection',
        (_) => Phone(
          child: StateDemo<(String, int)>(('week', 6), (c, v, set) {
            final bars = v.$1 == 'week' ? _week : _month;
            return Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
              RaptorSegmentedControl(segments: const {'week': 'Last 7 days', 'month': 'This month'}, value: v.$1, onChanged: (p) => set((p, (p == 'week' ? _week : _month).length - 1))),
              const SizedBox(height: 24),
              RaptorSpendingChart(bars: bars, selectedIndex: v.$2, onSelect: (i) => set((v.$1, i))),
            ]);
          }),
        ),
        wide: true,
      ),
    ],
    playground: (context, k) {
      final bars = k.choice('Period', ['Last 7 days', 'This month']) == 'Last 7 days' ? _week : _month;
      final selectedIndex = k.number('Selected bar', 3, max: 6, divisions: 6).round().clamp(0, bars.length - 1);
      final showAverage = k.boolean('Average line', initial: true);
      final barsVar = CodeVar('bars', [
        for (final b in bars) CodeNode('RaptorChartBar', data: true, [P.str('label', b.label), P.number('value', b.value), P.str('spokenLabel', b.spokenLabel)]),
      ]);
      k.code(
        CodeNode('RaptorSpendingChart', [
          P.ref('bars', barsVar),
          P.number('selectedIndex', selectedIndex),
          P.flag('showAverage', showAverage, def: true),
        ]),
        vars: [barsVar],
      );
      return Phone(child: RaptorSpendingChart(bars: bars, selectedIndex: selectedIndex, showAverage: showAverage));
    },
  ),
  HubEntry(
    id: 'members',
    name: 'Avatar',
    codeName: 'RaptorAvatar',
    sourcePaths: const ['$_c/avatar.dart'],
    examples: [
      HubExample('Zejneba · 36', (_) => const RaptorAvatar(name: 'Zejneba', tone: RaptorAvatarTone.ink)),
      HubExample('Amer · 36', (_) => const RaptorAvatar(name: 'Amer', tone: RaptorAvatarTone.sky)),
      HubExample('Inline · 24', (_) => const Row(mainAxisSize: MainAxisSize.min, children: [
            RaptorAvatar(name: 'Zejneba', tone: RaptorAvatarTone.ink, size: RaptorAvatarSize.small),
            SizedBox(width: 8),
            RaptorAvatar(name: 'Amer', tone: RaptorAvatarTone.sky, size: RaptorAvatarSize.small),
          ])),
      HubExample('Profile · 56 · extended', (_) => const RaptorAvatar(name: 'Zejneba', tone: RaptorAvatarTone.ink, size: RaptorAvatarSize.large)),
      HubExample('Current user ring', (_) => const RaptorAvatar(name: 'Zejneba', tone: RaptorAvatarTone.ink, ring: true)),
      HubExample('Invited', (_) => const RaptorAvatar(name: 'Lejla', pending: true), note: 'Not joined yet'),
    ],
    playground: (context, k) {
      final name = k.text('Name', 'Zejneba');
      final tone = k.choice('Tone', RaptorAvatarTone.values, initial: _tone(name));
      final size = k.choice('Size', RaptorAvatarSize.values, initial: RaptorAvatarSize.medium);
      final ring = k.boolean('Ring');
      final pending = k.boolean('Invited');
      k.code(CodeNode('RaptorAvatar', [
        P.str('name', name),
        P.en('tone', 'RaptorAvatarTone', tone, def: RaptorAvatarTone.grey),
        P.en('size', 'RaptorAvatarSize', size, def: RaptorAvatarSize.medium),
        P.flag('ring', ring),
        P.flag('pending', pending),
      ]));
      return RaptorAvatar(name: name, tone: tone, size: size, ring: ring, pending: pending);
    },
  ),
  const HubEntry(id: 'empty', name: 'Empty states', figma: false, status: HubStatus.planned),
];
