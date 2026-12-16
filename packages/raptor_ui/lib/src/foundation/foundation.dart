import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../tokens/colors.dart';
import '../tokens/layout.dart';

// ---------------------------------------------------------------------------
// Pressable: tap, keyboard activation, hover, pressed and focus states.
// Every interactive Raptor component is built on this, so behaviour is
// the same everywhere.
// ---------------------------------------------------------------------------

typedef PressableBuilder = Widget Function(BuildContext context, Set<WidgetState> states);

class RaptorPressable extends StatefulWidget {
  const RaptorPressable({
    super.key,
    required this.builder,
    this.onTap,
    this.semanticLabel,
    this.isButton = true,
    this.selected,
    this.focusNode,
  });

  final PressableBuilder builder;
  final VoidCallback? onTap;
  final String? semanticLabel;
  final bool isButton;
  final bool? selected;
  final FocusNode? focusNode;

  @override
  State<RaptorPressable> createState() => _RaptorPressableState();
}

class _RaptorPressableState extends State<RaptorPressable> {
  bool _hover = false, _pressed = false, _focus = false;

  bool get _enabled => widget.onTap != null;

  Set<WidgetState> get _states => {
        if (!_enabled) WidgetState.disabled,
        if (_hover && _enabled) WidgetState.hovered,
        if (_pressed && _enabled) WidgetState.pressed,
        if (_focus && _enabled) WidgetState.focused,
        if (widget.selected ?? false) WidgetState.selected,
      };

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: widget.isButton,
      enabled: _enabled,
      selected: widget.selected,
      label: widget.semanticLabel,
      child: FocusableActionDetector(
        enabled: _enabled,
        focusNode: widget.focusNode,
        mouseCursor: _enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
        onShowFocusHighlight: (v) => setState(() => _focus = v),
        onShowHoverHighlight: (v) => setState(() => _hover = v),
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) {
            widget.onTap?.call();
            return null;
          }),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: _enabled ? (_) => setState(() => _pressed = true) : null,
          onTapUp: _enabled ? (_) => setState(() => _pressed = false) : null,
          onTapCancel: _enabled ? () => setState(() => _pressed = false) : null,
          onTap: widget.onTap,
          child: widget.builder(context, _states),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Dashed borders and lines (Tag, receipt dividers, pending avatar).
// ---------------------------------------------------------------------------

class DashedBorderPainter extends CustomPainter {
  const DashedBorderPainter({required this.color, this.radius = 0, this.strokeWidth = 1, this.dash = 4, this.gap = 3});

  final Color color;
  final double radius, strokeWidth, dash, gap;

  @override
  void paint(Canvas canvas, Size size) {
    final r = math.min(radius, size.shortestSide / 2);
    final rect = Offset(strokeWidth / 2, strokeWidth / 2) & Size(size.width - strokeWidth, size.height - strokeWidth);
    final path = Path()..addRRect(RRect.fromRectAndRadius(rect, Radius.circular(r)));
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    for (final metric in path.computeMetrics()) {
      var d = 0.0;
      while (d < metric.length) {
        canvas.drawPath(metric.extractPath(d, math.min(d + dash, metric.length)), paint);
        d += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(DashedBorderPainter old) => old.color != color || old.radius != radius;
}

class RaptorDashedLine extends StatelessWidget {
  const RaptorDashedLine({super.key, this.color = RaptorColors.borderDashed, this.vertical = false});
  final Color color;
  final bool vertical;

  @override
  Widget build(BuildContext context) => CustomPaint(
        size: vertical ? const Size(1, double.infinity) : const Size(double.infinity, 1),
        painter: _DashedLinePainter(color, vertical),
      );
}

class _DashedLinePainter extends CustomPainter {
  _DashedLinePainter(this.color, this.vertical);
  final Color color;
  final bool vertical;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..strokeWidth = 1;
    final len = vertical ? size.height : size.width;
    for (var d = 0.0; d < len; d += 7) {
      final e = math.min(d + 4, len);
      canvas.drawLine(vertical ? Offset(0.5, d) : Offset(d, 0.5), vertical ? Offset(0.5, e) : Offset(e, 0.5), p);
    }
  }

  @override
  bool shouldRepaint(_DashedLinePainter old) => old.color != color;
}

// ---------------------------------------------------------------------------
// Spinner
// ---------------------------------------------------------------------------

class RaptorSpinner extends StatefulWidget {
  const RaptorSpinner({super.key, this.size = 16, this.color = RaptorColors.textPrimary});
  final double size;
  final Color color;

  @override
  State<RaptorSpinner> createState() => _RaptorSpinnerState();
}

class _RaptorSpinnerState extends State<RaptorSpinner> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 700))..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
        label: 'Loading',
        child: RotationTransition(
          turns: _c,
          child: CustomPaint(size: Size.square(widget.size), painter: _SpinPainter(widget.color)),
        ),
      );
}

