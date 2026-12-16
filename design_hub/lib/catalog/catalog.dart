import 'package:material_ui/material_ui.dart';
import 'package:raptor_ui/raptor_ui.dart';

import 'code.dart';

/// Written guidance for a component (from the HTML design system).
@immutable
class HubDocs {
  const HubDocs({
    this.desc = '',
    this.use = const [],
    this.avoid = const [],
    this.place = const [],
    this.content = const [],
    this.dos = const [],
    this.donts = const [],
    this.notes = const [],
    this.a11y = const [],
    this.specs = const [],
    this.parts = const [],
    this.states = const [],
    this.keyboard = const [],
    this.role,
    this.label,
  });

  final String desc;
  final List<String> use, avoid, place, content, dos, donts, notes, a11y;

  /// (property, value)
  final List<(String, String)> specs;

  /// Anatomy: (part, description)
  final List<(String, String)> parts;

  /// Interaction states: (state, what changes, token)
  final List<(String, String, String)> states;

  /// (key, what it does)
  final List<(String, String)> keyboard;
  final String? role, label;

  bool get hasGuidelines => use.isNotEmpty || avoid.isNotEmpty || place.isNotEmpty || content.isNotEmpty || dos.isNotEmpty || donts.isNotEmpty || notes.isNotEmpty;
  bool get hasA11y => a11y.isNotEmpty || keyboard.isNotEmpty || role != null || label != null;
}

enum HubSection {
  foundations('Foundations'),
  components('Components'),
  patterns('Patterns');

  const HubSection(this.label);
  final String label;
}

/// A sidebar group, same structure as the HTML file.
@immutable
class HubGroup {
  const HubGroup(this.id, this.label, this.section, this.icon, this.entryIds);
  final String id, label;
  final HubSection section;
  final RaptorIconData icon;
  final List<String> entryIds;
}

enum HubStatus {
  /// Built in raptor_ui; the hub renders the real widget.
  inCode,

  /// In the HTML design system, not built yet.
  planned,
}

/// One rendered example on a component page.
@immutable
class HubExample {
  const HubExample(this.label, this.builder, {this.note, this.wide = false, this.dark = false, this.height});
  final String label;
  final String? note;
  final WidgetBuilder builder;

  /// Takes the full row.
  final bool wide;

  /// Dark stage (for white components).
  final bool dark;
  final double? height;
}

typedef PlaygroundBuilder = Widget Function(BuildContext context, Knobs knobs);

/// A page in the hub.
@immutable
class HubEntry {
  const HubEntry({
    required this.id,
    required this.name,
    this.figma = true,
    this.status = HubStatus.inCode,
    this.sourcePaths = const [],
    this.codeName,
    this.examples = const [],
    this.playground,
    this.page,
    this.thumbnail,
  });

  /// Same id as the HTML file (#button, #text-field …).
  final String id;
  final String name;

  /// Drawn in Figma (true) or extended in the HTML only (false).
  final bool figma;
  final HubStatus status;

  /// Files in the repo, relative to the repo root. Their git history is the
  /// component's history.
  final List<String> sourcePaths;

  /// Main class name in code, e.g. RaptorButton.
  final String? codeName;
  final List<HubExample> examples;
  final PlaygroundBuilder? playground;

  /// Custom page body (foundations, patterns).
  final WidgetBuilder? page;

  /// Small preview for the overview grid. Defaults to the first example.
  final WidgetBuilder? thumbnail;

  bool get inCode => status == HubStatus.inCode;
}

// ---------------------------------------------------------------------------
// Knobs: playground controls. A playground asks for a value; the first time
// it gets the initial value and a control is shown next to the preview.
// Read every knob before returning the preview: a knob read later (inside a
// StateDemo builder) is never shown in the panel.
// ---------------------------------------------------------------------------

sealed class KnobDef {
  const KnobDef(this.label);
  final String label;
}

class ChoiceKnob extends KnobDef {
  const ChoiceKnob(super.label, this.options);
  final List<(Object?, String)> options;
}

class TextKnob extends KnobDef {
  const TextKnob(super.label);
}

class BoolKnob extends KnobDef {
  const BoolKnob(super.label);
}

class NumberKnob extends KnobDef {
  const NumberKnob(super.label, this.min, this.max, this.divisions);
  final double min, max;
  final int? divisions;
}

class Knobs {
  Knobs(this.values);

  final Map<String, Object?> values;
  final List<KnobDef> defs = [];

  /// What the Code panel shows, set by the playground with [code].
  HubCode? snippet;

  /// Describes the previewed component for the Code panel. Call it with the
  /// same values the preview uses, so the code matches what you see.
  void code(CodeNode root, {List<CodeVar> vars = const [], List<CodeState> state = const []}) =>
      snippet = HubCode(root, vars: vars, state: state);

  T choice<T>(String label, List<T> options, {T? initial, String Function(T)? name}) {
    defs.add(ChoiceKnob(label, [for (final o in options) (o, name?.call(o) ?? _name(o))]));
    return _value(label, initial ?? options.first);
  }

  String text(String label, String initial) {
    defs.add(TextKnob(label));
    return _value(label, initial);
  }

  bool boolean(String label, {bool initial = false}) {
    defs.add(BoolKnob(label));
    return _value(label, initial);
  }

  double number(String label, double initial, {double min = 0, double max = 100, int? divisions}) {
    defs.add(NumberKnob(label, min, max, divisions));
    return _value(label, initial);
  }

  /// The knob's current value, starting at [initial].
  T _value<T>(String label, T initial) => values.putIfAbsent(label, () => initial) as T;

  static String _name(Object? o) => o is Enum ? o.name : '$o';
}
