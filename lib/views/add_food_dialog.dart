import 'package:flutter/material.dart';
import 'package:proteinvalue/models/food_item.dart';
import 'package:proteinvalue/models/food_item_draft.dart';
import 'package:proteinvalue/utils/nutrition_label_parser.dart';

class FoodDialog extends StatefulWidget {
  final FoodItem? initialItem;
  final FoodItemDraft? initialDraft;
  final Future<void> Function(FoodItem) onSave;

  const FoodDialog({
    super.key,
    this.initialItem,
    this.initialDraft,
    required this.onSave,
  });

  @override
  State<FoodDialog> createState() => _FoodDialogState();
}

class _FoodDialogState extends State<FoodDialog> {
  late final TextEditingController _nameController;
  late final TextEditingController _priceController;
  late final TextEditingController _protein100gController;
  late final TextEditingController _kcal100gController;
  late final TextEditingController _gramsController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
        text: widget.initialDraft?.name ?? widget.initialItem?.name ?? '');
    _priceController = TextEditingController(
        text: widget.initialDraft?.price ??
            widget.initialItem?.price.toString() ??
            '');
    _protein100gController = TextEditingController(
        text: widget.initialDraft?.protein100g ??
            widget.initialItem?.protein100g.toString() ??
            '');
    _kcal100gController = TextEditingController(
        text: widget.initialDraft?.kcal100g ??
            widget.initialItem?.kcal100g.toString() ??
            '');
    _gramsController = TextEditingController(
        text: widget.initialDraft?.grams ??
            widget.initialItem?.grams.toString() ??
            '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _protein100gController.dispose();
    _kcal100gController.dispose();
    _gramsController.dispose();
    super.dispose();
  }

  bool get _isEditing => widget.initialItem != null;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(_isEditing ? 'Edit Food' : 'Add Food'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Name'),
            ),
            TextField(
              controller: _priceController,
              decoration: const InputDecoration(labelText: 'Price'),
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
            ),
            TextField(
              controller: _protein100gController,
              decoration: const InputDecoration(labelText: 'Protein/100g'),
              keyboardType: TextInputType.number,
            ),
            TextField(
              controller: _kcal100gController,
              decoration: const InputDecoration(labelText: 'Kcal/100g'),
              keyboardType: TextInputType.number,
            ),
            TextField(
              controller: _gramsController,
              decoration: const InputDecoration(labelText: 'Grams'),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: _submit,
          child: Text(_isEditing ? 'Update' : 'Add'),
        ),
      ],
    );
  }

  Future<void> _submit() async {
    final String name = _nameController.text.trim();
    final double price =
        NutritionLabelParser.parseEuDouble(_priceController.text) ?? 0;
    final int protein100g =
        NutritionLabelParser.parseEuInt(_protein100gController.text) ?? 0;
    final int kcal100g =
        NutritionLabelParser.parseEuInt(_kcal100gController.text) ?? 0;
    final int grams =
        NutritionLabelParser.parseEuInt(_gramsController.text) ?? 0;

    final FoodItem foodItem;
    try {
      foodItem = FoodItem.create(
        name: name,
        price: price,
        protein100g: protein100g,
        kcal100g: kcal100g,
        grams: grams,
      );
    } on ArgumentError catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message.toString())),
      );
      return;
    }

    if (!mounted) return;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    try {
      await widget.onSave(foodItem);

      if (!mounted) return;
      Navigator.of(context).pop();
      Navigator.of(context).pop(true);
    } on ArgumentError catch (e) {
      // Invalid input or rejected edit (e.g. duplicate name): keep the
      // dialog open and show the plain message, like validation errors.
      if (!mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message.toString())),
      );
    } catch (e) {
      if (!mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error saving food item: $e')),
      );
    }
  }
}
