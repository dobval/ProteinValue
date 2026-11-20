import 'package:flutter/material.dart';
import '../controllers/label_scan_controller.dart';
import '../models/food_item_draft.dart';
import '../models/label_scan_result.dart';
import '../utils/nutrition_label_parser.dart';

class LabelScanDialog extends StatefulWidget {
  final LabelScanController? scanController;

  const LabelScanDialog({super.key, this.scanController});

  @override
  State<LabelScanDialog> createState() => _LabelScanDialogState();
}

class _LabelScanDialogState extends State<LabelScanDialog> {
  late final LabelScanController _scanController =
      widget.scanController ?? LabelScanController();

  bool _scanning = false;
  LabelScanResult? _result;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Scan Label'),
      content: _buildContent(),
      actions: _buildActions(),
    );
  }

  Widget _buildContent() {
    if (_scanning) {
      return const Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(),
          SizedBox(height: 16),
          Text('Reading label...'),
        ],
      );
    }
    if (_result == null) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Photograph the nutrition table (EU labels in any language).'),
          const SizedBox(height: 16),
          TextButton.icon(
            onPressed: _scanFromCamera,
            icon: const Icon(Icons.photo_camera),
            label: const Text('Take Photo'),
          ),
          TextButton.icon(
            onPressed: _scanFromGallery,
            icon: const Icon(Icons.photo_library),
            label: const Text('Choose Photo'),
          ),
          TextButton.icon(
            onPressed: () => Navigator.of(context).pop(const FoodItemDraft()),
            icon: const Icon(Icons.edit),
            label: const Text('Enter Manually'),
          ),
        ],
      );
    }
    final result = _result!;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _factLine('Protein/100g', result.facts.protein100g),
        _factLine('Kcal/100g', result.facts.kcal100g),
        Text(result.netWeightGrams != null
            ? 'Grams: ${result.netWeightGrams}'
            : 'Grams: not captured yet'),
        if (result.facts.kcal100g != null || result.facts.protein100g != null)
          const Text('Check the values before saving.', softWrap: true),
        if (result.netWeightGrams == null)
          TextButton.icon(
            onPressed: _captureNetWeight,
            icon: const Icon(Icons.inventory_2),
            label: const Text('Capture Weight'),
          ),
        TextButton.icon(
          onPressed: () => setState(() => _result = null),
          icon: const Icon(Icons.replay),
          label: const Text('Scan Again'),
        ),
      ],
    );
  }

  Widget _factLine(String label, double? value) {
    return Text(value == null
        ? '$label: not found'
        : '$label: ${NutritionLabelParser.formatEuNumber(value)}');
  }

  List<Widget> _buildActions() {
    if (_scanning) return const [];
    return [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('Cancel'),
      ),
      if (_result != null)
        TextButton(
          onPressed: () => Navigator.of(context).pop(_draft(_result!)),
          child: const Text('Continue'),
        ),
    ];
  }

  FoodItemDraft _draft(LabelScanResult result) {
    return FoodItemDraft(
      protein100g: _format(result.facts.protein100g),
      kcal100g: _format(result.facts.kcal100g),
      grams: result.netWeightGrams?.toString(),
    );
  }

  String? _format(double? value) =>
      value == null ? null : NutritionLabelParser.formatEuNumber(value);

  Future<void> _scanFromCamera() => _scan(_scanController.scanFromCamera);

  Future<void> _scanFromGallery() => _scan(_scanController.scanFromGallery);

  Future<void> _captureNetWeight() => _scan(_scanController.scanFromCamera);

  Future<void> _scan(Future<LabelScanResult?> Function() scan) async {
    setState(() => _scanning = true);
    LabelScanResult? scanned;
    try {
      scanned = await scan();
    } catch (e) {
      if (!mounted) return;
      setState(() => _scanning = false);
      _showSnack('Label scan failed: $e');
      return;
    }
    if (!mounted) return;
    setState(() => _scanning = false);
    if (scanned == null) return;
    final merged = _merge(_result, scanned);
    if (merged.isEmpty) {
      _showSnack('No nutrition values recognised. Try again or enter manually.');
      return;
    }
    if (merged == _result) {
      _showSnack('Nothing new recognised. Try again or continue.');
      return;
    }
    setState(() => _result = merged);
  }

  LabelScanResult _merge(LabelScanResult? previous, LabelScanResult next) {
    if (previous == null) return next;
    return LabelScanResult(
      facts: previous.facts.isEmpty ? next.facts : previous.facts,
      netWeightGrams: previous.netWeightGrams ?? next.netWeightGrams,
    );
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }
}
