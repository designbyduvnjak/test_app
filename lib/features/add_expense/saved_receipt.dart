import 'dart:async';
import 'dart:ui' show lerpDouble;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:raptor_ui/raptor_ui.dart';

import '../../core/models.dart';
import 'add_expense_format.dart';

/// Add expense step 3 (PRD ADD-6): the saved expense as a receipt over Home.
/// After a moment it tears along its perforation: the top half flies into
/// [target], Home's "Spent so far", and the stub falls away. A tap tears it
/// sooner.
///
/// Completes once the receipt is gone. That is when Home should count the
/// expense in, so the total goes up as the receipt lands.
Future<void> showSavedReceipt(
  BuildContext context, {
  required Expense expense,
  required DateTime now,
  Rect? Function()? target,
}) {
  return Navigator.of(context).push(PageRouteBuilder<void>(
    opaque: false,
    transitionDuration: Duration.zero,
    reverseTransitionDuration: Duration.zero,
    pageBuilder: (context, _, _) => SavedReceiptOverlay(expense: expense, now: now, target: target),
  ));
}

/// The dimmed screen, the receipt and its animation. Pops its route when
/// done; use [showSavedReceipt].
class SavedReceiptOverlay extends StatefulWidget {
  const SavedReceiptOverlay({super.key, required this.expense, required this.now, this.target});

  final Expense expense;

  /// For the Date row: "Today, 29 Nov".
  final DateTime now;

  /// Where the top half flies to, in global coordinates. Without one it
  /// flies off the top of the screen.
  final Rect? Function()? target;

  @override
  State<SavedReceiptOverlay> createState() => _SavedReceiptOverlayState();
}

class _SavedReceiptOverlayState extends State<SavedReceiptOverlay> with SingleTickerProviderStateMixin {
  static const _enter = Duration(milliseconds: 250);
  static const _hold = Duration(milliseconds: 1500);
  static const _tear = Duration(milliseconds: 350);
  static const _fly = Duration(milliseconds: 650);
  static final Duration _tearStart = _enter + _hold;
  static final Duration _flyStart = _tearStart + _tear;
  static final Duration _total = _flyStart + _fly;

  /// Figma: 192 from the top of an 844 pt screen, a little above centre.
  static const _placement = Alignment(0, -.2);

  /// How the halves part when the receipt tears.
  static const _tearLift = 4.0, _tearDrop = 10.0, _tearTilt = .05;

  /// The top half ends this small, inside the total.
  static const _landScale = .3;
  static const _fallTilt = .25;

  // Reduced motion is handled in build. Without preserve the controller
  // would also shorten the hold, and the receipt would only flash.
  late final _controller = AnimationController(vsync: this, duration: _total, animationBehavior: AnimationBehavior.preserve);
  final GlobalKey<State<StatefulWidget>> _topKey = GlobalKey();

  /// From the top half's centre to the target's, worked out as it takes off.
  Offset? _flyBy;
  var _started = false, _tore = false, _closed = false;

  double get _ms => _controller.value * _total.inMicroseconds / 1000;
  static double _msOf(Duration d) => d.inMicroseconds / 1000;

