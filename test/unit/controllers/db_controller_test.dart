import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:proteinvalue/controllers/db_controller.dart';
import 'package:proteinvalue/models/food_item.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late DBController controller;
  late Directory dbDir;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    controller = DBController();
    dbDir = await Directory.systemTemp.createTemp('proteinvalue_db_test');
    await databaseFactory.setDatabasesPath(dbDir.path);
    await controller.closeForTest();
  });

  tearDown(() async {
    await controller.closeForTest();
    if (dbDir.existsSync()) {
      dbDir.deleteSync(recursive: true);
    }
  });

  Future<FoodItem> addFood(String name,
      {double price = 1.0,
      int protein100g = 10,
      int kcal100g = 100,
      int grams = 100}) async {
    final item = FoodItem.create(
      name: name,
      price: price,
      protein100g: protein100g,
      kcal100g: kcal100g,
      grams: grams,
    );
    await controller.addFoodItem(item);
    return item;
  }

  group('DBController.sanitizeRegionName', () {
    test('trims whitespace from input', () {
      expect(controller.sanitizeRegionName('  Berlin  '), equals('berlin'));
      expect(controller.sanitizeRegionName('\tParis\n'), equals('paris'));
      expect(controller.sanitizeRegionName('  City  with  spaces  '),
          equals('city__with__spaces'));
    });

    test('converts to lowercase', () {
      expect(controller.sanitizeRegionName('BERLIN'), equals('berlin'));
      expect(controller.sanitizeRegionName('NewYork'), equals('newyork'));
      expect(controller.sanitizeRegionName('HeLlO'), equals('hello'));
    });

    test('replaces spaces with underscores', () {
      expect(controller.sanitizeRegionName('New York'), equals('new_york'));
      expect(
          controller.sanitizeRegionName('Los Angeles'), equals('los_angeles'));
      expect(controller.sanitizeRegionName('a b c'), equals('a_b_c'));
    });

    test('replaces special characters with underscores', () {
      expect(controller.sanitizeRegionName('City@123'), equals('city_123'));
      expect(controller.sanitizeRegionName('Test-Case'), equals('test_case'));
      expect(controller.sanitizeRegionName('Name.Dot'), equals('name_dot'));
      expect(controller.sanitizeRegionName('Special#Chars!'),
          equals('special_chars_'));
      expect(
          controller.sanitizeRegionName('Umlaut: äöü'), equals('umlaut_____'));
    });

    test('keeps underscores and alphanumeric characters', () {
      expect(controller.sanitizeRegionName('region_1'), equals('region_1'));
      expect(controller.sanitizeRegionName('store_2_test'),
          equals('store_2_test'));
    });

    test('throws ArgumentError when input is empty', () {
      expect(() => controller.sanitizeRegionName(''),
          throwsA(isA<ArgumentError>()));
      expect(() => controller.sanitizeRegionName('   '),
          throwsA(isA<ArgumentError>()));
      expect(() => controller.sanitizeRegionName('\t\n'),
          throwsA(isA<ArgumentError>()));
    });

    test('converts non-alphanumeric to underscores', () {
      expect(controller.sanitizeRegionName('!!!'), equals('___'));
      expect(controller.sanitizeRegionName('   !!!   '), equals('___'));
    });

    test('accepts numeric-only names', () {
      expect(controller.sanitizeRegionName('12345'), equals('12345'));
      expect(controller.sanitizeRegionName('123'), equals('123'));
    });

    test('throws ArgumentError when name exceeds 50 characters', () {
      final longName = 'a' * 51;
      expect(() => controller.sanitizeRegionName(longName),
          throwsA(isA<ArgumentError>()));
    });

    test('accepts name with exactly 50 characters', () {
      final name50 = 'a' * 50;
      expect(controller.sanitizeRegionName(name50), equals(name50));
    });

    test('handles mixed case with spaces and special chars', () {
      expect(controller.sanitizeRegionName('Hello World!'),
          equals('hello_world_'));
      expect(
          controller.sanitizeRegionName('My City 123'), equals('my_city_123'));
    });

    test('multiple consecutive spaces become multiple underscores', () {
      expect(controller.sanitizeRegionName('a   b'), equals('a___b'));
    });
  });

  group('FoodItem.toInsertSQL escaping', () {
    test('escapes single quotes in SQL output', () {
      final food = FoodItem.create(
        name: "Test's Food",
        price: 1.0,
        protein100g: 10,
        kcal100g: 100,
        grams: 100,
      );
      final sql =
          food.toInsertSQL('test_table', (s) => s.replaceAll("'", "''"));
      expect(sql.contains("Test''s Food"), isTrue);
    });

    test('handles names without quotes', () {
      final food = FoodItem.create(
        name: 'SimpleName',
        price: 1.0,
        protein100g: 10,
        kcal100g: 100,
        grams: 100,
      );
      final sql =
          food.toInsertSQL('test_table', (s) => s.replaceAll("'", "''"));
      expect(sql.contains("SimpleName"), isTrue);
      expect(sql.contains("''"), isFalse);
    });

    test('escapes multiple quotes', () {
      final food = FoodItem.create(
        name: "John's 'Best' Food",
        price: 1.0,
        protein100g: 10,
        kcal100g: 100,
        grams: 100,
      );
      final sql =
          food.toInsertSQL('test_table', (s) => s.replaceAll("'", "''"));
      expect(sql, contains("John''s ''Best'' Food"));
    });
  });

  group('DBController.modifyFoodItem rename regression', () {
    test(
        'renaming to a new name updates the name and keeps price and values',
        () async {
      final skyr = await addFood('Skyr',
          price: 1.29, protein100g: 11, kcal100g: 63, grams: 500);

      await controller.modifyFoodItem(
        FoodItem.create(
          name: 'Skyr Natural',
          price: skyr.price,
          protein100g: skyr.protein100g,
          kcal100g: skyr.kcal100g,
          grams: skyr.grams,
        ),
        oldName: skyr.name,
      );

      final items = await controller.fetchFoodItems();
      expect(items, hasLength(1));
      expect(items.single.name, equals('Skyr Natural'));
      expect(items.single.price, equals(1.29));
      expect(items.single.protein100g, equals(11));
      expect(items.single.kcal100g, equals(63));
      expect(items.single.grams, equals(500));
    });

    test(
        'renaming to an existing name is rejected and leaves the other item unchanged',
        () async {
      final skyr = await addFood('Skyr',
          price: 1.29, protein100g: 11, kcal100g: 63, grams: 500);
      final tofu = await addFood('Tofu',
          price: 2.49, protein100g: 8, kcal100g: 76, grams: 200);

      expect(
        () => controller.modifyFoodItem(
          FoodItem.create(
            name: 'Tofu',
            price: skyr.price,
            protein100g: skyr.protein100g,
            kcal100g: skyr.kcal100g,
            grams: skyr.grams,
          ),
          oldName: skyr.name,
        ),
        throwsArgumentError,
      );

      final items = await controller.fetchFoodItems();
      expect(items, hasLength(2));
      final tofuAfter = items.firstWhere((i) => i.name == 'Tofu');
      expect(tofuAfter.price, equals(tofu.price));
      expect(tofuAfter.protein100g, equals(tofu.protein100g));
      expect(tofuAfter.kcal100g, equals(tofu.kcal100g));
      expect(tofuAfter.grams, equals(tofu.grams));
      final skyrAfter = items.firstWhere((i) => i.name == 'Skyr');
      expect(skyrAfter.price, equals(skyr.price));
    });

    test('renaming persists across a database reopen', () async {
      final skyr = await addFood('Skyr',
          price: 1.29, protein100g: 11, kcal100g: 63, grams: 500);
      await controller.modifyFoodItem(
        FoodItem.create(
          name: 'Skyr Natural',
          price: skyr.price,
          protein100g: skyr.protein100g,
          kcal100g: skyr.kcal100g,
          grams: skyr.grams,
        ),
        oldName: skyr.name,
      );

      // Simulate an app restart: drop the cached database handle.
      await controller.closeForTest();

      final items = await controller.fetchFoodItems();
      expect(items.map((i) => i.name), contains('Skyr Natural'));
      expect(items.map((i) => i.name), isNot(contains('Skyr')));
      final renamed = items.single;
      expect(renamed.price, equals(1.29));
      expect(renamed.protein100g, equals(11));
      expect(renamed.kcal100g, equals(63));
      expect(renamed.grams, equals(500));
    });

    test('editing without renaming keeps a single row', () async {
      final skyr = await addFood('Skyr',
          price: 1.29, protein100g: 11, kcal100g: 63, grams: 500);

      await controller.modifyFoodItem(
        FoodItem.create(
          name: skyr.name,
          price: 1.49,
          protein100g: skyr.protein100g,
          kcal100g: skyr.kcal100g,
          grams: skyr.grams,
        ),
        oldName: skyr.name,
      );

      final items = await controller.fetchFoodItems();
      expect(items, hasLength(1));
      expect(items.single.price, equals(1.49));
    });

    test('updating a missing item is reported instead of silently ignored',
        () async {
      await addFood('Skyr',
          price: 1.29, protein100g: 11, kcal100g: 63, grams: 500);

      expect(
        () => controller.modifyFoodItem(
          FoodItem.create(
            name: 'Ghost',
            price: 1.0,
            protein100g: 10,
            kcal100g: 100,
            grams: 100,
          ),
          oldName: 'Ghost',
        ),
        throwsArgumentError,
      );

      final items = await controller.fetchFoodItems();
      expect(items.map((i) => i.name), ['Skyr']);
    });
  });

  group('DBController.deleteRegion regression', () {
    test(
        'tester sequence: deleting the active region keeps the app fully usable',
        () async {
      // 1. Select the default region, then create and select Berlin.
      await addFood('Quark');
      await controller.createRegion('Berlin');
      await controller.setActiveRegion('berlin');
      await controller.addFoodItem(FoodItem.create(
        name: 'Berliner Currywurst',
        price: 3.50,
        protein100g: 12,
        kcal100g: 250,
        grams: 150,
      ));

      // 2. Delete the default region while Berlin is active.
      await controller.deleteRegion('defaultregion');

      // 3. Create Paris (the app activates it on creation), then delete it.
      await controller.createRegion('Paris');
      await controller.setActiveRegion('paris');
      await controller.deleteRegion('paris');

      // No "no such table" error; active resolution lands on Berlin.
      final active = await controller.getActiveRegion();
      expect(active.sanitizedName, equals('berlin'));
      final regions = await controller.getAllRegions();
      expect(regions.map((r) => r.sanitizedName), equals(['berlin']));
      final foods = await controller.fetchFoodItems();
      expect(foods.map((f) => f.name), contains('Berliner Currywurst'));

      // Correct after restart.
      await controller.closeForTest();
      final activeAfterRestart = await controller.getActiveRegion();
      expect(activeAfterRestart.sanitizedName, equals('berlin'));
      final foodsAfterRestart = await controller.fetchFoodItems();
      expect(foodsAfterRestart.map((f) => f.name),
          contains('Berliner Currywurst'));
    });

    test(
        'deleting a non-active region leaves the active region and data untouched',
        () async {
      await controller.createRegion('Berlin');
      await controller.setActiveRegion('berlin');
      await controller.addFoodItem(FoodItem.create(
        name: 'Berliner Currywurst',
        price: 3.50,
        protein100g: 12,
        kcal100g: 250,
        grams: 150,
      ));
      await controller.createRegion('Paris');

      await controller.deleteRegion('paris');

      final active = await controller.getActiveRegion();
      expect(active.sanitizedName, equals('berlin'));
      final foods = await controller.fetchFoodItems();
      expect(foods.map((f) => f.name), contains('Berliner Currywurst'));
      final regions = await controller.getAllRegions();
      expect(regions.map((r) => r.sanitizedName), contains('berlin'));
    });

    test('getActiveRegion repairs a dangling active region setting',
        () async {
      await controller.createRegion('Berlin');
      // Simulate a settings row pointing at a region that no longer exists.
      await controller.setActiveRegion('vanished');

      final active = await controller.getActiveRegion();
      expect(
        ['defaultregion', 'berlin'],
        contains(active.sanitizedName),
      );
      // The fallback region must be usable and the repair must persist.
      final foods = await controller.fetchFoodItems();
      expect(foods, isA<List<FoodItem>>());
      final activeAgain = await controller.getActiveRegion();
      expect(activeAgain.sanitizedName, equals(active.sanitizedName));
    });

    test(
        'getActiveRegion never resolves to the deleted default region after restart',
        () async {
      await controller.createRegion('Berlin');
      await controller.setActiveRegion('berlin');
      await controller.deleteRegion('defaultregion');
      // Dangling setting left behind by an older app version.
      await controller.setActiveRegion('paris');

      await controller.closeForTest();

      final active = await controller.getActiveRegion();
      expect(active.sanitizedName, equals('berlin'));
      final foods = await controller.fetchFoodItems();
      expect(foods, isA<List<FoodItem>>());
    });

    test('cannot delete the last region', () async {
      expect(
        () => controller.deleteRegion('defaultregion'),
        throwsArgumentError,
      );
      final regions = await controller.getAllRegions();
      expect(regions.map((r) => r.sanitizedName), contains('defaultregion'));
    });
  });
}
