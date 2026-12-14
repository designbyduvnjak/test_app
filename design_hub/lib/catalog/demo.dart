import 'package:material_ui/material_ui.dart';

/// Holds one piece of state so an example is interactive (tap a chip, type
/// on the keypad) without each example needing its own StatefulWidget.
class StateDemo<T> extends StatefulWidget {
  const StateDemo(this.initial, this.builder, {super.key});

  final T initial;
  final Widget Function(BuildContext context, T value, ValueChanged<T> set) builder;

  @override
  State<StateDemo<T>> createState() => _StateDemoState<T>();
}

class _StateDemoState<T> extends State<StateDemo<T>> {
  late T _value = widget.initial;

  @override
  Widget build(BuildContext context) => widget.builder(context, _value, (v) => setState(() => _value = v));
}

/// Sample data used across examples, matching the HTML file.
abstract final class Sample {
  static const people = ['Zejneba', 'Amer'];
  static const methods = ['Cash', 'Card'];
}

/// Fixed-width column so mobile components show at phone width.
class Phone extends StatelessWidget {
  const Phone({super.key, required this.child, this.width = 358});
  final Widget child;
  final double width;

  @override
  Widget build(BuildContext context) => ConstrainedBox(constraints: BoxConstraints(maxWidth: width), child: child);
}
