/// Code for the playground's Code panel.
///
/// A playground describes the component it shows once, as a [CodeNode] built
/// from the same knob values as the preview. The node is printed as Flutter
/// (Dart) or React Native (JSX), so the code always matches what you see.
///
/// raptor_ui is Flutter only today. The React Native code is the planned API
/// of [rnPackage]. These rules keep it one API with the Flutter package:
/// - same component names and props;
/// - onPressed and onTap become onPress, onChanged becomes onChange;
/// - a null callback (disabled in Flutter) becomes the `disabled` prop;
/// - enums and icons are strings: `variant="secondary"`, `icon="chevron-right"`;
/// - semanticLabel becomes accessibilityLabel, initialValue defaultValue;
/// - child and children are JSX children; option classes are plain objects;
/// - state is useState instead of a State field and setState.
library;

import 'package:raptor_ui/raptor_ui.dart';

/// The React Native package the JSX imports from (planned, not built yet).
const rnPackage = '@raptor/ui-native';

enum CodeLang {
  flutter('Flutter'),
  reactNative('React Native');

  CodeLang(this.label);
  final String label;
}

/// Code written as is: an enum value, a callback, a variable.
class Raw {
  const Raw(this.code, {this.isConst = false, this.uses = const {}});
  final String code;

  /// Can sit inside a Dart const expression.
  final bool isConst;

  /// Names the React Native code imports from [rnPackage].
  final Set<String> uses;
}

/// A closure that returns a component: `(context, value, _) => …`.
class Fn {
  const Fn(this.params, this.body);
  final String params;
  final Object body;
}

/// A component (or options class) call.
class CodeNode {
  const CodeNode(this.name, this.props, {String? rn, this.data = false, this.framework = false, this.canConst = true}) : rnName = rn ?? name;

  /// Dart class, with type arguments: `RaptorDropdown<RaptorCategory>`.
  final String name;

  /// React Native component name.
  final String rnName;
  final List<CodeProp> props;

  /// An options class (RaptorMenuOption …): a plain object in React Native.
  final bool data;

  /// From Flutter or React Native itself (Column → View), not from Raptor.
  final bool framework;

  /// Has a const constructor.
  final bool canConst;
}

/// One argument of a [CodeNode], in each language. Build them with [P].
class CodeProp {
  const CodeProp(this.name, this.dart, this.js, {String? rn, this.positional = false, this.jsxChild = false}) : rnName = rn ?? name;
  final String name, rnName;

  /// The value in each language; null leaves the prop out there.
  final Object? dart, js;

  /// A Dart positional argument: `RaptorIcon(RaptorIcons.card)`.
  final bool positional;

  /// React Native: written as JSX children, not as an attribute.
  final bool jsxChild;
}

/// A value the screen keeps: a State field in Flutter, a hook in React.
class CodeState {
  const CodeState(this.name, {required this.dart, required this.js, this.dartType, this.jsHook});
  final String name;

  /// Initial value in each language.
  final Object dart, js;

  /// Field type; null declares the field `final`.
  final String? dartType;

  /// A Raptor hook used instead of useState: `useRaptorAmount`.
  final String? jsHook;

  String get field => '_$name';
  String get setter => 'set${name[0].toUpperCase()}${name.substring(1)}';
}

/// A constant declared before the component (sample data).
class CodeVar {
  const CodeVar(this.name, this.value);
  final String name;
  final Object value;
}

/// Everything the Code panel prints for one playground.
class HubCode {
  const HubCode(this.root, {this.vars = const [], this.state = const []});
  final CodeNode root;
  final List<CodeVar> vars;
  final List<CodeState> state;

  String render(CodeLang lang) => switch (lang) {
        CodeLang.flutter => _DartPrinter().snippet(this),
        CodeLang.reactNative => _JsPrinter().snippet(this),
      };
}

/// Builders for [CodeProp]. Each one leaves the prop out when it has its
/// default value, like a developer would.
abstract final class P {
  static const none = CodeProp('', null, null);

  static CodeProp str(String name, String? v, {String? def, String? rn}) => v == null || v == def ? none : CodeProp(name, v, v, rn: rn);

  static CodeProp flag(String name, bool v, {bool def = false, String? rn}) => v == def ? none : CodeProp(name, v, v, rn: rn);

  /// Rounded to [decimals]; whole numbers print without a decimal point.
  static CodeProp number(String name, num? v, {num? def, int decimals = 2, String? rn}) {
    if (v == null) return none;
    final n = decimals == 0 ? v.round() : double.parse(v.toStringAsFixed(decimals));
    return n == def ? none : CodeProp(name, n, n, rn: rn);
  }

