import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:inventory_app/app/routes.dart';
import 'package:inventory_app/core/result/result.dart';
import 'package:inventory_app/core/widgets/dialogs.dart';
import 'package:inventory_app/core/widgets/state_views.dart';
import 'package:inventory_app/features/categories/presentation/controllers/category_controllers.dart';
import 'package:inventory_app/features/inventory/domain/entities/item.dart';
import 'package:inventory_app/features/inventory/domain/usecases/save_item.dart';
import 'package:inventory_app/features/inventory/presentation/controllers/item_controllers.dart';

/// Create a new item (no [itemId]) or edit an existing one.
class ItemFormScreen extends ConsumerWidget {
  const ItemFormScreen({super.key, this.itemId});

  final String? itemId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = itemId;
    if (id == null) return const _ItemForm();

    final item = ref.watch(itemByIdProvider(id));
    return item.when(
      loading: () => Scaffold(appBar: AppBar(), body: const LoadingView()),
      error: (error, _) => Scaffold(
        appBar: AppBar(),
        body: ErrorView(error: error),
      ),
      data: (item) => item == null
          ? Scaffold(
              appBar: AppBar(),
              body: const EmptyState(
                icon: Icons.inventory_2_outlined,
                title: 'This item no longer exists',
              ),
            )
          : _ItemForm(initial: item),
    );
  }
}

class _ItemForm extends ConsumerStatefulWidget {
  const _ItemForm({this.initial});

  final Item? initial;

  @override
  ConsumerState<_ItemForm> createState() => _ItemFormState();
}

class _ItemFormState extends ConsumerState<_ItemForm> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.initial?.name);
  late final _sku = TextEditingController(text: widget.initial?.sku);
  late final _unit = TextEditingController(text: widget.initial?.unit ?? 'pcs');
  late final _openingQuantity = TextEditingController(text: '0');
  late final _threshold = TextEditingController(
    text: '${widget.initial?.lowStockThreshold ?? 0}',
  );
  late String? _categoryId = widget.initial?.categoryId;

  bool get _isEditing => widget.initial != null;

  @override
  void dispose() {
    for (final controller in [
      _name,
      _sku,
      _unit,
      _openingQuantity,
      _threshold,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  static String? _required(String? value) =>
      (value == null || value.trim().isEmpty) ? 'Required' : null;

  static String? _nonNegativeInt(String? value) =>
      int.tryParse(value ?? '') == null ? 'Enter a whole number' : null;

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final input = ItemInput(
      id: widget.initial?.id,
      name: _name.text,
      sku: _sku.text,
      categoryId: _categoryId,
      unit: _unit.text,
      openingQuantity: _isEditing ? 0 : int.parse(_openingQuantity.text),
      lowStockThreshold: int.parse(_threshold.text),
    );

    final result = await ref.read(itemActionsProvider.notifier).save(input);
    if (!mounted) return;
    switch (result) {
      case Ok(value: final item):
        if (_isEditing) {
          context.pop();
        } else {
          context.pushReplacement(AppRoutes.itemDetail(item.id));
        }
      case Err(:final failure):
        context.showSnackBar(failure.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isBusy = ref.watch(itemActionsProvider).isLoading;
    final categories = ref.watch(categoriesProvider).value ?? const [];
    // Guard against a category that was deleted while editing.
    final selectedCategory = categories.any((c) => c.id == _categoryId)
        ? _categoryId
        : null;

    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Edit item' : 'New item')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _name,
              decoration: const InputDecoration(labelText: 'Name'),
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.next,
              validator: _required,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _sku,
              decoration: const InputDecoration(
                labelText: 'SKU',
                helperText: 'Unique product code',
              ),
              textCapitalization: TextCapitalization.characters,
              textInputAction: TextInputAction.next,
              validator: _required,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String?>(
              key: ValueKey(selectedCategory),
              initialValue: selectedCategory,
              decoration: const InputDecoration(labelText: 'Category'),
              items: [
                const DropdownMenuItem(child: Text('No category')),
                for (final category in categories)
                  DropdownMenuItem(
                    value: category.id,
                    child: Text(category.name),
                  ),
              ],
              onChanged: (value) => setState(() => _categoryId = value),
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _unit,
                    decoration: const InputDecoration(
                      labelText: 'Unit',
                      helperText: 'e.g. pcs, kg, box',
                    ),
                    validator: _required,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _threshold,
                    decoration: const InputDecoration(
                      labelText: 'Low-stock alert',
                      helperText: 'Warn at or below',
                    ),
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    validator: _nonNegativeInt,
                  ),
                ),
              ],
            ),
            if (!_isEditing) ...[
              const SizedBox(height: 16),
              TextFormField(
                controller: _openingQuantity,
                decoration: const InputDecoration(
                  labelText: 'Opening quantity',
                  helperText: 'Recorded as the first history entry',
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                validator: _nonNegativeInt,
              ),
            ] else ...[
              const SizedBox(height: 16),
              Text(
                'To change the quantity, use Stock in / Stock out on the '
                'item page so the change is recorded in its history.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
            const SizedBox(height: 32),
            FilledButton(
              onPressed: isBusy ? null : _submit,
              child: Text(_isEditing ? 'Save changes' : 'Create item'),
            ),
          ],
        ),
      ),
    );
  }
}
