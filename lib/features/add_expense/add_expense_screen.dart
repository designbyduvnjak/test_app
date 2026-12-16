import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:raptor_ui/raptor_ui.dart';

import '../../core/models.dart';
import 'add_expense_format.dart';
import 'add_expense_rules.dart';

/// Figma: Add expense, steps 1 and 2. Step 1 takes the amount, how it was
/// paid, who paid and the day; step 2 the store, an optional description and
/// the category. Step 3, the saved receipt, shows over Home (saved_receipt.dart).
///
/// Built from raptor_ui components and tokens. The screen keeps what was
/// typed while moving between the steps; it hands the finished expense to
/// [onSave] and saves nothing itself.
class AddExpenseScreen extends StatefulWidget {
  const AddExpenseScreen({
    super.key,
    required this.now,
    required this.members,
    required this.currentUser,
    required this.categories,
    required this.onSave,
    required this.onClose,
    this.method = PaymentMethod.cash,
  });

  /// Today, and the time the expense is saved at.
  final DateTime now;

  /// Who can pay. With one member there is nothing to choose, so the Paid by
  /// switch is hidden.
  final List<Member> members;

  /// Paid by starts on this member (PRD ADD-2).
  final Member currentUser;

  /// Step 2's chips, in order. The first one starts selected.
  final List<RaptorCategory> categories;

  /// Paid with starts on this method: the one used last (PRD ADD-2).
  final PaymentMethod method;

  final ValueChanged<Expense> onSave;

  /// Leaves the flow without saving.
  final VoidCallback onClose;

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

enum _Step { amount, details }

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  /// Figma, on an 844 pt phone: 73 above the amount and 45 under the
  /// toggles. Other heights share the free space in the same ratio.
  static const _aboveAmount = 73, _belowToggles = 45;

  final _amount = RaptorAmountController();
  final _store = TextEditingController();
  final _note = TextEditingController();
  final _noteFocus = FocusNode();

  _Step _step = _Step.amount;
  var _saving = false;
  late PaymentMethod _method = widget.method;
  late Member _paidBy = widget.currentUser;
  late DateTime _day = DateUtils.dateOnly(widget.now);
  late RaptorCategory _category = widget.categories.first;

  Fening get _fening => AddExpenseRules.parseAmount(_amount.value);

  /// Something would be lost by leaving now.
  bool get _hasInput => _fening > 0 || _store.text.trim().isNotEmpty || _note.text.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    _amount.addListener(_changed);
    _store.addListener(_changed);
    _note.addListener(_changed);
  }

  void _changed() => setState(() {});

  @override
  void dispose() {
    _amount.dispose();
    _store.dispose();
    _note.dispose();
    _noteFocus.dispose();
    super.dispose();
  }

  /// Step 2 goes back to step 1. Step 1 leaves, asking first if something
  /// was entered (PRD §1.3: dialogs only when changes would be lost).
  Future<void> _back() async {
    if (_step == _Step.details) {
      setState(() => _step = _Step.amount);
      return;
    }
    if (_hasInput) {
      final discard = await showRaptorConfirm(
        context,
        title: 'Discard this expense?',
        message: 'It isn’t saved yet. If you close now, it’s lost.',
        confirmLabel: 'Discard expense',
        cancelLabel: 'Keep editing',
      );
      if (!discard || !mounted) return;
    }
    widget.onClose();
  }

  /// Past dates only (PRD ADD-3).
  Future<void> _pickDay() async {
    final today = DateUtils.dateOnly(widget.now);
    final picked = await showDatePicker(
      context: context,
      initialDate: _day,
      firstDate: DateTime(today.year - 1, today.month, today.day),
      lastDate: today,
      helpText: 'Date of the expense',
    );
    if (picked != null && mounted) setState(() => _day = picked);
  }

  void _save() {
    if (_saving) return;
    _saving = true;
    widget.onSave(AddExpenseRules.build(
      amount: _fening,
      method: _method,
      paidBy: _paidBy,
      day: _day,
      now: widget.now,
      storeName: _store.text,
      description: _note.text,
      category: _category,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _step == _Step.amount && !_hasInput,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_back());
      },
      child: Scaffold(
        backgroundColor: RaptorColors.bgSurface,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: RaptorSpace.s16),
            child: AnimatedSwitcher(
              duration: RaptorMotion.medium,
              layoutBuilder: (current, previous) => Stack(fit: StackFit.expand, children: [...previous, ?current]),
              child: switch (_step) {
                _Step.amount => KeyedSubtree(key: const ValueKey(_Step.amount), child: _amountStep()),
                _Step.details => KeyedSubtree(key: const ValueKey(_Step.details), child: _detailsStep()),
              },
            ),
          ),
        ),
      ),
    );
  }

  /// Figma: Add expense / Step 1 – Enter amount.
  Widget _amountStep() {
    final members = widget.members;
    return Column(children: [
      RaptorFlowBar(
        title: 'Add new expense',
        onBack: _back,
        action: RaptorButton(
          label: AddExpenseFormat.dateButton(_day, widget.now),
          icon: RaptorIcons.calendar,
          size: RaptorButtonSize.small,
          variant: RaptorButtonVariant.secondary,
          onPressed: _pickDay,
        ),
      ),
      const Spacer(flex: _aboveAmount),
      RaptorAmountDisplay(value: _amount.value),
      const SizedBox(height: RaptorSpace.s40),
      Wrap(
        alignment: WrapAlignment.center,
        spacing: RaptorSpace.s8,
        runSpacing: RaptorSpace.s8,
        children: [
          RaptorSegmentedControl<PaymentMethod>(
            pill: true,
            semanticLabel: 'Paid with',
            segments: {for (final m in PaymentMethod.values) m: m.label},
            value: _method,
            onChanged: (m) => setState(() => _method = m),
          ),
          if (members.length > 1)
            RaptorSegmentedControl<String>(
              pill: true,
              semanticLabel: 'Paid by',
              segments: {for (final m in members) m.id: m.name},
              value: _paidBy.id,
              onChanged: (id) => setState(() => _paidBy = members.firstWhere((m) => m.id == id)),
            ),
        ],
      ),
      const Spacer(flex: _belowToggles),
      RaptorButton(
        label: 'Continue',
        fullWidth: true,
        onPressed: AddExpenseRules.canContinue(_fening) ? () => setState(() => _step = _Step.details) : null,
      ),
      const SizedBox(height: RaptorSpace.s12),
      // As wide as Continue: four equal chips with 8 between them.
      Row(children: [
        for (final (i, q) in AddExpenseRules.quickAmounts.indexed) ...[
          if (i > 0) const SizedBox(width: RaptorSpace.s8),
          Expanded(
            child: RaptorChip(
              label: '$q KM',
              variant: RaptorChipVariant.box,
              size: RaptorChipSize.large,
              selected: _amount.value == '$q',
              onTap: () => _amount.set(q),
            ),
          ),
        ],
      ]),
      const SizedBox(height: RaptorSpace.s20),
      RaptorKeypad(onKey: _amount.press),
      const SizedBox(height: RaptorSpace.s24),
    ]);
  }

  /// Figma: Add expense / Step 2 – Enter details.
  Widget _detailsStep() {
    return Column(children: [
      RaptorFlowBar(title: 'Add new expense', onBack: _back),
      Expanded(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(top: RaptorSpace.s40, bottom: RaptorSpace.s24),
          child: Column(children: [
            Text(RaptorFormat.km(toKm(_fening)), style: RaptorText.labelChip.copyWith(color: RaptorColors.textTertiary)),
            const SizedBox(height: RaptorSpace.s8),
            _InlineField(
              controller: _store,
              placeholder: 'Store name',
              style: RaptorText.title1,
              color: RaptorColors.textPrimary,
              caretHeight: 24,
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              onSubmitted: (_) => _noteFocus.requestFocus(),
            ),
            const SizedBox(height: RaptorSpace.s4),
            _InlineField(
              controller: _note,
              focusNode: _noteFocus,
              placeholder: 'Add description: milk, bread, eggs, etc.',
              style: RaptorText.callout,
              color: RaptorColors.textBody,
              caretHeight: 19,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
            ),
            const SizedBox(height: RaptorSpace.s48),
            // The category is always set: the first one starts selected.
            RaptorCategoryPicker(
              value: _category,
              categories: widget.categories,
              onChanged: (c) => setState(() => _category = c),
            ),
            const SizedBox(height: RaptorSpace.s24),
            RaptorButton(
              label: 'Save expense',
              fullWidth: true,
              onPressed: AddExpenseRules.canSave(_store.text) ? _save : null,
            ),
          ]),
        ),
      ),
    ]);
  }
}