  static CodeProp en(String name, String type, Enum? v, {Enum? def, String? rn}) => v == null || v == def ? none : CodeProp(name, enumRaw(type, v), v.name, rn: rn);

  static CodeProp icon(String name, RaptorIconData? v, {String? rn}) => v == null ? none : CodeProp(name, iconRaw(v), v.name, rn: rn);

  /// Flutter: an argument without a name. React Native keeps the name.
  static CodeProp positional(CodeProp p) => CodeProp(p.name, p.dart, p.js, rn: p.rnName, positional: true);

  /// A tap handler. Flutter disables with null, React Native with `disabled`.
  static List<CodeProp> press(String name, {bool disabled = false}) => [
        if (disabled) const CodeProp('disabled', null, true),
        CodeProp(name, disabled ? const Raw('null', isConst: true) : const Raw('() {}'), const Raw('() => {}'), rn: rnEvent(name)),
      ];

  /// A callback that is set (onClose, onRemove …), or left out.
  static CodeProp cb(String name, {String args = '', bool when = true, String? rn}) =>
      when ? CodeProp(name, Raw('($args) {}'), Raw('($args) => {}'), rn: rn ?? rnEvent(name)) : none;

  static CodeProp node(String name, CodeNode? n, {String? rn}) => n == null ? none : CodeProp(name, n, n, rn: rn);

  static CodeProp list(String name, List<Object> items, {String? rn}) => CodeProp(name, items, items, rn: rn);

  static CodeProp map(String name, Map<String, Object> entries, {String? rn}) => CodeProp(name, entries, entries, rn: rn);

  static CodeProp raw(String name, String dart, String js, {bool isConst = false, Set<String> uses = const {}, String? rn}) =>
      CodeProp(name, Raw(dart, isConst: isConst), Raw(js, uses: uses), rn: rn);

  /// Flutter `child:`, JSX children.
  static CodeProp child(CodeNode n) => CodeProp('child', n, n, jsxChild: true);

  /// Flutter `children: [...]`, JSX children. [js] when React Native differs.
  static CodeProp children(List<CodeNode> dart, {List<CodeNode>? js}) => CodeProp('children', dart, js ?? dart, jsxChild: true);

  /// Reads a [CodeVar].
  static CodeProp ref(String name, CodeVar v) => CodeProp(name, Raw(v.name, isConst: _DartPrinter.isConst(v.value)), Raw(v.name));

  /// Reads a [CodeState].
  static CodeProp value(String name, CodeState s) => CodeProp(name, Raw(s.field), Raw(s.name));

  /// Writes a [CodeState]: setState in Flutter, the setter in React.
  static List<CodeProp> onChanged(CodeState s, {String name = 'onChanged', bool disabled = false}) => [
        if (disabled) const CodeProp('disabled', null, true),
        CodeProp(name, disabled ? const Raw('null', isConst: true) : Raw('(value) => setState(() => ${s.field} = value)'), Raw(s.setter), rn: rnEvent(name)),
      ];

  /// Flutter enum value: `RaptorButtonVariant.secondary`.
  static Raw enumRaw(String type, Enum v) => Raw('$type.${v.name}', isConst: true);

  /// Flutter icon: `RaptorIcons.chevronRight` (the icon is named chevron-right).
  static Raw iconRaw(RaptorIconData v) => Raw('RaptorIcons.${v.name.replaceAllMapped(RegExp(r'-(\w)'), (m) => m[1]!.toUpperCase())}', isConst: true);

  /// onPressed, onTap → onPress; onFilterTap → onFilterPress; onChanged → onChange.
  static String rnEvent(String name) => name.replaceFirst(RegExp(r'(Pressed|Tap)$'), 'Press').replaceFirst(RegExp(r'Changed$'), 'Change');
}

// ---------------------------------------------------------------------------
// Printing. A value prints as a list of lines; a parent indents its
// children's lines. Each value gets the width left at its indentation and the
// prefix already written on its first line (`label: `), and stays on one line
// when prefix and value fit.
// ---------------------------------------------------------------------------

/// Characters that fit in the Code panel.
const _width = 40;

/// Sample data and imports wrap at 80, like dart format and Prettier: one row
/// per line reads better than a tall list, and the panel scrolls sideways.
const _wideWidth = 80;

