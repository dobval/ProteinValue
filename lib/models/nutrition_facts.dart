class NutritionFacts {
  final double? kcal100g;
  final double? protein100g;
  final double? fat100g;
  final double? saturates100g;
  final double? carbohydrates100g;
  final double? sugars100g;
  final double? fibre100g;
  final double? salt100g;

  const NutritionFacts({
    this.kcal100g,
    this.protein100g,
    this.fat100g,
    this.saturates100g,
    this.carbohydrates100g,
    this.sugars100g,
    this.fibre100g,
    this.salt100g,
  });

  bool get isEmpty =>
      kcal100g == null &&
      protein100g == null &&
      fat100g == null &&
      saturates100g == null &&
      carbohydrates100g == null &&
      sugars100g == null &&
      fibre100g == null &&
      salt100g == null;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is NutritionFacts &&
        other.kcal100g == kcal100g &&
        other.protein100g == protein100g &&
        other.fat100g == fat100g &&
        other.saturates100g == saturates100g &&
        other.carbohydrates100g == carbohydrates100g &&
        other.sugars100g == sugars100g &&
        other.fibre100g == fibre100g &&
        other.salt100g == salt100g;
  }

  @override
  int get hashCode => Object.hash(kcal100g, protein100g, fat100g,
      saturates100g, carbohydrates100g, sugars100g, fibre100g, salt100g);

  @override
  String toString() {
    return 'NutritionFacts(kcal100g: $kcal100g, protein100g: $protein100g, '
        'fat100g: $fat100g, saturates100g: $saturates100g, '
        'carbohydrates100g: $carbohydrates100g, sugars100g: $sugars100g, '
        'fibre100g: $fibre100g, salt100g: $salt100g)';
  }
}
