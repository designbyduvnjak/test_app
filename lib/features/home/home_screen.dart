import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:raptor_ui/raptor_ui.dart';

import '../../core/models.dart';
import 'home_format.dart';
import 'home_summary.dart';

/// Figma: App screens / Home. This month's spending, what is left, the latest
/// purchases, unpaid bills and where the money went. + opens the Add menu.
///
/// Built only from raptor_ui components and tokens. The screen has no data
/// of its own: pass a [HomeSummary] and handle the callbacks.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.summary,
    required this.profileInitial,
    this.hasNotifications = false,
    this.onTab,
    this.onProfile,
    this.onNotifications,
    this.onExpense,
    this.onBill,
    this.onSeeAllExpenses,
    this.onSeeAllBills,
    this.onSeeInsights,
    this.onScanReceipt,
    this.onAddManually,
    this.spentTarget,
  });

  final HomeSummary summary;

  /// Current user's initial, top left.
  final String profileInitial;

  /// Unread dot on the bell.
  final bool hasNotifications;

  final ValueChanged<RaptorTab>? onTab;

  /// Opens Settings (PRD HOME-1).
  final VoidCallback? onProfile;
  final VoidCallback? onNotifications;

  /// Opens Expense details (PRD HOME-4).
  final ValueChanged<Expense>? onExpense;
  final ValueChanged<Bill>? onBill;
  final VoidCallback? onSeeAllExpenses;
  final VoidCallback? onSeeAllBills;
  final VoidCallback? onSeeInsights;

  /// Opens the camera.
  final VoidCallback? onScanReceipt;

  /// Starts Add expense at step 1.
  final VoidCallback? onAddManually;

  /// Put on the "Spent so far" amount, so a saved receipt can fly into it
  /// (Add expense step 3).
  final GlobalKey? spentTarget;

  /// How long the Spending card takes to count to a new total.
  static const countDuration = Duration(milliseconds: 700);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _addOpen = false;

  /// The nav reaches this far into the home-indicator inset. Figma: 24 from
  /// the bottom edge on a phone with a 34 pt inset.
  static const _navIntoInset = 10.0;

  /// Space between the Add menu and the nav.
  static const _menuGap = 10.0;

  /// Space between the end of the content and the top of the nav.
  static const _contentClearance = 28.0;

  void _toggleAdd() => setState(() => _addOpen = !_addOpen);
  void _closeAdd() => setState(() => _addOpen = false);

  void _choose(VoidCallback? action) {
    _closeAdd();
    action?.call();
  }

  @override
  Widget build(BuildContext context) {
    final safeBottom = MediaQuery.paddingOf(context).bottom;
    // Lift the nav off the edge only as far as the home indicator needs.
    final navLift = math.max<double>(0, safeBottom - _navIntoInset - RaptorBottomNav.bottomMargin);
    final navTop = navLift + RaptorBottomNav.bottomMargin + RaptorBottomNav.height;

    return PopScope(
      canPop: !_addOpen,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _closeAdd();
      },
      child: CallbackShortcuts(
        bindings: {if (_addOpen) const SingleActivator(LogicalKeyboardKey.escape): _closeAdd},
        child: Scaffold(
          backgroundColor: RaptorColors.bgSurface,
          body: Stack(children: [
            SafeArea(
              bottom: false,
              child: _HomeContent(widget: widget, bottomPadding: navTop + _contentClearance),
            ),
            const Positioned(left: 0, right: 0, bottom: 0, child: RaptorBottomFade()),
            Positioned.fill(
              child: AnimatedSwitcher(
                duration: RaptorMotion.fast,
                child: _addOpen
                    ? _AddMenuLayer(
                        key: const ValueKey('add-menu'),
                        bottom: navTop + _menuGap,
                        onDismiss: _closeAdd,
                        onScanReceipt: () => _choose(widget.onScanReceipt),
                        onAddManually: () => _choose(widget.onAddManually),
                      )
                    : const SizedBox.shrink(),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: navLift,
              child: RaptorBottomNav(
                current: RaptorTab.home,
                addOpen: _addOpen,
                onAdd: _toggleAdd,
                onTab: (tab) {
                  _closeAdd();
                  if (tab != RaptorTab.home) widget.onTab?.call(tab);
                },
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

/// The scrolling page under the nav.
class _HomeContent extends StatelessWidget {
  const _HomeContent({required this.widget, required this.bottomPadding});

  final HomeScreen widget;
  final double bottomPadding;

  /// Where RaptorSpendingCard draws the "Spent so far" amount: its 20 top
  /// padding, the readout's 100 and the 18 px label above the amount.
  static const double _spentTop = 20.0 + 100 + 18;

  @override
  Widget build(BuildContext context) {
    final s = widget.summary;
    final unpaid = s.bills.where((b) => b.status != RaptorBillStatus.paid).toList();
    final paid = s.bills.where((b) => b.status == RaptorBillStatus.paid).toList();

    return ListView(
      padding: EdgeInsets.fromLTRB(RaptorSpace.s16, 0, RaptorSpace.s16, bottomPadding),
      children: [
        RaptorTopBar(
          subtitle: 'Your household',
          title: HomeFormat.headerDate(s.today),
          profileInitial: widget.profileInitial,
          hasNotifications: widget.hasNotifications,
          onProfile: widget.onProfile,
          onNotifications: widget.onNotifications,
        ),
        const SizedBox(height: RaptorSpace.s20),
        Stack(children: [
          // A new total is counted up to, e.g. as a saved receipt lands in it.
          TweenAnimationBuilder<double>(
            tween: Tween(end: toKm(s.spent)),
            duration: HomeScreen.countDuration,
            curve: Curves.easeOutCubic,
            builder: (context, spent, _) => RaptorSpendingCard(
              month: HomeFormat.month(s.today),
              spent: spent,
              plan: toKm(s.plan),
              daysLeft: s.daysToGo,
            ),
          ),
          if (widget.spentTarget != null)
            Positioned(
              left: 0,
              right: 0,
              top: _spentTop,
              height: RaptorText.displayHero.fontSize! * RaptorText.displayHero.height!,
              child: IgnorePointer(child: SizedBox(key: widget.spentTarget)),
            ),
        ]),
        _Section(
          title: 'Recent purchases',
          onAction: s.recent.isEmpty ? null : widget.onSeeAllExpenses,
          child: s.recent.isEmpty
              ? const _EmptyNote('No purchases yet. Tap + to add the first one.')
              : Column(children: [
                  for (final e in s.recent)
                    RaptorExpenseRow(
                      category: e.category,
                      title: e.storeName,
                      person: e.paidBy.name,
                      method: e.method.label,
                      amount: toKm(e.amount),
                      time: HomeFormat.expenseTime(e.date, s.today),
                      showDivider: false,
                      onTap: widget.onExpense == null ? null : () => widget.onExpense!(e),
                    ),
                ]),
        ),
        if (s.bills.isNotEmpty)
          _Section(
            title: 'Bills',
            onAction: widget.onSeeAllBills,
            child: Column(children: [
              for (final b in unpaid) _billRow(b),
              if (unpaid.isNotEmpty && paid.isNotEmpty)
                const SizedBox(height: RaptorSpace.s8, child: Center(child: RaptorDashedLine())),
              for (final b in paid) _billRow(b),
            ]),
          ),
        // Nothing spent this month yet: there is nothing to break down.
        if (s.breakdown.isNotEmpty)
          _Section(
            title: 'Where your money went',
            onAction: widget.onSeeInsights,
            gap: RaptorSpace.s12,
            child: RaptorCategoryBreakdown(slices: [
              for (final slice in s.breakdown) RaptorBreakdownSlice(label: HomeFormat.sliceLabel(slice), amount: toKm(slice.amount)),
            ]),
          ),
      ],
    );
  }

  Widget _billRow(HomeBill b) => RaptorBillDueRow(
        name: b.bill.name,
        amount: toKm(b.bill.amount),
        statusText: HomeFormat.billStatus(b),
        dueDate: b.bill.dueDate,
        status: b.status,
        onTap: widget.onBill == null ? null : () => widget.onBill!(b.bill),
      );
}

/// A Home section: 32 above the title, then the header and its content.
class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child, this.onAction, this.gap = RaptorSpace.s2});

  final String title;
  final Widget child;
  final VoidCallback? onAction;

  /// Between the header's 32 px line and the content.
  final double gap;

  /// With a link, the header grows to the 44 px hit area; this much of it
  /// sits above and below the 32 px line.
  static const double _linkInset = (RaptorSize.minTarget - RaptorSize.controlSm) / 2;

  @override
  Widget build(BuildContext context) {
    final inset = onAction == null ? 0.0 : _linkInset;
    // The header is laid over the top of the content, so the lower part of
    // the link's hit area overlaps the content's own top padding and the
    // spacing stays as drawn.
    return Padding(
      padding: EdgeInsets.only(top: RaptorSpace.s32 - inset),
      child: Stack(children: [
        Padding(padding: EdgeInsets.only(top: inset + RaptorSize.controlSm + gap), child: child),
        Positioned(left: 0, right: 0, top: 0, child: RaptorSectionHeader(title: title, onAction: onAction)),
      ]),
    );
  }
}

// TODO(product): empty-state copy is not designed yet.
class _EmptyNote extends StatelessWidget {
  const _EmptyNote(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: RaptorSpace.s12),
        child: Text(text, style: RaptorText.subheadline.copyWith(color: RaptorColors.textSecondary)),
      );
}

/// White veil over the screen and the Add menu above the nav. A tap outside
/// the menu closes it; the nav stays usable so × closes it too.
class _AddMenuLayer extends StatelessWidget {
  const _AddMenuLayer({
    super.key,
    required this.bottom,
    required this.onDismiss,
    required this.onScanReceipt,
    required this.onAddManually,
  });

  final double bottom;
  final VoidCallback onDismiss;
  final VoidCallback onScanReceipt;
  final VoidCallback onAddManually;

  @override
  Widget build(BuildContext context) {
    return Stack(children: [
      Positioned.fill(
        child: BlockSemantics(
          child: Semantics(
            label: 'Close menu',
            button: true,
            onTap: onDismiss,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onDismiss,
              child: const ColoredBox(color: RaptorColors.veil),
            ),
          ),
        ),
      ),
      Positioned(
        left: RaptorSpace.s12,
        right: RaptorSpace.s12,
        bottom: bottom,
        child: Center(
          child: RaptorAddMenu(items: [
            RaptorAddMenuItem(
              icon: RaptorIcons.camera,
              title: 'Scan receipt',
              help: 'Take a photo, the items are read for you',
              onTap: onScanReceipt,
            ),
            RaptorAddMenuItem(
              icon: RaptorIcons.pen,
              title: 'Add manually',
              help: 'Type the amount and pick a category',
              onTap: onAddManually,
            ),
          ]),
        ),
      ),
    ]);
  }
}
