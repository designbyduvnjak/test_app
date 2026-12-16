import 'package:material_ui/material_ui.dart';
import 'package:raptor_ui/raptor_ui.dart';

import 'catalog.dart';
import 'code.dart';
import 'demo.dart';

const _c = 'packages/raptor_ui/lib/src/components';

void _noop() {}

List<RaptorDropdownOption<RaptorCategory>> get _categoryOptions => [
      for (final c in RaptorCategory.values)
        RaptorDropdownOption(value: c, label: c.label, leading: RaptorCategoryTile(c, size: RaptorCategoryTileSize.xs)),
    ];

/// The category a screen keeps, for the Dropdown and Category picker code.
final _category = CodeState('category', dartType: 'RaptorCategory', dart: P.enumRaw('RaptorCategory', RaptorCategory.groceries), js: 'groceries');

final List<RaptorDropdownOption<String>> _paidWith = [
  const RaptorDropdownOption(value: 'Cash', label: 'Cash', leading: RaptorIcon(RaptorIcons.cash, size: 20)),
  const RaptorDropdownOption(value: 'Card', label: 'Card', leading: RaptorIcon(RaptorIcons.card, size: 20)),
];

Widget _amountDemo({String? error}) => StateDemo<RaptorAmountController>(
      RaptorAmountController('24.5'),
      (context, ctrl, _) => Phone(
        width: 343,
        child: ValueListenableBuilder(
          valueListenable: ctrl,
          builder: (context, value, _) => Column(mainAxisSize: MainAxisSize.min, children: [
            RaptorAmountDisplay(value: value, error: error),
            const SizedBox(height: 16),
            Row(children: [
              for (final (i, q) in [5, 10, 20, 50].indexed) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(child: RaptorChip(label: '$q KM', variant: RaptorChipVariant.box, size: RaptorChipSize.large, onTap: () => ctrl.set(q))),
              ],
            ]),
            const SizedBox(height: 12),
            RaptorKeypad(onKey: ctrl.press),
          ]),
        ),
      ),
    );

