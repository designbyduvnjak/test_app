import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:raptor_ui/raptor_ui.dart';

import '../catalog/catalog.dart';
import '../catalog/code.dart';
import '../shell/widgets.dart';

/// Language of the Code panel. Shared by every playground, so someone
/// building a React Native app sees React Native on every page.
final ValueNotifier<CodeLang> hubCodeLang = ValueNotifier(CodeLang.flutter);

/// Live preview of the real widget with controls for its options.
class HubPlayground extends StatefulWidget {
  const HubPlayground({super.key, required this.builder});
  final PlaygroundBuilder builder;

  @override
  State<HubPlayground> createState() => _HubPlaygroundState();
}

class _HubPlaygroundState extends State<HubPlayground> {
  Map<String, Object?> _values = {};
  int _generation = 0;

  void _set(String label, Object? v) => setState(() => _values = {..._values, label: v});

  @override
  Widget build(BuildContext context) {
    final knobs = Knobs(_values);
    final preview = widget.builder(context, knobs);
    // Remove duplicate definitions (a playground may read a knob twice).
    final seen = <String>{};
    final defs = [for (final d in knobs.defs) if (seen.add(d.label)) d];
    final code = knobs.snippet;

    return Container(
      decoration: Hub.card,
      clipBehavior: Clip.antiAlias,
      child: LayoutBuilder(builder: (context, c) {
        final wide = c.maxWidth > 860;
        final panelWidth = code != null ? 380.0 : 300.0;
        final stage = Container(
          constraints: const BoxConstraints(minHeight: 320),
          // Wide: the background layer below paints the stage, full height.
          color: wide ? null : Hub.stage,
          padding: const EdgeInsets.all(32),
          alignment: Alignment.center,
          child: KeyedSubtree(key: ValueKey(_generation), child: preview),
        );
        final panel = Container(
          width: wide ? panelWidth : double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: wide ? null : const BoxDecoration(border: Border(top: BorderSide(color: Hub.line))),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
            Row(children: [
              const Expanded(child: Text('Options', style: Hub.label)),
              RaptorButton(
                label: 'Reset',
                variant: RaptorButtonVariant.ghost,
                size: RaptorButtonSize.small,
                onPressed: _values.isEmpty ? null : () => setState(() {
                  _values = {};
                  _generation++;
                }),
              ),
            ]),
            const SizedBox(height: 8),
            for (final d in defs) Padding(padding: const EdgeInsets.only(top: 12), child: _control(d)),
            if (code != null) ...[
              const SizedBox(height: 24),
              const Divider(height: 1, thickness: 1, color: Hub.line),
              const SizedBox(height: 18),
              HubCodePanel(code: code),
            ],
          ]),
        );
        if (!wide) return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [stage, panel]);
        // The stage colour and the divider are a background as tall as the
        // taller column. No IntrinsicHeight: previews that use LayoutBuilder
        // (keypad, chart) can't report an intrinsic height.
        return Stack(children: [
          Positioned.fill(
            child: Row(children: [
              const Expanded(child: ColoredBox(color: Hub.stage)),
              Container(width: panelWidth, decoration: const BoxDecoration(border: Border(left: BorderSide(color: Hub.line)))),
            ]),
          ),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(child: stage), panel]),
        ]);
      }),
    );
  }

  Widget _control(KnobDef d) {
    final v = _values[d.label];
    final label = Text(d.label, style: Hub.small.copyWith(color: Hub.t2, fontWeight: FontWeight.w500));
    return switch (d) {
      BoolKnob() => Row(children: [
          Expanded(child: label),
          Switch(
            value: v as bool? ?? false,
            onChanged: (x) => _set(d.label, x),
            activeTrackColor: RaptorColors.bgInverse,
            inactiveTrackColor: RaptorColors.borderDefault,
            thumbColor: const WidgetStatePropertyAll(RaptorColors.bgSurface),
            trackOutlineColor: const WidgetStatePropertyAll(Color(0x00000000)),
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
        ]),
      TextKnob() => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          label,
          const SizedBox(height: 4),
          _TextKnobField(value: v as String? ?? '', onChanged: (x) => _set(d.label, x)),
        ]),
      NumberKnob(:final min, :final max, :final divisions) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [Expanded(child: label), Text((v as double? ?? min).toStringAsFixed(divisions != null ? 0 : 2), style: Hub.small)]),
          Slider(
            value: (v ?? min).clamp(min, max),
            min: min,
            max: max,
            divisions: divisions,
            activeColor: RaptorColors.bgInverse,
            onChanged: (x) => _set(d.label, x),
          ),
        ]),
      ChoiceKnob(:final options) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          label,
          const SizedBox(height: 6),
          Wrap(spacing: 6, runSpacing: 6, children: [
            for (final (value, name) in options)
              RaptorChip(label: name, selected: value == v, onTap: () => _set(d.label, value)),
          ]),
        ]),
    };
  }
}

