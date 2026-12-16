import 'package:material_ui/material_ui.dart';
import 'package:raptor_ui/raptor_ui.dart';

import 'catalog.dart';
import 'code.dart';
import 'demo.dart';

const _c = 'packages/raptor_ui/lib/src/components';

void _noop() {}

/// Icon button choices, with the label a screen reader says.
const List<(RaptorIconData, String)> _iconButtonIcons = [
  (RaptorIcons.bell, 'Notifications'),
  (RaptorIcons.chevronLeft, 'Back'),
  (RaptorIcons.x, 'Close'),
  (RaptorIcons.pen, 'Edit'),
  (RaptorIcons.more, 'More options'),
];

final actionEntries = <HubEntry>[
  HubEntry(
    id: 'button',
    name: 'Button',
    codeName: 'RaptorButton',
    sourcePaths: const ['$_c/button.dart'],
    examples: [
      HubExample('Primary', (_) => const RaptorButton(label: 'Save expense', onPressed: _noop)),
      HubExample('Secondary', (_) => const RaptorButton(label: 'Keep editing', variant: RaptorButtonVariant.secondary, onPressed: _noop)),
      HubExample('Ghost', (_) => const RaptorButton(label: 'See all', variant: RaptorButtonVariant.ghost, trailingIcon: RaptorIcons.chevronRight, onPressed: _noop)),
      HubExample('Destructive', (_) => const RaptorButton(label: 'Delete expense', variant: RaptorButtonVariant.destructive, onPressed: _noop), note: 'Only for deleting an expense'),
      HubExample('Sky', (_) => const RaptorButton(label: 'Scan receipt', variant: RaptorButtonVariant.sky, icon: RaptorIcons.camera, onPressed: _noop), note: 'On dark surfaces'),
      HubExample('Small', (_) => const RaptorButton(label: 'Mark paid', size: RaptorButtonSize.small, onPressed: _noop), note: '32 high, 44 hit area'),
      HubExample('With icon', (_) => const RaptorButton(label: 'Add expense', icon: RaptorIcons.plus, onPressed: _noop)),
      HubExample('Loading', (_) => const RaptorButton(label: 'Save expense', loading: true, onPressed: _noop), note: 'Width stays the same'),
      HubExample('Disabled', (_) => const RaptorButton(label: 'Save expense', onPressed: null)),
      HubExample('Full width', (_) => const Phone(child: RaptorButton(label: 'Continue', fullWidth: true, onPressed: _noop)), wide: true),
    ],
    playground: (context, k) {
      final disabled = k.boolean('Disabled');
      final label = k.text('Label', 'Save expense');
      final variant = k.choice('Variant', RaptorButtonVariant.values);
      final size = k.choice('Size', RaptorButtonSize.values);
      final icon = k.boolean('Leading icon') ? RaptorIcons.plus : null;
      final trailingIcon = k.boolean('Trailing icon') ? RaptorIcons.chevronRight : null;
      final loading = k.boolean('Loading');
      final fullWidth = k.boolean('Full width');
      k.code(CodeNode('RaptorButton', [
        P.str('label', label),
        P.en('variant', 'RaptorButtonVariant', variant, def: RaptorButtonVariant.primary),
        P.en('size', 'RaptorButtonSize', size, def: RaptorButtonSize.large),
        P.icon('icon', icon),
        P.icon('trailingIcon', trailingIcon),
        P.flag('loading', loading),
        P.flag('fullWidth', fullWidth),
        ...P.press('onPressed', disabled: disabled),
      ]));
      return RaptorButton(
        label: label,
        variant: variant,
        size: size,
        icon: icon,
        trailingIcon: trailingIcon,
        loading: loading,
        fullWidth: fullWidth,
        onPressed: disabled ? null : _noop,
      );
    },
  ),
  HubEntry(
    id: 'icon-button',
    name: 'Icon button',
    codeName: 'RaptorIconButton',
    sourcePaths: const ['$_c/icon_button.dart'],
    examples: [
      HubExample('Outline · profile', (_) => const RaptorIconButton(semanticLabel: 'Profile', initial: 'Z', onPressed: _noop)),
      HubExample('Outline · notifications', (_) => const RaptorIconButton(semanticLabel: 'Notifications', icon: RaptorIcons.bell, badge: true, onPressed: _noop), note: 'Badge is extended'),
      HubExample('Soft · back', (_) => const RaptorIconButton(semanticLabel: 'Back', icon: RaptorIcons.chevronLeft, variant: RaptorIconButtonVariant.soft, onPressed: _noop)),
      HubExample('Ghost · close', (_) => const RaptorIconButton(semanticLabel: 'Close', icon: RaptorIcons.x, variant: RaptorIconButtonVariant.ghost, size: RaptorIconButtonSize.sheet, onPressed: _noop)),
      HubExample('Ink', (_) => const RaptorIconButton(semanticLabel: 'Edit', icon: RaptorIcons.pen, variant: RaptorIconButtonVariant.ink, onPressed: _noop)),
      HubExample('Disabled', (_) => const RaptorIconButton(semanticLabel: 'Notifications', icon: RaptorIcons.bell, onPressed: null)),
    ],
    playground: (context, k) {
      final (icon, label) = k.choice('Icon', _iconButtonIcons, name: (i) => i.$1.name);
      final variant = k.choice('Variant', RaptorIconButtonVariant.values);
      final size = k.choice('Size', RaptorIconButtonSize.values, initial: RaptorIconButtonSize.medium);
      final badge = k.boolean('Badge');
      final disabled = k.boolean('Disabled');
      k.code(CodeNode('RaptorIconButton', [
        P.str('semanticLabel', label, rn: 'accessibilityLabel'),
        P.icon('icon', icon),
        P.en('variant', 'RaptorIconButtonVariant', variant, def: RaptorIconButtonVariant.outline),
        P.en('size', 'RaptorIconButtonSize', size, def: RaptorIconButtonSize.medium),
        P.flag('badge', badge),
        ...P.press('onPressed', disabled: disabled),
      ]));
      return RaptorIconButton(semanticLabel: label, icon: icon, variant: variant, size: size, badge: badge, onPressed: disabled ? null : _noop);
    },
  ),
  HubEntry(
    id: 'fab',
    name: 'Add button',
    codeName: 'RaptorAddButton',
    sourcePaths: const ['$_c/add_button.dart'],
    examples: [
      HubExample('Closed', (_) => const RaptorAddButton(onPressed: _noop)),
      HubExample('Open', (_) => const RaptorAddButton(onPressed: _noop, open: true), note: '+ turns into ×'),
      HubExample('Lifted', (_) => const RaptorAddButton(onPressed: _noop, lift: true), note: 'Over content'),
      HubExample(
        'Add menu',
        (_) => const RaptorAddMenu(items: [
          RaptorAddMenuItem(icon: RaptorIcons.camera, title: 'Scan receipt', help: 'Raptor reads the items for you', onTap: _noop),
          RaptorAddMenuItem(icon: RaptorIcons.pen, title: 'Add manually', help: 'Type the amount and store', onTap: _noop),
        ]),
        wide: true,
      ),
      HubExample(
        'Try it',
        (_) => StateDemo<bool>(
          false,
          (context, open, set) => Column(mainAxisSize: MainAxisSize.min, children: [
            AnimatedSwitcher(
              duration: RaptorMotion.medium,
              child: open
                  ? Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: RaptorAddMenu(items: [
                        RaptorAddMenuItem(icon: RaptorIcons.camera, title: 'Scan receipt', help: 'Raptor reads the items for you', onTap: () => set(false)),
                        RaptorAddMenuItem(icon: RaptorIcons.pen, title: 'Add manually', help: 'Type the amount and store', onTap: () => set(false)),
                      ]),
                    )
                  : const SizedBox.shrink(),
            ),
            RaptorAddButton(onPressed: () => set(!open), open: open),
          ]),
        ),
        wide: true,
      ),
    ],
    playground: (context, k) {
      final open = k.boolean('Open');
      final lift = k.boolean('Lift');
      k.code(CodeNode('RaptorAddButton', [P.flag('open', open), P.flag('lift', lift), P.cb('onPressed')]));
      return RaptorAddButton(onPressed: _noop, open: open, lift: lift);
    },
  ),
  HubEntry(
    id: 'menu',
    name: 'Menu',
    codeName: 'RaptorMenu',
    sourcePaths: const ['$_c/menu.dart'],
    examples: [
      HubExample(
        'Expense preview',
        (_) => const RaptorMenu(options: [
          RaptorMenuOption(label: 'Edit expense', icon: RaptorIcons.pen, onTap: _noop),
          RaptorMenuOption(label: 'Duplicate', icon: RaptorIcons.copy, onTap: _noop),
          RaptorMenuOption(label: 'Delete expense', icon: RaptorIcons.trash, destructive: true, onTap: _noop),
        ]),
        note: 'Destructive is red and always last',
      ),
      HubExample(
        'With selection',
        (_) => const RaptorMenu(options: [
          RaptorMenuOption(label: 'Newest first', selected: true, onTap: _noop),
          RaptorMenuOption(label: 'Oldest first', onTap: _noop),
          RaptorMenuOption(label: 'Highest amount', onTap: _noop),
        ]),
      ),
      HubExample(
        'Try it · ⋯ button',
        (_) => const RaptorMenuButton(options: [
          RaptorMenuOption(label: 'Edit expense', icon: RaptorIcons.pen, onTap: _noop),
          RaptorMenuOption(label: 'Delete expense', icon: RaptorIcons.trash, destructive: true, onTap: _noop),
        ]),
        note: 'Opens a popover; Esc closes it',
        height: 220,
      ),
    ],
    playground: (context, k) {
      final first = k.text('First option', 'Edit expense');
      final icons = k.boolean('Icons', initial: true);
      final firstSelected = k.boolean('First selected');
      // (label, icon, selected, destructive)
      final options = [
        (first, RaptorIcons.pen, firstSelected, false),
        ('Duplicate', RaptorIcons.copy, false, false),
        if (k.boolean('Destructive option', initial: true)) ('Delete expense', RaptorIcons.trash, false, true),
      ];
      k.code(CodeNode('RaptorMenu', [
        P.list('options', [
          for (final (label, icon, selected, destructive) in options)
            CodeNode('RaptorMenuOption', data: true, [
              P.str('label', label),
              P.icon('icon', icons ? icon : null),
              P.flag('selected', selected),
              P.flag('destructive', destructive),
              P.cb('onTap'),
            ]),
        ]),
      ]));
      return RaptorMenu(options: [
        for (final (label, icon, selected, destructive) in options)
          RaptorMenuOption(label: label, icon: icons ? icon : null, selected: selected, destructive: destructive, onTap: _noop),
      ]);
    },
  ),
  const HubEntry(id: 'arrow-button', name: 'Pill + arrow', figma: false, status: HubStatus.planned),
];
