import 'package:material_ui/material_ui.dart';
import 'package:raptor_ui/raptor_ui.dart';

import 'catalog.dart';
import 'code.dart';
import 'demo.dart';

const _c = 'packages/raptor_ui/lib/src/components';

void _noop() {}

final feedbackEntries = <HubEntry>[
  HubEntry(
    id: 'toast',
    name: 'Toast',
    codeName: 'RaptorToast',
    sourcePaths: const ['$_c/toast.dart'],
    examples: [
      HubExample('With Undo', (_) => const RaptorToast(message: 'Item removed', actionLabel: 'Undo', onAction: _noop)),
      HubExample('Message only', (_) => const RaptorToast(message: 'Expense saved', icon: RaptorIcons.checkCircle)),
      HubExample('Light · extended', (_) => const RaptorToast(message: 'Bill marked paid', actionLabel: 'Undo', onAction: _noop, light: true), dark: true),
      HubExample(
        'Try it',
        (_) => Builder(
          builder: (context) => RaptorButton(
            label: 'Remove item',
            variant: RaptorButtonVariant.secondary,
            onPressed: () => showRaptorToast(context, message: 'Item removed', actionLabel: 'Undo', onAction: () {}, bottom: 40),
          ),
        ),
        note: 'Shows at the bottom for 4 s',
      ),
    ],
    playground: (context, k) {
      final message = k.text('Message', 'Item removed');
      final actionLabel = k.boolean('Action', initial: true) ? k.text('Action label', 'Undo') : null;
      final icon = k.boolean('Icon') ? RaptorIcons.checkCircle : null;
      final light = k.boolean('Light');
      k.code(CodeNode('RaptorToast', [
        P.str('message', message),
        P.str('actionLabel', actionLabel),
        P.cb('onAction', when: actionLabel != null),
        P.icon('icon', icon),
        P.flag('light', light),
      ]));
      return RaptorToast(message: message, actionLabel: actionLabel, onAction: _noop, icon: icon, light: light);
    },
  ),
  HubEntry(
    id: 'totals-notice',
    name: 'Totals notice',
    codeName: 'RaptorTotalsNotice',
    sourcePaths: const ['$_c/totals_notice.dart'],
    examples: [
      HubExample('Items less than paid', (_) => const RaptorTotalsNotice(itemsTotal: 22.10, amountPaid: 24.50, onUseItemsTotal: _noop), wide: true),
      HubExample('Items more than paid', (_) => const RaptorTotalsNotice(itemsTotal: 26, amountPaid: 24.50, onUseItemsTotal: _noop), wide: true),
    ],
    playground: (context, k) {
      final itemsTotal = k.number('Items total', 22.1, max: 100);
      final amountPaid = k.number('Amount paid', 24.5, max: 100);
      final fix = k.boolean('Fix action', initial: true);
      k.code(CodeNode('RaptorTotalsNotice', [
        P.number('itemsTotal', itemsTotal),
        P.number('amountPaid', amountPaid),
        P.cb('onUseItemsTotal', when: fix),
      ]));
      return RaptorTotalsNotice(itemsTotal: itemsTotal, amountPaid: amountPaid, onUseItemsTotal: fix ? _noop : null);
    },
  ),
  const HubEntry(id: 'alert', name: 'Alert', figma: false, status: HubStatus.planned),
  const HubEntry(id: 'badge', name: 'Badge & status', figma: false, status: HubStatus.planned),
  const HubEntry(id: 'tooltip', name: 'Tooltip', figma: false, status: HubStatus.planned),
  const HubEntry(id: 'loading', name: 'Loading & progress', figma: false, status: HubStatus.planned),
  HubEntry(
    id: 'sheet',
    name: 'Bottom sheet',
    codeName: 'RaptorSheet',
    sourcePaths: const ['$_c/sheet.dart'],
    examples: [
      HubExample(
        'Filters',
        (_) => const Phone(
          child: RaptorSheet(
            title: 'Filters',
            onClose: _noop,
            child: Wrap(spacing: 8, runSpacing: 8, children: [
              RaptorChip(label: 'Cash', variant: RaptorChipVariant.box, selected: true, onTap: _noop),
              RaptorChip(label: 'Card', variant: RaptorChipVariant.box, onTap: _noop),
              RaptorChip(label: 'Zejneba', variant: RaptorChipVariant.box, onTap: _noop),
              RaptorChip(label: 'Amer', variant: RaptorChipVariant.box, selected: true, onTap: _noop),
            ]),
          ),
        ),
        wide: true,
        dark: true,
      ),
      HubExample(
        'Try it',
        (_) => Builder(
          builder: (context) => RaptorButton(
            label: 'Open filters',
            variant: RaptorButtonVariant.secondary,
            onPressed: () => showRaptorSheet<void>(
              context,
              title: 'Filters',
              builder: (_) => const Padding(
                padding: EdgeInsets.only(bottom: 8),
                child: Wrap(spacing: 8, runSpacing: 8, children: [
                  RaptorChip(label: 'Cash', variant: RaptorChipVariant.box, onTap: _noop),
                  RaptorChip(label: 'Card', variant: RaptorChipVariant.box, onTap: _noop),
                ]),
              ),
            ),
          ),
        ),
      ),
    ],
    playground: (context, k) {
      final title = k.text('Title', 'Edit expense');
      k.code(CodeNode('RaptorSheet', [
        P.str('title', title),
        P.cb('onClose'),
        P.child(CodeNode('RaptorInput', [P.str('label', 'Store'), P.str('initialValue', 'Pekara Pongo', rn: 'defaultValue')])),
      ]));
      return Phone(child: RaptorSheet(title: title, onClose: _noop, child: const RaptorInput(label: 'Store', initialValue: 'Pekara Pongo')));
    },
  ),
  HubEntry(
    id: 'dialog',
    name: 'Dialog',
    codeName: 'RaptorConfirmSheet',
    sourcePaths: const ['$_c/dialog.dart'],
    examples: [
      HubExample(
        'Discard changes',
        (_) => const Phone(
          child: RaptorConfirmSheet(
            title: 'Discard changes?',
            message: 'You removed 1 item. If you close now, this change is lost.',
            confirmLabel: 'Discard changes',
            cancelLabel: 'Keep editing',
            onConfirm: _noop,
            onCancel: _noop,
          ),
        ),
        wide: true,
        dark: true,
      ),
      HubExample(
        'Delete expense',
        (_) => const Phone(
          child: RaptorConfirmSheet(
            title: 'Delete expense?',
            message: 'Pekara Pongo, 4.20 KM, will be removed for everyone in the household.',
            confirmLabel: 'Delete expense',
            cancelLabel: 'Cancel',
            destructive: true,
            onConfirm: _noop,
            onCancel: _noop,
          ),
        ),
        wide: true,
        dark: true,
        note: 'The only place for Destructive',
      ),
      HubExample(
        'Try it',
        (_) => Builder(
          builder: (context) => RaptorButton(
            label: 'Close editor',
            variant: RaptorButtonVariant.secondary,
            onPressed: () => showRaptorConfirm(
              context,
              title: 'Discard changes?',
              message: 'You removed 1 item. If you close now, this change is lost.',
              confirmLabel: 'Discard changes',
              cancelLabel: 'Keep editing',
            ),
          ),
        ),
      ),
    ],
    playground: (context, k) {
      final title = k.text('Title', 'Discard changes?');
      final message = k.text('Message', 'You removed 1 item. If you close now, this change is lost.');
      final confirmLabel = k.text('Confirm', 'Discard changes');
      final cancelLabel = k.text('Cancel', 'Keep editing');
      final destructive = k.boolean('Destructive');
      k.code(CodeNode('RaptorConfirmSheet', [
        P.str('title', title),
        P.str('message', message),
        P.str('confirmLabel', confirmLabel),
        P.str('cancelLabel', cancelLabel),
        P.flag('destructive', destructive),
        P.cb('onConfirm'),
        P.cb('onCancel'),
      ]));
      return Phone(
        child: RaptorConfirmSheet(
          title: title,
          message: message,
          confirmLabel: confirmLabel,
          cancelLabel: cancelLabel,
          destructive: destructive,
          onConfirm: _noop,
          onCancel: _noop,
        ),
      );
    },
  ),
];

