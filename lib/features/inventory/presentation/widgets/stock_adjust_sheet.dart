import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inventory_app/core/result/result.dart';
import 'package:inventory_app/features/inventory/domain/entities/item.dart';
import 'package:inventory_app/features/inventory/domain/entities/stock_movement.dart';
import 'package:inventory_app/features/inventory/presentation/controllers/item_controllers.dart';

/// Opens the stock in/out sheet for [item].
Future<void> showStockAdjustSheet(
  BuildContext context, {
  required Item item,
  required StockDirection direction,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => StockAdjustSheet(item: item, direction: direction),
  );
}

class StockAdjustSheet extends ConsumerStatefulWidget {
  const StockAdjustSheet({
    super.key,
    required this.item,
    required this.direction,
  });

  final Item item;
  final StockDirection direction;

  @override
  ConsumerState<StockAdjustSheet> createState() => _StockAdjustSheetState();
}

class _StockAdjustSheetState extends ConsumerState<StockAdjustSheet> {
  final _formKey = GlobalKey<FormState>();
  final _quantity = TextEditingController();
  final _note = TextEditingController();
  late final _reasons = StockReason.selectable(widget.direction);
  late StockReason _reason = _reasons.first;
  String? _error;

  bool get _isInbound => widget.direction == StockDirection.inbound;

  @override
  void dispose() {
    _quantity.dispose();
    _note.dispose();
    super.dispose();
  }

  String? _validateQuantity(String? value) {
    final quantity = int.tryParse(value ?? '');
    if (quantity == null || quantity <= 0) {
      return 'Enter a whole number above 0';
    }
    if (!_isInbound && quantity > widget.item.quantity) {
      return 'Only ${widget.item.quantity} ${widget.item.unit} in stock';
    }
    return null;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _error = null);

    final result = await ref
        .read(itemActionsProvider.notifier)
        .adjustStock(
          itemId: widget.item.id,
          quantity: int.parse(_quantity.text),
          reason: _reason,
          note: _note.text,
        );
    if (!mounted) return;
    switch (result) {
      case Ok():
        Navigator.pop(context);
      case Err(:final failure):
        setState(() => _error = failure.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isBusy = ref.watch(itemActionsProvider).isLoading;
    final theme = Theme.of(context);

    return Padding(
      padding: EdgeInsets.fromLTRB(
        24,
        0,
        24,
        24 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              _isInbound ? 'Stock in' : 'Stock out',
              style: theme.textTheme.titleLarge,
            ),
            Text(
              '${widget.item.name} · currently ${widget.item.quantity} ${widget.item.unit}',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _quantity,
              autofocus: true,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(
                labelText: 'Quantity',
                suffixText: widget.item.unit,
              ),
              validator: _validateQuantity,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<StockReason>(
              initialValue: _reason,
              decoration: const InputDecoration(labelText: 'Reason'),
              items: [
                for (final reason in _reasons)
                  DropdownMenuItem(value: reason, child: Text(reason.label)),
              ],
              onChanged: (value) => setState(() => _reason = value ?? _reason),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _note,
              decoration: const InputDecoration(labelText: 'Note (optional)'),
              textCapitalization: TextCapitalization.sentences,
              maxLines: 2,
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
            ],
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: isBusy ? null : _submit,
              icon: Icon(_isInbound ? Icons.add : Icons.remove),
              label: Text(_isInbound ? 'Add stock' : 'Remove stock'),
            ),
          ],
        ),
      ),
    );
  }
}