class _SpinPainter extends CustomPainter {
  _SpinPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawArc(
      Offset.zero & size,
      0,
      math.pi * 1.5,
      false,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(_SpinPainter old) => old.color != color;
}

// ---------------------------------------------------------------------------
// Popover: a panel anchored under a widget (Dropdown list, ⋯ menu).
// ---------------------------------------------------------------------------

class RaptorPopover extends StatefulWidget {
  const RaptorPopover({
    super.key,
    required this.open,
    required this.onDismiss,
    required this.child,
    required this.popover,
    this.gap = RaptorSpace.s6,
    this.alignEnd = false,
    this.matchWidth = false,
  });

  final bool open;
  final VoidCallback onDismiss;
  final Widget child;
  final Widget popover;
  final double gap;
  final bool alignEnd;

  /// Make the popover as wide as the anchor (Dropdown).
  final bool matchWidth;

  @override
  State<RaptorPopover> createState() => _RaptorPopoverState();
}

class _RaptorPopoverState extends State<RaptorPopover> {
  final _controller = OverlayPortalController();
  final _link = LayerLink();
  final GlobalKey<State<StatefulWidget>> _anchorKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    // The overlay child is always attached; it renders nothing while closed.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _controller.show();
    });
  }

  @override
  Widget build(BuildContext context) {
    return OverlayPortal(
      controller: _controller,
      overlayChildBuilder: (context) {
        if (!widget.open) return const SizedBox.shrink();
        final box = _anchorKey.currentContext?.findRenderObject() as RenderBox?;
        final width = widget.matchWidth && box != null && box.hasSize ? box.size.width : null;
        return Stack(children: [
          Positioned.fill(
            child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: widget.onDismiss),
          ),
          Positioned(
            left: 0,
            top: 0,
            child: CompositedTransformFollower(
              link: _link,
              showWhenUnlinked: false,
              targetAnchor: widget.alignEnd ? Alignment.bottomRight : Alignment.bottomLeft,
              followerAnchor: widget.alignEnd ? Alignment.topRight : Alignment.topLeft,
              offset: Offset(0, widget.gap),
              child: CallbackShortcuts(
                bindings: {const SingleActivator(LogicalKeyboardKey.escape): widget.onDismiss},
                child: SizedBox(width: width, child: widget.popover),
              ),
            ),
          ),
        ]);
      },
      child: CompositedTransformTarget(link: _link, child: KeyedSubtree(key: _anchorKey, child: widget.child)),
    );
  }
}

// ---------------------------------------------------------------------------
// Money formatting: dot for decimals, comma for thousands, KM after.
// ---------------------------------------------------------------------------

abstract final class RaptorFormat {
  /// (integer part with thousands separators, ".xx")
  static (String, String) split(double amount) {
    final fixed = amount.abs().toStringAsFixed(2).split('.');
    final digits = fixed[0];
    final buf = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buf.write(',');
      buf.write(digits[i]);
    }
    return ('${amount < 0 ? '−' : ''}$buf', '.${fixed[1]}');
  }

  /// "1,284.60 KM"
  static String km(double amount) {
    final (i, d) = split(amount);
    return '$i$d KM';
  }
}