List<String> _indent(List<String> lines) => [for (final l in lines) if (l.isEmpty) l else '  $l'];

List<String> _around(String before, List<String> lines, String after) {
  final out = [...lines];
  out[0] = '$before${out[0]}';
  out[out.length - 1] = '${out.last}$after';
  return out;
}

/// `open a, b close` on one line if it fits after [prefix], else one item per
/// line. Items are printed for the width inside the group (width - 2).
List<String> _group(String open, List<List<String>> items, String close, int width, int prefix, {String pad = ''}) {
  if (items.isEmpty) return ['$open$close'];
  if (items.every((i) => i.length == 1)) {
    final one = '$open$pad${items.map((i) => i.single).join(', ')}$pad$close';
    if (prefix + one.length <= width) return [one];
  }
  return [open, for (final i in items) ..._indent(_around('', i, ',')), close];
}

String _num(num v) => v is double && v == v.truncateToDouble() ? '${v.toInt()}' : '$v';

class _DartPrinter {
  String snippet(HubCode c) {
    final out = <String>[
      if (_usesFramework(c.root)) "import 'package:flutter/widgets.dart';",
      "import 'package:raptor_ui/raptor_ui.dart';",
    ];
    for (final v in c.vars) {
      final constant = isConst(v.value);
      final head = '${constant ? 'const' : 'final'} ${v.name} = ';
      out
        ..add('')
        ..addAll(_around(head, value(v.value, _wideWidth, prefix: head.length, inConst: constant), ';'));
    }
    if (c.state.isNotEmpty) {
      out
        ..add('')
        ..add('// In your State class');
      for (final s in c.state) {
        final head = '${s.dartType ?? 'final'} ${s.field} = ';
        out.addAll(_around(head, value(s.dart, _width, prefix: head.length), ';'));
      }
      out
        ..add('')
        ..add('// In build()');
    } else {
      out.add('');
    }
    out.addAll(value(c.root, _width));
    return out.join('\n');
  }

  static bool isConst(Object? v) => switch (v) {
        null || String() || bool() || num() => true,
        Raw() => v.isConst,
        CodeNode() => v.canConst && v.props.every((p) => isConst(p.dart)),
        List() => v.every(isConst),
        Map() => v.values.every(isConst),
        _ => false,
      };

  static bool _usesFramework(Object? v) => switch (v) {
        CodeNode() => v.framework || v.props.any((p) => _usesFramework(p.dart)),
        List() => v.any(_usesFramework),
        Fn() => _usesFramework(v.body),
        _ => false,
      };

  List<String> value(Object v, int width, {int prefix = 0, bool inConst = false}) {
    // `const` goes on the outermost expression that can be const.
    final makeConst = !inConst && (v is CodeNode || v is List || v is Map) && isConst(v);
    final inner = inConst || makeConst;
    final c = makeConst ? 'const ' : '';
    return switch (v) {
      String() => [_string(v)],
      bool() => ['$v'],
      num() => [_num(v)],
      Raw() => v.code.split('\n'),
      Fn() => _labelled('(${v.params}) => ', v.body, width, prefix: prefix),
      CodeNode() => _group('$c${v.name}(', [
          for (final p in v.props)
            if (p.dart != null) _labelled(p.positional ? '' : '${p.name}: ', p.dart!, width - 2, inConst: inner),
        ], ')', width, prefix),
      List() => _group('$c[', [for (final x in v) value(x as Object, width - 2, inConst: inner)], ']', width, prefix),
      Map() => _group('$c{', [
          for (final e in v.entries) _labelled('${_string('${e.key}')}: ', e.value as Object, width - 2, inConst: inner),
        ], '}', width, prefix),
      _ => throw ArgumentError('Can’t print $v as Dart'),
    };
  }

  /// `label: value`, the value printed after the label.
  List<String> _labelled(String label, Object v, int width, {int prefix = 0, bool inConst = false}) =>
      _around(label, value(v, width, prefix: prefix + label.length, inConst: inConst), '');

  static String _string(String s) => "'${s.replaceAll(r'\', r'\\').replaceAll("'", r"\'").replaceAll(r'$', r'\$').replaceAll('\n', r'\n')}'";
}