  @override
  void initState() {
    super.initState();
    _controller
      ..addListener(_tick)
      ..addStatusListener((s) {
        // animateTo also reports completed when it stops short of the end.
        if (s == AnimationStatus.completed && _controller.value == 1) _close();
      });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    // With a screen reader on, the receipt stays until it is tapped, so it
    // can be read out in full.
    if (MediaQuery.accessibleNavigationOf(context)) {
      _controller.animateTo(_msOf(_enter) / _msOf(_total));
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _tick() {
    if (!_tore && _ms >= _msOf(_tearStart)) {
      _tore = true;
      unawaited(HapticFeedback.lightImpact());
    }
    if (_flyBy == null && _ms >= _msOf(_flyStart)) _flyBy = _measureFlight();
  }

  Offset _measureFlight() {
    final box = _topKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return Offset.zero;
    final from = box.localToGlobal(box.size.center(Offset.zero)) - const Offset(0, _tearLift);
    final media = MediaQuery.of(context);
    final rect = widget.target?.call();
    // Home may be scrolled so the total is off screen: aim for the top edge.
    final to = rect == null
        ? Offset(media.size.width / 2, -box.size.height)
        : Offset(rect.center.dx, rect.center.dy.clamp(media.padding.top, media.size.height));
    return to - from;
  }

  void _tearNow() {
    if (_ms < _msOf(_tearStart)) _controller.forward(from: _msOf(_tearStart) / _msOf(_total));
  }

  void _close() {
    if (_closed || !mounted) return;
    _closed = true;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    final fall = MediaQuery.sizeOf(context).height * .5;
    final top = SavedReceiptTop(expense: widget.expense);
    final stub = SavedReceiptStub(expense: widget.expense, now: widget.now);

    return Material(
      type: MaterialType.transparency,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _tearNow,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            double phase(Duration start, Duration length) => ((_ms - _msOf(start)) / _msOf(length)).clamp(0.0, 1.0);
            final enter = Curves.easeOutCubic.transform(phase(Duration.zero, _enter));
            final flyT = phase(_flyStart, _fly);
            final away = Curves.easeIn.transform(flyT);
            // Reduced motion: no tearing or flying, the receipt just fades.
            final tear = still ? 0.0 : Curves.easeOutCubic.transform(phase(_tearStart, _tear));
            final fly = still ? 0.0 : Curves.easeInCubic.transform(flyT);

            final flyingTop = Transform.translate(
              offset: Offset(0, -_tearLift * tear) + (_flyBy ?? Offset.zero) * fly,
              child: Transform.scale(
                scale: lerpDouble(1, _landScale, fly),
                child: Opacity(opacity: 1 - (still ? away : const Interval(.55, 1).transform(flyT)), child: top),
              ),
            );
            final fallingStub = Transform.translate(
              offset: Offset(0, -SavedReceiptStub.overlap + _tearDrop * tear + (still ? 0 : fall * away)),
              child: Transform.rotate(
                angle: still ? 0 : _tearTilt * tear + _fallTilt * away,
                alignment: Alignment.topLeft,
                child: Opacity(opacity: 1 - away, child: stub),
              ),
            );

            return Stack(children: [
              Positioned.fill(child: ColoredBox(color: RaptorColors.scrim.withValues(alpha: RaptorColors.scrim.a * enter * (1 - away)))),
              SafeArea(
                child: Align(
                  alignment: _placement,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: RaptorSpace.s24),
                    child: Opacity(
                      opacity: enter,
                      child: Transform.translate(
                        offset: Offset(0, 16 * (1 - enter)),
                        child: Transform.scale(
                          scale: .96 + .04 * enter,
                          child: Semantics(
                            container: true,
                            liveRegion: true,
                            label: 'Expense saved',
                            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                              KeyedSubtree(key: _topKey, child: flyingTop),
                              fallingStub,
                            ]),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ]);
          },
        ),
      ),
    );
  }
}

/// Figma: Saved receipt, down to the perforation: category tile, amount,
/// store and description.
class SavedReceiptTop extends StatelessWidget {
  const SavedReceiptTop({super.key, required this.expense});

  final Expense expense;

  @override
  Widget build(BuildContext context) {
    final description = expense.description;
    return ClipPath(
      clipper: const _TicketClipper(notchAtTop: false),
      child: ColoredBox(
        color: RaptorColors.bgSurface,
        child: Padding(
          padding: const EdgeInsets.only(top: 28),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            RaptorCategoryTile(expense.category, size: RaptorCategoryTileSize.lg),
            const SizedBox(height: 14),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: _TicketClipper.inset),
              child: Column(children: [
                RaptorMoney(toKm(expense.amount), decimalsColor: RaptorColors.textPrimary, currencySize: 18),
                const SizedBox(height: RaptorSpace.s2),
                Text(
                  expense.storeName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: RaptorText.bodyMedium.copyWith(color: RaptorColors.textSecondary),
                ),
                if (description != null) ...[
                  const SizedBox(height: RaptorSpace.s2),
                  // Figma draws this in #8C9199, which is not a token; tertiary
                  // is the nearest.
                  Text(
                    description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: RaptorText.subheadline.copyWith(color: RaptorColors.textTertiary),
                  ),
                ],
              ]),
            ),
            // 20 under the text, then the upper half of Figma's 20 px tear line.
            const SizedBox(height: RaptorSpace.s20 + _TicketClipper.notch),
          ]),
        ),
      ),
    );
  }
}

/// Figma: Saved receipt, from the perforation down: Date, Paid with,
/// Paid by and Category.
class SavedReceiptStub extends StatelessWidget {
  const SavedReceiptStub({super.key, required this.expense, required this.now});

  final Expense expense;
  final DateTime now;

  /// Drawn this far over the top half, so no hairline shows between the
  /// halves. The perforation on its first row then sits where Figma has it.
  static const overlap = 1.0;

  @override
  Widget build(BuildContext context) {
    return ClipPath(
      clipper: const _TicketClipper(notchAtTop: true),
      child: ColoredBox(
        color: RaptorColors.bgSurface,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(_TicketClipper.inset, 0, _TicketClipper.inset, RaptorSpace.s16),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const RaptorDashedLine(),
            // The lower half of Figma's tear line, then the details' 8 top padding.
            const SizedBox(height: _TicketClipper.notch + RaptorSpace.s8),
            _row('Date', AddExpenseFormat.receiptDate(expense.date, now)),
            _row('Paid with', expense.method.label),
            _row('Paid by', expense.paidBy.name),
            _row('Category', expense.category.label),
          ]),
        ),
      ),
    );
  }

  Widget _row(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(children: [
          Text(label, style: RaptorText.subheadline.copyWith(color: RaptorColors.textSecondary)),
          const SizedBox(width: RaptorSpace.s16),
          Expanded(
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.end,
              style: RaptorText.subheadlineMedium.copyWith(color: RaptorColors.textPrimary),
            ),
          ),
        ]),
      );
}

/// One half of the receipt: sheet-radius corners on the outer side and half
/// of each round notch where the halves meet.
class _TicketClipper extends CustomClipper<Path> {
  const _TicketClipper({required this.notchAtTop});

  /// The stub has its notches at the top, the top half at the bottom.
  final bool notchAtTop;

  /// Notch radius, and half the height of Figma's tear line.
  static const notch = 10.0;

  /// Text and the perforation keep this far from the sides.
  static const inset = 22.0;

  @override
  Path getClip(Size size) {
    const r = Radius.circular(RaptorRadius.sheet);
    final rect = Offset.zero & size;
    final card = Path()
      ..addRRect(notchAtTop
          ? RRect.fromRectAndCorners(rect, bottomLeft: r, bottomRight: r)
          : RRect.fromRectAndCorners(rect, topLeft: r, topRight: r));
    final y = notchAtTop ? 0.0 : size.height;
    final notches = Path()
      ..addOval(Rect.fromCircle(center: Offset(0, y), radius: notch))
      ..addOval(Rect.fromCircle(center: Offset(size.width, y), radius: notch));
    return Path.combine(PathOperation.difference, card, notches);
  }

  @override
  bool shouldReclip(_TicketClipper oldClipper) => oldClipper.notchAtTop != notchAtTop;
}
