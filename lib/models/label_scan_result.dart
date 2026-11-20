import 'nutrition_facts.dart';

class LabelScanResult {
  final NutritionFacts facts;
  final int? netWeightGrams;

  const LabelScanResult({required this.facts, this.netWeightGrams});

  bool get isEmpty => facts.isEmpty && netWeightGrams == null;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is LabelScanResult &&
        other.facts == facts &&
        other.netWeightGrams == netWeightGrams;
  }

  @override
  int get hashCode => Object.hash(facts, netWeightGrams);
}