final formEntries = <HubEntry>[
  HubEntry(
    id: 'text-field',
    name: 'Input',
    codeName: 'RaptorInput',
    sourcePaths: const ['$_c/input.dart'],
    examples: [
      HubExample('Empty', (_) => const Phone(width: 343, child: RaptorInput(label: 'Store', placeholder: 'e.g. Bingo'))),
      HubExample('Filled', (_) => const Phone(width: 343, child: RaptorInput(label: 'Store', initialValue: 'Pekara Pongo'))),
      HubExample('Optional', (_) => const Phone(width: 343, child: RaptorInput(label: 'Note', optional: true, placeholder: 'Add a note'))),
      HubExample('Suffix', (_) => const Phone(width: 343, child: RaptorInput(label: 'Amount paid', initialValue: '24.50', suffix: 'KM'))),
      HubExample('Helper with action', (_) => const Phone(width: 343, child: RaptorInput(label: 'Amount paid', initialValue: '24.50', suffix: 'KM', helper: 'Items add up to 22.10 KM.', helperActionLabel: 'Use items total', onHelperAction: _noop))),
      HubExample('Error', (_) => const Phone(width: 343, child: RaptorInput(label: 'Store', error: 'Enter where you paid.'))),
      HubExample('Read-only', (_) => const Phone(width: 343, child: RaptorInput(label: 'Added by', initialValue: 'Zejneba', readOnly: true))),
      HubExample('Disabled', (_) => const Phone(width: 343, child: RaptorInput(label: 'Currency', initialValue: 'KM', enabled: false))),
    ],
    playground: (context, k) {
      final label = k.text('Label', 'Store');
      final placeholder = k.text('Placeholder', 'e.g. Bingo');
      final optional = k.boolean('Optional');
      final suffix = k.boolean('KM suffix') ? 'KM' : null;
      final leadingIcon = k.boolean('Leading icon') ? RaptorIcons.search : null;
      final helper = k.boolean('Helper') ? 'Shown on the receipt.' : null;
      final error = k.boolean('Error') ? 'Enter where you paid.' : null;
      final readOnly = k.boolean('Read-only');
      final disabled = k.boolean('Disabled');
      k.code(CodeNode('RaptorInput', [
        P.str('label', label),
        P.str('placeholder', placeholder, def: ''),
        P.flag('optional', optional),
        P.str('suffix', suffix),
        P.icon('leadingIcon', leadingIcon),
        P.str('helper', helper),
        P.str('error', error),
        P.flag('readOnly', readOnly),
        if (disabled) const CodeProp('enabled', false, true, rn: 'disabled'),
      ]));
      return Phone(
        width: 343,
        child: RaptorInput(
          key: ValueKey(k.values.toString()),
          label: label,
          placeholder: placeholder,
          optional: optional,
          suffix: suffix,
          leadingIcon: leadingIcon,
          helper: helper,
          error: error,
          readOnly: readOnly,
          enabled: !disabled,
        ),
      );
    },
  ),
  HubEntry(
    id: 'amount',
    name: 'Amount input',
    codeName: 'RaptorAmountDisplay',
    sourcePaths: const ['$_c/amount_input.dart'],
    examples: [
      HubExample('Empty', (_) => const RaptorAmountDisplay(value: '')),
      HubExample('Typed', (_) => const RaptorAmountDisplay(value: '24.5')),
      HubExample('Over plan · extended', (_) => const RaptorAmountDisplay(value: '950', error: '50.00 KM over this month’s plan'), note: 'Warns, never blocks'),
      HubExample('Try it · keypad and quick amounts', (_) => _amountDemo(), wide: true, note: 'Type on the keypad or your keyboard'),
    ],
    playground: (context, k) {
      final error = k.boolean('Over plan') ? '50.00 KM over this month’s plan' : null;
      const amount = CodeState('amount', dart: Raw("RaptorAmountController('24.5')"), js: '24.5', jsHook: 'useRaptorAmount');
      const keypad = CodeNode('RaptorKeypad', [CodeProp('onKey', Raw('_amount.press'), Raw('amount.press'))]);
      k.code(
        CodeNode('Column', rn: 'View', framework: true, [
          P.children(
            [
              CodeNode('ValueListenableBuilder', framework: true, [
                P.value('valueListenable', amount),
                CodeProp('builder', Fn('context, value, _', CodeNode('RaptorAmountDisplay', [const CodeProp('value', Raw('value'), null), P.str('error', error)])), null),
              ]),
              keypad,
            ],
            js: [
              CodeNode('RaptorAmountDisplay', [const CodeProp('value', null, Raw('amount.value')), P.str('error', error)]),
              keypad,
            ],
          ),
        ]),
        state: [amount],
      );
      return _amountDemo(error: error);
    },
  ),
  HubEntry(
    id: 'search',
    name: 'Search bar',
    codeName: 'RaptorSearchBar',
    sourcePaths: const ['$_c/search_bar.dart'],
    examples: [
      HubExample('Default', (_) => const Phone(child: RaptorSearchBar(onFilterTap: _noop)), wide: true),
      HubExample('Filters applied', (_) => const Phone(child: RaptorSearchBar(filterCount: 2, onFilterTap: _noop)), wide: true),
      HubExample('Searched', (_) => Phone(child: RaptorSearchBar(controller: TextEditingController(text: 'bingo'), onFilterTap: _noop)), wide: true, note: 'Tap the field: Cancel replaces the filter button'),
    ],
    playground: (context, k) {
      final filterCount = k.number('Filters applied', 0, max: 5, divisions: 5).round();
      final placeholder = k.text('Placeholder', 'Search store, item or category');
      k.code(CodeNode('RaptorSearchBar', [
        P.str('placeholder', placeholder, def: 'Search store, item or category'),
        P.number('filterCount', filterCount, def: 0),
        P.cb('onFilterTap'),
      ]));
      return Phone(child: RaptorSearchBar(filterCount: filterCount, placeholder: placeholder, onFilterTap: _noop));
    },
  ),
  const HubEntry(id: 'textarea', name: 'Text area', figma: false, status: HubStatus.planned),
  HubEntry(
    id: 'select',
    name: 'Dropdown',
    codeName: 'RaptorDropdown',
    sourcePaths: const ['$_c/dropdown.dart'],
    examples: [
      HubExample('Category', (_) => Phone(width: 343, child: StateDemo<RaptorCategory?>(RaptorCategory.groceries, (c, v, set) => RaptorDropdown<RaptorCategory>(label: 'Category', options: _categoryOptions, value: v, onChanged: set))), height: 380),
      HubExample('Paid with', (_) => Phone(width: 343, child: StateDemo<String?>('Cash', (c, v, set) => RaptorDropdown<String>(label: 'Paid with', options: _paidWith, value: v, onChanged: set))), height: 200),
      HubExample('Placeholder', (_) => Phone(width: 343, child: RaptorDropdown<String>(label: 'Paid by', options: const [], value: null, onChanged: (_) {}))),
      HubExample('Error', (_) => Phone(width: 343, child: RaptorDropdown<String>(label: 'Paid by', options: const [], value: null, onChanged: (_) {}, error: 'Choose who paid.'))),
      HubExample('Disabled', (_) => Phone(width: 343, child: RaptorDropdown<String>(label: 'Paid with', options: _paidWith, value: 'Card', onChanged: null))),
    ],
    playground: (context, k) {
      final disabled = k.boolean('Disabled');
      final error = k.boolean('Error') ? 'Choose a category.' : null;
      final label = k.text('Label', 'Category');
      k.code(
        CodeNode('RaptorDropdown<RaptorCategory>', rn: 'RaptorDropdown', [
          P.str('label', label),
          P.raw(
            'options',
            '[\n'
                '  for (final c in RaptorCategory.values)\n'
                '    RaptorDropdownOption(\n'
                '      value: c,\n'
                '      label: c.label,\n'
                '      leading: RaptorCategoryTile(\n'
                '        c,\n'
                '        size: RaptorCategoryTileSize.xs,\n'
                '      ),\n'
                '    ),\n'
                ']',
            'raptorCategories.map((c) => ({\n'
                '  value: c.id,\n'
                '  label: c.label,\n'
                '  leading: (\n'
                '    <RaptorCategoryTile category={c.id} size="xs" />\n'
                '  ),\n'
                '}))',
            uses: {'raptorCategories', 'RaptorCategoryTile'},
          ),
          P.value('value', _category),
          ...P.onChanged(_category, disabled: disabled),
          P.str('error', error),
        ]),
        state: [_category],
      );
      return Phone(
        width: 343,
        child: StateDemo<RaptorCategory?>(
          RaptorCategory.groceries,
          (c, v, set) => RaptorDropdown<RaptorCategory>(label: label, options: _categoryOptions, value: v, onChanged: disabled ? null : set, error: error),
        ),
      );
    },
  ),
  HubEntry(
    id: 'category-picker',
    name: 'Category picker',
    codeName: 'RaptorCategoryPicker',
    sourcePaths: const ['$_c/category_picker.dart', '$_c/category_tile.dart'],
    examples: [
      HubExample('Chips · Add new expense', (_) => Phone(child: StateDemo(RaptorCategory.groceries, (c, v, set) => RaptorCategoryPicker(value: v, onChanged: set))), wide: true),
      HubExample('Tiles · onboarding', (_) => Phone(child: StateDemo(RaptorCategory.groceries, (c, v, set) => RaptorCategoryPicker(value: v, onChanged: set, layout: RaptorCategoryPickerLayout.tiles))), wide: true, note: 'Category Tile 48'),
    ],
    playground: (context, k) {
      final layout = k.choice('Layout', RaptorCategoryPickerLayout.values);
      k.code(
        CodeNode('RaptorCategoryPicker', [
          P.value('value', _category),
          ...P.onChanged(_category),
          P.en('layout', 'RaptorCategoryPickerLayout', layout, def: RaptorCategoryPickerLayout.chips),
        ]),
        state: [_category],
      );
      return Phone(child: StateDemo(RaptorCategory.groceries, (c, v, set) => RaptorCategoryPicker(value: v, onChanged: set, layout: layout)));
    },
  ),
  HubEntry(
    id: 'category-chip',
    name: 'Chip',
    codeName: 'RaptorChip',
    sourcePaths: const ['$_c/chip.dart'],
    examples: [
      HubExample('Default', (_) => const RaptorChip(label: 'Groceries', onTap: _noop)),
      HubExample('Active', (_) => const RaptorChip(label: 'All', selected: true, onTap: _noop), note: 'Black'),
      HubExample('With glyph', (_) => const RaptorChip(label: 'Eating out', category: RaptorCategory.eatingOut, onTap: _noop)),
      HubExample('With count', (_) => const RaptorChip(label: 'Groceries', count: 12, onTap: _noop)),
      HubExample('Box · selected', (_) => const RaptorChip(label: '20 KM', variant: RaptorChipVariant.box, selected: true, onTap: _noop), note: 'Filters sheet, quick amounts'),
      HubExample('Removable', (_) => const RaptorChip(label: 'Card', onRemove: _noop), note: 'Applied filter'),
      HubExample(
        'Large · quick amounts',
        (_) => Phone(
          child: StateDemo<int>(20, (c, v, set) => Row(children: [
                for (final (i, q) in [5, 10, 20, 50].indexed) ...[
                  if (i > 0) const SizedBox(width: 8),
                  Expanded(child: RaptorChip(label: '$q KM', variant: RaptorChipVariant.box, size: RaptorChipSize.large, selected: v == q, onTap: () => set(q))),
                ],
              ])),
        ),
        note: 'Equal widths, as wide as Continue',
        wide: true,
      ),
      HubExample('Disabled', (_) => const RaptorChip(label: 'Kids', onTap: null)),
      HubExample(
        'Try it · filter row',
        (_) => StateDemo<String>('All', (c, v, set) => Wrap(spacing: 8, runSpacing: 8, children: [
              for (final l in ['All', 'Groceries', 'Coffee out', 'Bills', 'Transport']) RaptorChip(label: l, selected: v == l, onTap: () => set(l)),
            ])),
        wide: true,
      ),
    ],
    playground: (context, k) {
      final label = k.text('Label', 'Groceries');
      final variant = k.choice('Variant', RaptorChipVariant.values);
      final size = k.choice('Size', RaptorChipSize.values);
      final selected = k.boolean('Selected');
      final category = k.boolean('Glyph') ? RaptorCategory.groceries : null;
      final count = k.boolean('Count') ? 12 : null;
      final removable = k.boolean('Removable');
      final disabled = k.boolean('Disabled');
      k.code(CodeNode('RaptorChip', [
        P.str('label', label),
        P.en('variant', 'RaptorChipVariant', variant, def: RaptorChipVariant.filter),
        P.en('size', 'RaptorChipSize', size, def: RaptorChipSize.regular),
        P.flag('selected', selected),
        P.en('category', 'RaptorCategory', category),
        P.number('count', count),
        P.cb('onRemove', when: removable),
        ...P.press('onTap', disabled: disabled),
      ]));
      return RaptorChip(
        label: label,
        variant: variant,
        size: size,
        selected: selected,
        category: category,
        count: count,
        onRemove: removable ? _noop : null,
        onTap: disabled ? null : _noop,
      );
    },
  ),
  HubEntry(
    id: 'segmented',
    name: 'Segmented control',
    codeName: 'RaptorSegmentedControl',
    sourcePaths: const ['$_c/segmented_control.dart'],
    examples: [
      HubExample('Insights period', (_) => StateDemo('week', (c, v, set) => RaptorSegmentedControl(segments: const {'week': 'Last 7 days', 'month': 'This month'}, value: v, onChanged: set))),
      HubExample('Pill · Cash or Card', (_) => StateDemo('cash', (c, v, set) => RaptorSegmentedControl(pill: true, segments: const {'cash': 'Cash', 'card': 'Card'}, value: v, onChanged: set))),
      HubExample('Full width', (_) => Phone(child: StateDemo('z', (c, v, set) => RaptorSegmentedControl(fullWidth: true, segments: const {'z': 'Zejneba', 'a': 'Amer'}, value: v, onChanged: set))), wide: true),
      HubExample('Disabled segment · extended', (_) => StateDemo('week', (c, v, set) => RaptorSegmentedControl(segments: const {'week': 'Week', 'month': 'Month', 'year': 'Year'}, disabled: const {'year'}, value: v, onChanged: set))),
    ],
    playground: (context, k) {
      final three = k.boolean('Three segments');
      final pill = k.boolean('Pill');
      final fullWidth = k.boolean('Full width');
      final segments = {'week': 'Last 7 days', 'month': 'This month', if (three) 'year': 'This year'};
      const period = CodeState('period', dartType: 'String', dart: 'week', js: 'week');
      k.code(
        CodeNode('RaptorSegmentedControl', [
          P.map('segments', segments),
          P.value('value', period),
          ...P.onChanged(period),
          P.flag('pill', pill),
          P.flag('fullWidth', fullWidth),
        ]),
        state: [period],
      );
      return StateDemo('week', (c, v, set) => RaptorSegmentedControl(pill: pill, fullWidth: fullWidth, segments: segments, value: v, onChanged: set));
    },
  ),
  const HubEntry(id: 'date-picker', name: 'Date picker', figma: false, status: HubStatus.planned),
  const HubEntry(id: 'checkbox', name: 'Checkbox', figma: false, status: HubStatus.planned),
  const HubEntry(id: 'radio', name: 'Radio & choice cards', figma: false, status: HubStatus.planned),
  const HubEntry(id: 'toggle', name: 'Toggle', figma: false, status: HubStatus.planned),
  HubEntry(
    id: 'receipt-item',
    name: 'Receipt item',
    codeName: 'RaptorReceiptItem',
    sourcePaths: const ['$_c/receipt_item.dart'],
    examples: [
      HubExample(
        'Receipt box',
        (_) => const RaptorReceiptBox(children: [
          RaptorReceiptItem(name: 'Milk 2.8% 1L', total: 1.89),
          RaptorReceiptItem(name: 'Bananas', total: 2.37, quantity: 1.185, unit: 'kg', unitPrice: 2),
          RaptorReceiptItem(name: 'Bread', total: 2.40, quantity: 2, unitPrice: 1.2),
        ]),
        wide: true,
        note: 'Quantity line only for 2+ pieces or weight',
      ),
    ],
    playground: (context, k) {
      final name = k.text('Name', 'Bananas');
      final quantity = k.number('Quantity', 1, min: 0.1, max: 5);
      final unit = k.choice('Unit', ['pcs', 'kg']);
      final total = k.number('Total', 2.37, max: 50);
      k.code(CodeNode('RaptorReceiptBox', [
        P.children([
          CodeNode('RaptorReceiptItem', [P.str('name', name), P.number('quantity', quantity, def: 1), P.str('unit', unit, def: 'pcs'), P.number('total', total)]),
        ]),
      ]));
      return RaptorReceiptBox(children: [RaptorReceiptItem(name: name, quantity: quantity, unit: unit, total: total)]);
    },
  ),
  HubEntry(
    id: 'item-row',
    name: 'Item rows',
    codeName: 'RaptorItemRow',
    sourcePaths: const ['$_c/item_row.dart'],
    examples: [
      HubExample('Inline', (_) => Phone(width: 326, child: StateDemo(const RaptorItemData(name: 'Milk 2.8% 1L', quantity: 2, price: 1.89), (c, v, set) => RaptorItemRow(item: v, onChanged: set, onRemove: _noop))), wide: true),
      HubExample('Missing price', (_) => Phone(width: 326, child: StateDemo(const RaptorItemData(name: 'Bread'), (c, v, set) => RaptorItemRow(item: v, onChanged: set, onRemove: _noop))), wide: true, note: 'Error until a price is added'),
      HubExample('Compact', (_) => Phone(width: 310, child: StateDemo(const RaptorItemData(name: 'Bananas', quantity: 1, price: 2.37), (c, v, set) => RaptorItemRow(item: v, onChanged: set, onRemove: _noop, layout: RaptorItemRowLayout.compact))), wide: true),
    ],
    playground: (context, k) {
      final layout = k.choice('Layout', RaptorItemRowLayout.values);
      final itemData = CodeNode('RaptorItemData', data: true, [P.str('name', 'Milk 2.8% 1L'), P.number('quantity', 2), P.number('price', 1.89)]);
      final item = CodeState('item', dartType: 'RaptorItemData', dart: itemData, js: itemData);
      k.code(
        CodeNode('RaptorItemRow', [
          P.value('item', item),
          ...P.onChanged(item),
          P.cb('onRemove'),
          P.en('layout', 'RaptorItemRowLayout', layout, def: RaptorItemRowLayout.inline),
        ]),
        state: [item],
      );
      return Phone(
        width: 340,
        child: StateDemo(
          const RaptorItemData(name: 'Milk 2.8% 1L', quantity: 2, price: 1.89),
          (c, v, set) => RaptorItemRow(item: v, onChanged: set, onRemove: _noop, layout: layout),
        ),
      );
    },
  ),
  const HubEntry(id: 'upload', name: 'Receipt upload', figma: false, status: HubStatus.planned),
  const HubEntry(id: 'split', name: 'Split with household', figma: false, status: HubStatus.planned),
];