class _JsPrinter {
  String snippet(HubCode c) {
    final raptor = <String>{};
    final native = <String>{};
    void collect(Object? v) {
      switch (v) {
        case CodeNode():
          if (!v.data) (v.framework ? native : raptor).add(v.rnName);
          for (final p in v.props) {
            collect(p.js);
          }
        case List():
          v.forEach(collect);
        case Map():
          v.values.forEach(collect);
        case Raw():
          raptor.addAll(v.uses);
        case Fn():
          collect(v.body);
      }
    }

    collect(c.root);
    for (final v in c.vars) {
      collect(v.value);
    }
    for (final s in c.state) {
      collect(s.js);
      if (s.jsHook != null) raptor.add(s.jsHook!);
    }

    final out = <String>[
      if (c.state.any((s) => s.jsHook == null)) "import { useState } from 'react';",
      if (native.isNotEmpty) ..._import(native, 'react-native'),
      ..._import(raptor, rnPackage),
    ];
    for (final v in c.vars) {
      final head = 'const ${v.name} = ';
      out
        ..add('')
        ..addAll(_around(head, value(v.value, _wideWidth, prefix: head.length), ';'));
    }
    if (c.state.isNotEmpty) {
      out
        ..add('')
        ..add('// Inside your component');
      for (final s in c.state) {
        final head = s.jsHook == null ? 'const [${s.name}, ${s.setter}] = useState(' : 'const ${s.name} = ${s.jsHook}(';
        out.addAll(_around(head, value(s.js, _width, prefix: head.length), ');'));
      }
    }
    out
      ..add('')
      ..addAll(_element(c.root, _width));
    return out.join('\n');
  }

  List<String> _import(Set<String> names, String from) {
    final sorted = names.toList()..sort();
    return _group('import {', [for (final n in sorted) [n]], "} from '$from';", _wideWidth, 0, pad: ' ');
  }

  List<String> value(Object v, int width, {int prefix = 0}) => switch (v) {
        String() => [_string(v)],
        bool() => ['$v'],
        num() => [_num(v)],
        Raw() => v.code.split('\n'),
        Fn() => _around('(${v.params}) => ', value(v.body, width, prefix: prefix + v.params.length + 6), ''),
        CodeNode(data: true) => _object([for (final p in v.props) if (p.js != null) (p.rnName, p.js!)], width, prefix),
        CodeNode() => _element(v, width, prefix: prefix),
        List() => _group('[', [for (final x in v) value(x as Object, width - 2)], ']', width, prefix),
        Map() => _object([for (final e in v.entries) ('${e.key}', e.value as Object)], width, prefix),
        _ => throw ArgumentError('Can’t print $v as JavaScript'),
      };

  List<String> _object(List<(String, Object)> entries, int width, int prefix) => _group('{', [
        for (final (k, v) in entries) _around('${_key(k)}: ', value(v, width - 2, prefix: _key(k).length + 2), ''),
      ], '}', width, prefix, pad: ' ');

  List<String> _element(CodeNode n, int width, {int prefix = 0}) {
    final attrs = <List<String>>[];
    final kids = <CodeNode>[];
    for (final p in n.props) {
      final v = p.js;
      if (v == null) continue;
      if (p.jsxChild) {
        kids.addAll(v is List ? v.cast<CodeNode>() : [v as CodeNode]);
      } else {
        attrs.add(_attr(p.rnName, v, width - 2));
      }
    }
    final body = [for (final k in kids) ..._indent(_element(k, width - 2))];
    final close = '</${n.rnName}>';
    if (attrs.every((a) => a.length == 1)) {
      final open = '<${n.rnName}${attrs.map((a) => ' ${a.single}').join()}';
      if (prefix + open.length + (kids.isEmpty ? 3 : 1) <= width) return kids.isEmpty ? ['$open />'] : ['$open>', ...body, close];
    }
    final head = ['<${n.rnName}', for (final a in attrs) ..._indent(a)];
    return kids.isEmpty ? [...head, '/>'] : [...head, '>', ...body, close];
  }

  List<String> _attr(String name, Object v, int width) {
    if (v == true) return [name];
    if (v is String && !v.contains(RegExp('["&{}<>\n]'))) return ['$name="$v"'];
    final lines = value(v, width, prefix: name.length + 2);
    // A multi-line element goes on its own lines, like Prettier does.
    if (lines.length > 1 && v is CodeNode && !v.data) return ['$name={', ..._indent(value(v, width - 2)), '}'];
    return _around('$name={', lines, '}');
  }

  static String _key(String k) => RegExp(r'^[A-Za-z_$][\w$]*$').hasMatch(k) ? k : _string(k);

  static String _string(String s) => "'${s.replaceAll(r'\', r'\\').replaceAll("'", r"\'").replaceAll('\n', r'\n')}'";
}
