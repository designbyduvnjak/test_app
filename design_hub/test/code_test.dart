import 'package:design_hub/catalog/code.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:raptor_ui/raptor_ui.dart';

String flutter(CodeNode n, {List<CodeVar> vars = const [], List<CodeState> state = const []}) =>
    HubCode(n, vars: vars, state: state).render(CodeLang.flutter);

String rn(CodeNode n, {List<CodeVar> vars = const [], List<CodeState> state = const []}) =>
    HubCode(n, vars: vars, state: state).render(CodeLang.reactNative);

void main() {
  test('default props are left out', () {
    final button = CodeNode('RaptorButton', [
      P.str('label', 'Save expense'),
      P.en('variant', 'RaptorButtonVariant', RaptorButtonVariant.primary, def: RaptorButtonVariant.primary),
      P.flag('loading', false),
      ...P.press('onPressed'),
    ]);
    expect(flutter(button), '''
import 'package:raptor_ui/raptor_ui.dart';

RaptorButton(
  label: 'Save expense',
  onPressed: () {},
)''');
    expect(rn(button), '''
import { RaptorButton } from '$rnPackage';

<RaptorButton
  label="Save expense"
  onPress={() => {}}
/>''');
  });

  test('enums and icons; disabled is null in Flutter and a prop in React Native', () {
    final button = CodeNode('RaptorButton', [
      P.str('label', 'See all'),
      P.en('variant', 'RaptorButtonVariant', RaptorButtonVariant.ghost, def: RaptorButtonVariant.primary),
      P.icon('trailingIcon', RaptorIcons.chevronRight),
      ...P.press('onPressed', disabled: true),
    ]);
    expect(flutter(button), endsWith('''
const RaptorButton(
  label: 'See all',
  variant: RaptorButtonVariant.ghost,
  trailingIcon: RaptorIcons.chevronRight,
  onPressed: null,
)'''));
    expect(rn(button), endsWith('''
<RaptorButton
  label="See all"
  variant="ghost"
  trailingIcon="chevron-right"
  disabled
  onPress={() => {}}
/>'''));
  });

  test('short calls stay on one line; child becomes JSX children', () {
    final sheet = CodeNode('RaptorSheet', [
      P.str('title', 'Edit'),
      P.child(CodeNode('RaptorInput', [P.str('label', 'Store')])),
    ]);
    expect(flutter(sheet), endsWith('''
const RaptorSheet(
  title: 'Edit',
  child: RaptorInput(label: 'Store'),
)'''));
    expect(rn(sheet), endsWith('''
<RaptorSheet title="Edit">
  <RaptorInput label="Store" />
</RaptorSheet>'''));
  });

  test('state is a State field in Flutter and useState in React Native', () {
    const period = CodeState('period', dartType: 'String', dart: 'week', js: 'week');
    final control = CodeNode('RaptorSegmentedControl', [
      P.map('segments', {'week': 'Week', 'month': 'Month'}),
      P.value('value', period),
      ...P.onChanged(period),
    ]);
    expect(flutter(control, state: [period]), '''
import 'package:raptor_ui/raptor_ui.dart';

// In your State class
String _period = 'week';

// In build()
RaptorSegmentedControl(
  segments: const {
    'week': 'Week',
    'month': 'Month',
  },
  value: _period,
  onChanged: (value) => setState(() => _period = value),
)''');
    expect(rn(control, state: [period]), '''
import { useState } from 'react';
import { RaptorSegmentedControl } from '$rnPackage';

// Inside your component
const [period, setPeriod] = useState('week');

<RaptorSegmentedControl
  segments={{
    week: 'Week',
    month: 'Month',
  }}
  value={period}
  onChange={setPeriod}
/>''');
  });

  test('options classes are plain objects in React Native', () {
    final menu = CodeNode('RaptorMenu', [
      P.list('options', [
        CodeNode('RaptorMenuOption', data: true, [P.str('label', 'Edit'), P.icon('icon', RaptorIcons.pen), P.cb('onTap')]),
      ]),
    ]);
    expect(flutter(menu), endsWith('''
RaptorMenu(
  options: [
    RaptorMenuOption(
      label: 'Edit',
      icon: RaptorIcons.pen,
      onTap: () {},
    ),
  ],
)'''));
    expect(rn(menu), endsWith('''
<RaptorMenu
  options={[
    {
      label: 'Edit',
      icon: 'pen',
      onPress: () => {},
    },
  ]}
/>'''));
  });

  test('strings are escaped for each language', () {
    final toast = CodeNode('RaptorToast', [P.str('message', 'It\'s \$5 "off"')]);
    expect(flutter(toast), contains(r"""message: 'It\'s \$5 "off"'"""));
    expect(rn(toast), contains(r"""message={'It\'s $5 "off"'}"""));
  });

  test('callbacks map to React Native names', () {
    expect(P.rnEvent('onPressed'), 'onPress');
    expect(P.rnEvent('onTap'), 'onPress');
    expect(P.rnEvent('onFilterTap'), 'onFilterPress');
    expect(P.rnEvent('onChanged'), 'onChange');
    expect(P.rnEvent('onTab'), 'onTab');
    expect(P.rnEvent('onMarkPaid'), 'onMarkPaid');
  });
}