/// A borderless field centred on the screen and only as wide as its text,
/// with the placeholder right after the caret. Figma: Store name and
/// "Add description" on step 2.
class _InlineField extends StatelessWidget {
  const _InlineField({
    required this.controller,
    required this.placeholder,
    required this.style,
    required this.color,
    required this.caretHeight,
    this.focusNode,
    this.autofocus = false,
    this.textCapitalization = TextCapitalization.none,
    this.textInputAction,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final String placeholder;
  final TextStyle style;

  /// Colour of the typed text. The placeholder is always tertiary.
  final Color color;

  /// Figma: the caret is a little shorter than the line.
  final double caretHeight;
  final FocusNode? focusNode;
  final bool autofocus;
  final TextCapitalization textCapitalization;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;

  /// The 2 px caret and the 2 px gap after it.
  static const _caretRoom = 4.0;

  @override
  Widget build(BuildContext context) {
    // The Material theme adds letter spacing to styles that don't set it,
    // which would make the text wider than measured here.
    final style = this.style.copyWith(letterSpacing: this.style.letterSpacing ?? 0);
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => LayoutBuilder(builder: (context, constraints) {
        final empty = controller.text.isEmpty;
        final painter = TextPainter(
          text: TextSpan(text: empty ? placeholder : controller.text, style: style),
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
          maxLines: 1,
        )..layout();
        final width = math.min(constraints.maxWidth, painter.width + _caretRoom);
        painter.dispose();
        return SizedBox(
          width: width,
          child: Stack(children: [
            if (empty)
              Positioned(
                left: _caretRoom,
                right: 0,
                child: IgnorePointer(
                  child: ExcludeSemantics(
                    child: Text(
                      placeholder,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: style.copyWith(color: RaptorColors.textTertiary),
                    ),
                  ),
                ),
              ),
            TextField(
              controller: controller,
              focusNode: focusNode,
              autofocus: autofocus,
              textCapitalization: textCapitalization,
              textInputAction: textInputAction,
              onSubmitted: onSubmitted,
              style: style.copyWith(color: color),
              cursorWidth: 2,
              cursorHeight: caretHeight,
              cursorRadius: const Radius.circular(1),
              cursorColor: RaptorColors.borderFocus,
              // The hint is drawn above, after the caret; this one is only
              // for screen readers.
              decoration: InputDecoration.collapsed(
                hintText: placeholder,
                hintStyle: style.copyWith(color: const Color(0x00000000)),
              ),
            ),
          ]),
        );
      }),
    );
  }
}