final navigationEntries = <HubEntry>[
  HubEntry(
    id: 'bottom-nav',
    name: 'Bottom navigation',
    codeName: 'RaptorBottomNav',
    sourcePaths: const ['$_c/bottom_nav.dart'],
    examples: [
      HubExample(
        'Try it',
        (_) => SizedBox(
          width: 375,
          child: StateDemo<(RaptorTab, bool)>(
            (RaptorTab.home, false),
            (c, v, set) => RaptorBottomNav(current: v.$1, addOpen: v.$2, onTab: (t) => set((t, false)), onAdd: () => set((v.$1, !v.$2))),
          ),
        ),
        wide: true,
      ),
      HubExample(
        'Over content · bottom fade',
        (_) => SizedBox(
          width: 375,
          height: 170,
          child: Stack(children: [
            const Positioned.fill(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Column(children: [
                  RaptorExpenseRow(category: RaptorCategory.groceries, title: 'Bingo', person: 'Amer', method: 'Card', amount: 52.30, time: 'Yesterday, 19:12', showDivider: false),
                  RaptorExpenseRow(category: RaptorCategory.eatingOut, title: 'Restoran Kibe', person: 'Zejneba', method: 'Card', amount: 46, time: 'Yesterday, 13:30', showDivider: false),
                ]),
              ),
            ),
            const Positioned(left: 0, right: 0, bottom: 0, child: RaptorBottomFade()),
            Positioned(left: 0, right: 0, bottom: 0, child: RaptorBottomNav(current: RaptorTab.home, onTab: (_) {}, onAdd: _noop)),
          ]),
        ),
        wide: true,
        note: 'RaptorBottomFade · white gradient behind the nav',
      ),
    ],
    playground: (context, k) {
      final current = k.choice('Current tab', RaptorTab.values);
      final addOpen = k.boolean('Add menu open');
      final tab = CodeState('tab', dartType: 'RaptorTab', dart: P.enumRaw('RaptorTab', current), js: current.name);
      k.code(
        CodeNode('RaptorBottomNav', [
          P.value('current', tab),
          ...P.onChanged(tab, name: 'onTab'),
          P.cb('onAdd'),
          P.flag('addOpen', addOpen),
        ]),
        state: [tab],
      );
      return SizedBox(width: 375, child: RaptorBottomNav(current: current, addOpen: addOpen, onTab: (_) {}, onAdd: _noop));
    },
  ),
  HubEntry(
    id: 'top-bar',
    name: 'Top bar',
    codeName: 'RaptorTopBar',
    sourcePaths: const ['$_c/top_bar.dart'],
    examples: [
      HubExample('Home', (_) => const Phone(child: RaptorTopBar(subtitle: 'Your household', title: 'Sunday, 29 November', profileInitial: 'Z', onProfile: _noop, onNotifications: _noop)), wide: true),
      HubExample('Tab screen', (_) => const Phone(child: RaptorTopBar(subtitle: 'November 2026', title: 'Bills', profileInitial: 'Z', hasNotifications: true, onProfile: _noop, onNotifications: _noop)), wide: true),
      HubExample(
        'Flow',
        (_) => const Phone(
          child: RaptorFlowBar(
            title: 'Add new expense',
            onBack: _noop,
            action: RaptorButton(label: 'Today', icon: RaptorIcons.calendar, size: RaptorButtonSize.small, variant: RaptorButtonVariant.secondary, onPressed: _noop),
          ),
        ),
        wide: true,
        note: 'Back is bg/subtle',
      ),
      HubExample(
        'Section header',
        (_) => const Phone(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            RaptorSectionHeader(title: 'Recent purchases', onAction: _noop),
            RaptorSectionHeader(title: 'Bills'),
          ]),
        ),
        wide: true,
        note: 'RaptorSectionHeader · Ghost “See all ›” is optional',
      ),
    ],
    playground: (context, k) {
      if (k.choice('Type', ['Tab screen', 'Flow']) == 'Flow') {
        final title = k.text('Title', 'Add new expense');
        k.code(CodeNode('RaptorFlowBar', [P.str('title', title), P.cb('onBack')]));
        return Phone(child: RaptorFlowBar(title: title, onBack: _noop));
      }
      final subtitle = k.text('Context line', 'Your household');
      final title = k.text('Title', 'Sunday, 29 November');
      final hasNotifications = k.boolean('New notifications');
      k.code(CodeNode('RaptorTopBar', [
        P.str('subtitle', subtitle),
        P.str('title', title),
        P.str('profileInitial', 'Z'),
        P.flag('hasNotifications', hasNotifications),
        P.cb('onProfile'),
        P.cb('onNotifications'),
      ]));
      return Phone(
        child: RaptorTopBar(subtitle: subtitle, title: title, profileInitial: 'Z', hasNotifications: hasNotifications, onProfile: _noop, onNotifications: _noop),
      );
    },
  ),
  const HubEntry(id: 'tabs', name: 'Tabs', figma: false, status: HubStatus.planned),
  const HubEntry(id: 'sidebar', name: 'Sidebar · web', figma: false, status: HubStatus.planned),
  const HubEntry(id: 'stepper', name: 'Onboarding steps', figma: false, status: HubStatus.planned),
];