class _TextKnobField extends StatefulWidget {
  const _TextKnobField({required this.value, required this.onChanged});
  final String value;
  final ValueChanged<String> onChanged;

  @override
  State<_TextKnobField> createState() => _TextKnobFieldState();
}

class _TextKnobFieldState extends State<_TextKnobField> {
  late final _c = TextEditingController(text: widget.value);

  @override
  void didUpdateWidget(_TextKnobField old) {
    super.didUpdateWidget(old);
    if (widget.value != _c.text) _c.text = widget.value;
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 36,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(border: Border.all(color: RaptorColors.borderDefault), borderRadius: BorderRadius.circular(RaptorRadius.sm)),
      alignment: Alignment.centerLeft,
      child: Material(
        type: MaterialType.transparency,
        child: TextField(
          controller: _c,
          onChanged: widget.onChanged,
          style: RaptorText.footnote.copyWith(color: RaptorColors.textPrimary),
          decoration: const InputDecoration.collapsed(hintText: ''),
        ),
      ),
    );
  }
}

/// Code for what the playground shows, in Flutter or React Native, with a
/// copy button.
class HubCodePanel extends StatefulWidget {
  const HubCodePanel({super.key, required this.code});
  final HubCode code;

  @override
  State<HubCodePanel> createState() => _HubCodePanelState();
}

class _HubCodePanelState extends State<HubCodePanel> {
  Timer? _reset;
  bool _copied = false;

  @override
  void dispose() {
    _reset?.cancel();
    super.dispose();
  }

  Future<void> _copy(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    setState(() => _copied = true);
    _reset?.cancel();
    _reset = Timer(const Duration(seconds: 2), () {
      if (mounted) setState(() => _copied = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: hubCodeLang,
      builder: (context, lang, _) {
        final text = widget.code.render(lang);
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
          Row(children: [
            const Expanded(child: Text('Code', style: Hub.label)),
            RaptorButton(
              label: _copied ? 'Copied' : 'Copy',
              icon: _copied ? RaptorIcons.check : RaptorIcons.copy,
              variant: RaptorButtonVariant.ghost,
              size: RaptorButtonSize.small,
              onPressed: () => _copy(text),
            ),
          ]),
          const SizedBox(height: 8),
          RaptorSegmentedControl<CodeLang>(
            segments: {for (final l in CodeLang.values) l: l.label},
            value: lang,
            onChanged: (l) => hubCodeLang.value = l,
            fullWidth: true,
            semanticLabel: 'Code language',
          ),
          const SizedBox(height: 10),
          HubCodeBlock(text),
          if (lang == CodeLang.reactNative) ...[
            const SizedBox(height: 8),
            const Text('There is no React Native package yet. This is its planned API: the same components and props as Flutter.', style: Hub.small),
          ],
        ]);
      },
    );
  }
}

/// Code on a light card, highlighted, scrolling sideways for long lines.
class HubCodeBlock extends StatelessWidget {
  const HubCodeBlock(this.code, {super.key});
  final String code;

  static const _style = TextStyle(fontFamily: 'monospace', fontSize: 12, height: 18 / 12, color: Hub.t1);
  static const _comment = TextStyle(color: Hub.t3, fontStyle: FontStyle.italic);
  static const _string = TextStyle(color: Hub.green);
  static const _literal = TextStyle(color: Hub.amber);
  static const _keyword = TextStyle(color: Color(0xFF7A3EC8));
  static const _type = TextStyle(color: Color(0xFF2F5DAE));

  static final _token = RegExp(
    r'(//[^\n]*)'
    r"""|('(?:[^'\\\n]|\\.)*'|"(?:[^"\\\n]|\\.)*")"""
    r'|\b(\d+(?:\.\d+)?|true|false|null)\b'
    r'|\b(import|from|const|final|for|in|return)\b'
    r'|\b([A-Z]\w*)',
  );

  /// Splits [code] into coloured spans: comments, strings, literals,
  /// keywords, then types and components.
  static List<TextSpan> highlight(String code) {
    final spans = <TextSpan>[];
    var at = 0;
    for (final m in _token.allMatches(code)) {
      if (m.start > at) spans.add(TextSpan(text: code.substring(at, m.start)));
      final style = m[1] != null
          ? _comment
          : m[2] != null
              ? _string
              : m[3] != null
                  ? _literal
                  : m[4] != null
                      ? _keyword
                      : _type;
      spans.add(TextSpan(text: m[0], style: style));
      at = m.end;
    }
    if (at < code.length) spans.add(TextSpan(text: code.substring(at)));
    return spans;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(color: Hub.s2, borderRadius: BorderRadius.circular(12), border: Border.all(color: Hub.line)),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.all(14),
        child: SelectableText.rich(TextSpan(style: _style, children: highlight(code))),
      ),
    );
  }
}
