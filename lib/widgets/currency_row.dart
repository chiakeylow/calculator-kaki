import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';

import '../app_theme.dart';
import '../models/currency.dart';
import '../utils/amount_format.dart';
import 'brand_dot.dart';

/// A currency and its amount. Swipe left a little for Pin and Delete.
class CurrencyRow extends StatefulWidget {
  const CurrencyRow({
    required this.currency,
    required this.amount,
    required this.isActive,
    required this.isPinned,
    required this.isOpen,
    required this.canDelete,
    required this.onActivate,
    required this.onChanged,
    required this.onOpenChanged,
    required this.onHistory,
    required this.onPin,
    required this.onDelete,
    super.key,
  });

  final Currency currency;
  final String amount;
  final bool isActive;
  final bool isPinned;

  /// Whether Pin and Delete are showing. The page keeps only one row open.
  final bool isOpen;
  final bool canDelete;

  final VoidCallback onActivate;
  final ValueChanged<String> onChanged;
  final ValueChanged<bool> onOpenChanged;
  final VoidCallback onHistory;
  final VoidCallback onPin;
  final VoidCallback onDelete;

  @override
  State<CurrencyRow> createState() => _CurrencyRowState();
}

class _CurrencyRowState extends State<CurrencyRow>
    with SingleTickerProviderStateMixin {
  static const _buttonWidth = 84.0;
  static const _flingSpeed = 300.0;

  late final AnimationController _slide;
  late final TextEditingController _text;
  late final FocusNode _focus;

  double get _actionsWidth =>
      widget.canDelete ? _buttonWidth * 2 : _buttonWidth;

  @override
  void initState() {
    super.initState();
    _slide = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 140),
      value: widget.isOpen ? 1 : 0,
    );
    _text = TextEditingController(text: widget.amount);
    _focus = FocusNode()..addListener(_onFocusChanged);
  }

  @override
  void didUpdateWidget(CurrencyRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isOpen != widget.isOpen) _settle(isOpen: widget.isOpen);
    if (_text.text != widget.amount) {
      _text.value = TextEditingValue(
        text: widget.amount,
        selection: TextSelection.collapsed(offset: widget.amount.length),
      );
    }
  }

  @override
  void dispose() {
    _slide.dispose();
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _onFocusChanged() {
    if (!mounted) return;
    if (_focus.hasFocus && !widget.isActive) widget.onActivate();
    setState(() {});
  }

  void _startEditing() {
    if (widget.isOpen) {
      widget.onOpenChanged(false);
      return;
    }
    widget.onActivate();
    _focus.requestFocus();
    // Select everything, so typing replaces the old amount.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _text.selection =
          TextSelection(baseOffset: 0, extentOffset: _text.text.length);
    });
  }

  void _settle({required bool isOpen}) {
    _slide.animateTo(isOpen ? 1 : 0, curve: Curves.easeOut);
  }

  void _onDragUpdate(DragUpdateDetails details) {
    _slide.value -= (details.primaryDelta ?? 0) / _actionsWidth;
  }

  void _onDragEnd(DragEndDetails details) {
    final speed = details.primaryVelocity ?? 0;
    final bool isOpen;
    if (speed.abs() > _flingSpeed) {
      isOpen = speed < 0;
    } else {
      // A short swipe is enough, in either direction.
      isOpen = _slide.value > (widget.isOpen ? 0.8 : 0.2);
    }
    _settle(isOpen: isOpen);
    if (isOpen != widget.isOpen) widget.onOpenChanged(isOpen);
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      // The swipe, for people who use a screen reader.
      customSemanticsActions: {
        CustomSemanticsAction(label: widget.isPinned ? 'Unpin' : 'Pin'):
            widget.onPin,
        if (widget.canDelete)
          const CustomSemanticsAction(label: 'Delete'): widget.onDelete,
      },
      child: AnimatedBuilder(
        animation: _slide,
        builder: (context, row) => Stack(
          children: [
            if (_slide.value > 0)
              Positioned(
                top: 8,
                right: 0,
                bottom: 8,
                width: _actionsWidth,
                child: _Actions(
                  isPinned: widget.isPinned,
                  onPin: widget.onPin,
                  onDelete: widget.canDelete ? widget.onDelete : null,
                ),
              ),
            Transform.translate(
              offset: Offset(-_actionsWidth * _slide.value, 0),
              child: row,
            ),
          ],
        ),
        child: _buildRow(),
      ),
    );
  }

  Widget _buildRow() {
    final ink = widget.isActive ? AppColors.onActive : AppColors.ink;
    final soft = widget.isActive ? AppColors.activeSoft : AppColors.soft;
    return GestureDetector(
      onHorizontalDragUpdate: _onDragUpdate,
      onHorizontalDragEnd: _onDragEnd,
      child: Material(
        color: widget.isActive ? AppColors.active : AppColors.background,
        borderRadius: AppShape.radius,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 88),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppShape.gutter),
            child: Row(
              children: [
                Flexible(flex: 2, child: _buildName(ink, soft)),
                const SizedBox(width: 12),
                Expanded(flex: 3, child: _buildAmount(ink)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildName(Color ink, Color soft) {
    return InkWell(
      onTap: widget.isOpen
          ? () => widget.onOpenChanged(false)
          : widget.onHistory,
      borderRadius: const BorderRadius.all(Radius.circular(12)),
      child: Semantics(
        button: true,
        hint: 'Shows history',
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      widget.currency.code,
                      style: AppText.code.copyWith(color: ink),
                    ),
                  ),
                  if (widget.isActive) ...const [
                    SizedBox(width: 9),
                    BrandDot(),
                  ],
                  if (widget.isPinned) ...[
                    const SizedBox(width: 6),
                    Icon(
                      Icons.push_pin,
                      size: 16,
                      color: soft,
                      semanticLabel: 'Pinned',
                    ),
                  ],
                ],
              ),
              Text(
                widget.currency.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.small.copyWith(color: soft),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAmount(Color ink) {
    final decimals = widget.currency.decimals;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _startEditing,
      // Until it is being edited, the field ignores touches. Otherwise it
      // would take the swipe for itself.
      child: IgnorePointer(
        ignoring: !_focus.hasFocus,
        child: Semantics(
          label: 'Amount in ${widget.currency.name}',
          child: TextField(
            controller: _text,
            focusNode: _focus,
            onChanged: widget.onChanged,
            textAlign: TextAlign.end,
            textInputAction: TextInputAction.done,
            keyboardType:
                TextInputType.numberWithOptions(decimal: decimals > 0),
            inputFormatters: [AmountInputFormatter(decimals)],
            decoration: InputDecoration(
              border: InputBorder.none,
              hintText: '0',
              hintStyle: TextStyle(color: ink.withAlpha(0x66)),
            ),
            style: TextStyle(
              color: ink,
              fontSize: amountFontSize(
                widget.amount,
                isActive: widget.isActive,
              ),
              height: 1.2,
              fontWeight: widget.isActive ? FontWeight.w700 : FontWeight.w600,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ),
    );
  }
}

class _Actions extends StatelessWidget {
  const _Actions({
    required this.isPinned,
    required this.onPin,
    required this.onDelete,
  });

  final bool isPinned;
  final VoidCallback onPin;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final onDelete = this.onDelete;
    return ClipRRect(
      borderRadius: AppShape.radius,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: _ActionButton(
              label: isPinned ? 'Unpin' : 'Pin',
              icon: isPinned ? Icons.push_pin : Icons.push_pin_outlined,
              background: AppColors.accent,
              foreground: AppColors.onAccent,
              onTap: onPin,
            ),
          ),
          if (onDelete != null)
            Expanded(
              child: _ActionButton(
                label: 'Delete',
                icon: Icons.delete_outline,
                background: AppColors.danger,
                foreground: AppColors.onDanger,
                onTap: onDelete,
              ),
            ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.label,
    required this.icon,
    required this.background,
    required this.foreground,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color background;
  final Color foreground;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: background,
      child: InkWell(
        onTap: onTap,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: foreground),
              Text(label, style: AppText.small.copyWith(color: foreground)),
            ],
          ),
        ),
      ),
    );
  }
}
