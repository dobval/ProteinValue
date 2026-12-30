// Flutter 3.48+ deprecates package:flutter/material.dart in favor of
// package:material_ui; migrate the whole app in one sweep later.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:proteinvalue/models/food_item.dart';
import 'package:proteinvalue/views/add_food_dialog.dart';

void main() {
  Future<void> openEditDialog(WidgetTester tester,
      Future<void> Function(FoodItem) onSave) async {
    final item = FoodItem.create(
      name: 'Skyr',
      price: 1.29,
      protein100g: 11,
      kcal100g: 63,
      grams: 500,
    );

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Builder(builder: (context) {
          return ElevatedButton(
            onPressed: () {
              showDialog(
                context: context,
                builder: (ctx) => FoodDialog(
                  initialItem: item,
                  onSave: onSave,
                ),
              );
            },
            child: const Text('Open'),
          );
        }),
      ),
    ));

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
  }

  testWidgets(
      'renaming to an existing name shows the duplicate feedback and keeps the dialog open',
      (tester) async {
    await openEditDialog(tester, (item) async {
      throw ArgumentError(
          'A food item named "${item.name}" already exists');
    });

    await tester.enterText(find.byType(TextField).first, 'Tofu');
    await tester.tap(find.text('Update'));
    await tester.pumpAndSettle();

    // Clear feedback instead of a silent no-op or a silent overwrite.
    expect(find.text('A food item named "Tofu" already exists'),
        findsOneWidget);
    // The dialog stays open so the user can pick another name.
    expect(find.text('Update'), findsOneWidget);
    expect(find.text('Edit Food'), findsOneWidget);
  });

  testWidgets('a successful update closes the dialog', (tester) async {
    await openEditDialog(tester, (_) async {});

    await tester.tap(find.text('Update'));
    await tester.pumpAndSettle();

    expect(find.text('Edit Food'), findsNothing);
    expect(find.text('Update'), findsNothing);
  });
}
