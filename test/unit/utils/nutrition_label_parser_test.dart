import 'package:flutter_test/flutter_test.dart';
import 'package:proteinvalue/models/nutrition_facts.dart';
import 'package:proteinvalue/utils/nutrition_label_parser.dart';
import 'package:proteinvalue/utils/ocr_layout.dart';

import 'column_label_hocr.dart';

OcrWord word(String text, int left, int top) =>
    OcrWord(text, left, top, left + text.length * 15, top + 30);

void main() {
  test('reports more than 100 g per 100 g as not found', () {
    final facts = NutritionLabelParser.parse('Energy 370 kcal\nProtein 1759');
    expect(facts.protein100g, isNull);
    expect(facts.kcal100g, equals(370.0));
  });

  group('NutritionLabelParser.parse() German labels', () {
    test('parses German skyr label per 100 g', () {
      const rawText = '''
Nährwerte
pro 100 g
Brennwert 259 kJ / 61 kcal
Fett 0,2 g
davon gesättigte Fettsäuren 0,1 g
Kohlenhydrate 4,1 g
davon Zucker 4,1 g
Eiweiß 11,0 g
Salz 0,1 g
''';
      final facts = NutritionLabelParser.parse(rawText);
      expect(facts.kcal100g, equals(61.0));
      expect(facts.protein100g, equals(11.0));
      expect(facts.fat100g, equals(0.2));
      expect(facts.saturates100g, equals(0.1));
      expect(facts.carbohydrates100g, equals(4.1));
      expect(facts.sugars100g, equals(4.1));
      expect(facts.salt100g, equals(0.1));
    });

    test('parses German label with Energie spelling and thousands kJ', () {
      const rawText = '''
Energie 1.878 kJ / 209 kcal
Fett 12,5 g
davon gesättigte Fettsäuren 3,1 g
Kohlenhydrate 42,0 g
davon Zucker 2,9 g
Ballaststoffe 1,4 g
Eiweiß 22,5 g
Salz 0,25 g
''';
      final facts = NutritionLabelParser.parse(rawText);
      expect(facts.kcal100g, equals(209.0));
      expect(facts.protein100g, equals(22.5));
      expect(facts.fibre100g, equals(1.4));
    });

    test('parses protein from following line when separated', () {
      const rawText = '''
Energie 209 kcal
Fett 12,5 g
Eiweiß
22,5 g
''';
      final facts = NutritionLabelParser.parse(rawText);
      expect(facts.protein100g, equals(22.5));
    });

    test('parses less-than trace values', () {
      const rawText = '''
Energie 209 kcal
Eiweiß 22,5 g
Salz <0,1 g
''';
      final facts = NutritionLabelParser.parse(rawText);
      expect(facts.salt100g, equals(0.1));
    });
  });

  group('NutritionLabelParser.parse() English labels', () {
    test('parses two-column English label taking per 100g column', () {
      const rawText = '''
Nutrition Information
Per 100g Per serving
Energy 350 kJ / 84 kcal 525 kJ / 126 kcal
Fat 0.3 g 0.45 g
of which saturates 0.1 g 0.15 g
Carbohydrate 5.1 g 7.65 g
of which sugars 5.1 g 7.65 g
Protein 10.2 g 15.3 g
Salt 0.10 g 0.15 g
''';
      final facts = NutritionLabelParser.parse(rawText);
      expect(facts.kcal100g, equals(84.0));
      expect(facts.protein100g, equals(10.2));
      expect(facts.fat100g, equals(0.3));
      expect(facts.saturates100g, equals(0.1));
      expect(facts.carbohydrates100g, equals(5.1));
      expect(facts.sugars100g, equals(5.1));
      expect(facts.salt100g, equals(0.10));
    });

    test('converts kJ to kcal when kcal missing', () {
      const rawText = 'Energy 878 kJ\nProtein 10 g';
      final facts = NutritionLabelParser.parse(rawText);
      expect(facts.kcal100g, closeTo(209.8, 0.1));
    });
  });

  group('NutritionLabelParser.parse() OCR noise from bundled engine', () {
    test('parses German label when OCR misreads ß as fS', () {
      const rawText = '''
Nahrwerte pro 100 g

Brennwert: 259 kj / 61 kcal
EiweifS: 11,0 g
Kohlenhydrate: 4,7 g
davon Zucker: 4,1 g
Fett: 0,2 g
Salz: 0,lg
Nettogewicht: 500 g
''';
      final facts = NutritionLabelParser.parse(rawText);
      expect(facts.kcal100g, equals(61.0));
      expect(facts.protein100g, equals(11.0));
      expect(facts.carbohydrates100g, equals(4.7));
      expect(NutritionLabelParser.parseNetWeightGrams(rawText), equals(500));
    });

    test('parses German protein when OCR misreads ß as B', () {
      const rawText = 'Energie 209 kcal\nEiweiB: 22,5 g';
      final facts = NutritionLabelParser.parse(rawText);
      expect(facts.protein100g, equals(22.5));
    });

    test('parses protein merged onto the energy line', () {
      const rawText = 'Energy: 342 kcal (1430 kJ) Protein 12.5g';
      final facts = NutritionLabelParser.parse(rawText);
      expect(facts.kcal100g, equals(342.0));
      expect(facts.protein100g, equals(12.5));
    });

    test('parses verbatim English scan output', () {
      const rawText = '''
Nutrition per 100 g

Energy: 342 kcal (1430 k})
Protein 12.5g
Carbohydrate 3.2 g
of which sugars 3.2 g
Fat 0.1 g
Salt 0.06 g
''';
      final facts = NutritionLabelParser.parse(rawText);
      expect(facts.kcal100g, equals(342.0));
      expect(facts.protein100g, equals(12.5));
      expect(facts.sugars100g, equals(3.2));
    });
  });

  group('NutritionLabelParser.parse() Bulgarian labels', () {
    test('parses Bulgarian label with cyrillic rows and units', () {
      const rawText = '''
Енергийна стойност: 1050 кДж (250 ккал)
Мазнини: 0,2 г
от които наситени: 0,1 г
Въглехидрати: 4,7 г
от които захари: 4,1 г
Белтъци: 11,0 г
Сол: 0,1 г
Нетно тегло: 500 г
''';
      final facts = NutritionLabelParser.parse(rawText);
      expect(facts.kcal100g, equals(250.0));
      expect(facts.protein100g, equals(11.0));
      expect(facts.fat100g, equals(0.2));
      expect(facts.saturates100g, equals(0.1));
      expect(facts.carbohydrates100g, equals(4.7));
      expect(facts.sugars100g, equals(4.1));
      expect(facts.salt100g, equals(0.1));
      expect(NutritionLabelParser.parseNetWeightGrams(rawText), equals(500));
    });

    test('parses Bulgarian protein synonyms', () {
      expect(NutritionLabelParser.parse('Протеини: 12,5 г').protein100g,
          equals(12.5));
      expect(NutritionLabelParser.parse('Белтъчини 3,2 g').protein100g,
          equals(3.2));
      expect(NutritionLabelParser.parse('Белтъци 1,8 гр').protein100g,
          equals(1.8));
    });

    test('converts cyrillic кДж to kcal and reads кг net weight', () {
      const rawText = 'Енергийна стойност: 1050 кДж\nНетно тегло: 1,5 кг';
      final facts = NutritionLabelParser.parse(rawText);
      expect(facts.kcal100g, closeTo(250.96, 0.05));
      expect(NutritionLabelParser.parseNetWeightGrams(rawText), equals(1500));
    });

    test('folds cyrillic lookalike glyphs inside latin words', () {
      const rawText = 'Прotein 12.5 g';
      final facts = NutritionLabelParser.parse(rawText);
      expect(facts.protein100g, equals(12.5));
    });
  });

  group('NutritionLabelParser.parse() French labels', () {
    test('parses French fromage blanc label', () {
      const rawText = '''
Valeurs nutritionnelles pour 100 g :
Énergie : 264 kJ (63 kcal)
Matières grasses : 0,1 g
dont acides gras saturés : 0,1 g
Glucides : 4,7 g
dont sucres : 4,7 g
Protéines : 10,9 g
Sel : 0,09 g
''';
      final facts = NutritionLabelParser.parse(rawText);
      expect(facts.kcal100g, equals(63.0));
      expect(facts.protein100g, equals(10.9));
      expect(facts.fat100g, equals(0.1));
      expect(facts.saturates100g, equals(0.1));
      expect(facts.carbohydrates100g, equals(4.7));
      expect(facts.sugars100g, equals(4.7));
      expect(facts.salt100g, equals(0.09));
    });
  });

  group('NutritionLabelParser.parse() Dutch labels', () {
    test('parses Dutch label with Eiwitten and Zout', () {
      const rawText = '''
Voedingswaarden per 100 g
Energie 200 kJ / 48 kcal
Vet 0 g
waarvan verzadigd 0 g
Koolhydraten 4,5 g
waarvan suikers 4,5 g
Eiwitten 11 g
Zout 0,1 g
''';
      final facts = NutritionLabelParser.parse(rawText);
      expect(facts.kcal100g, equals(48.0));
      expect(facts.protein100g, equals(11.0));
      expect(facts.fat100g, equals(0.0));
      expect(facts.saturates100g, equals(0.0));
      expect(facts.carbohydrates100g, equals(4.5));
      expect(facts.sugars100g, equals(4.5));
      expect(facts.salt100g, equals(0.1));
    });
  });

  group('NutritionLabelParser.parse() Spanish and Italian labels', () {
    test('parses Spanish label', () {
      const rawText = '''
Valores nutricionales por 100 g
Valor energético 184 kJ / 44 kcal
Grasas 0,1 g
de las cuales saturadas 0,1 g
Hidratos de carbono 5,0 g
de los cuales azúcares 5,0 g
Proteínas 9,9 g
Sal 0,12 g
''';
      final facts = NutritionLabelParser.parse(rawText);
      expect(facts.kcal100g, equals(44.0));
      expect(facts.protein100g, equals(9.9));
      expect(facts.fat100g, equals(0.1));
      expect(facts.saturates100g, equals(0.1));
      expect(facts.carbohydrates100g, equals(5.0));
      expect(facts.sugars100g, equals(5.0));
      expect(facts.salt100g, equals(0.12));
    });

    test('parses Italian label', () {
      const rawText = '''
Valori nutrizionali per 100 g
Energia 246 kJ / 58 kcal
Grassi 0,1 g
di cui acidi grassi saturi 0,1 g
Carboidrati 5,0 g
di cui zuccheri 5,0 g
Proteine 11,8 g
Sale 0,10 g
''';
      final facts = NutritionLabelParser.parse(rawText);
      expect(facts.kcal100g, equals(58.0));
      expect(facts.protein100g, equals(11.8));
      expect(facts.fat100g, equals(0.1));
      expect(facts.saturates100g, equals(0.1));
      expect(facts.carbohydrates100g, equals(5.0));
      expect(facts.sugars100g, equals(5.0));
      expect(facts.salt100g, equals(0.10));
    });
  });

  group('NutritionLabelParser.parse() Portuguese, Nordic, Finnish and Polish labels', () {
    test('parses Portuguese label', () {
      const rawText = '''
Informação nutricional por 100 g
Energia 195 kJ / 46 kcal
Gorduras 0,1 g
das quais saturadas 0,1 g
Hidratos de carbono 4,9 g
dos quais açúcares 4,9 g
Proteínas 10,1 g
Sal 0,11 g
''';
      final facts = NutritionLabelParser.parse(rawText);
      expect(facts.kcal100g, equals(46.0));
      expect(facts.protein100g, equals(10.1));
      expect(facts.sugars100g, equals(4.9));
      expect(facts.salt100g, equals(0.11));
    });

    test('parses Swedish label', () {
      const rawText = '''
Näringsvärde per 100 g
Energi 190 kJ / 45 kcal
Fett 0,1 g
varav mättat fett 0,05 g
Kolhydrater 4,9 g
varav socker 4,6 g
Protein 10,6 g
Salt 0,12 g
''';
      final facts = NutritionLabelParser.parse(rawText);
      expect(facts.kcal100g, equals(45.0));
      expect(facts.protein100g, equals(10.6));
      expect(facts.saturates100g, equals(0.05));
      expect(facts.carbohydrates100g, equals(4.9));
      expect(facts.sugars100g, equals(4.6));
      expect(facts.salt100g, equals(0.12));
    });

    test('parses Finnish label', () {
      const rawText = '''
Energia 260 kJ / 62 kcal
Rasva 0,1 g
josta tyydyttyneet rasvahapot 0,05 g
Hiilihydraatit 4,6 g
josta sokerit 4,6 g
Proteiini 11,2 g
Suola 0,1 g
''';
      final facts = NutritionLabelParser.parse(rawText);
      expect(facts.kcal100g, equals(62.0));
      expect(facts.protein100g, equals(11.2));
      expect(facts.saturates100g, equals(0.05));
      expect(facts.carbohydrates100g, equals(4.6));
      expect(facts.sugars100g, equals(4.6));
      expect(facts.salt100g, equals(0.1));
    });

    test('parses Polish label', () {
      const rawText = '''
Wartość odżywcza w 100 g
Wartość energetyczna 260 kJ / 62 kcal
Tłuszcz 0,2 g
w tym kwasy tłuszczowe nasycone 0,1 g
Węglowodany 4,0 g
w tym cukry 4,0 g
Białko 11,0 g
Sól 0,1 g
''';
      final facts = NutritionLabelParser.parse(rawText);
      expect(facts.kcal100g, equals(62.0));
      expect(facts.protein100g, equals(11.0));
      expect(facts.fat100g, equals(0.2));
      expect(facts.saturates100g, equals(0.1));
      expect(facts.carbohydrates100g, equals(4.0));
      expect(facts.sugars100g, equals(4.0));
      expect(facts.salt100g, equals(0.1));
    });
  });

  group('NutritionLabelParser.parse() edge cases', () {
    test('returns empty facts for unrelated text', () {
      const rawText = '''
Best before 2027-01-01
Store at 2 degrees
''';
      final facts = NutritionLabelParser.parse(rawText);
      expect(facts.isEmpty, isTrue);
    });

    test('returns empty facts for empty text', () {
      final facts = NutritionLabelParser.parse('');
      expect(facts.isEmpty, isTrue);
    });

    test('keeps protein 0 when label declares zero protein', () {
      const rawText = 'Energie 100 kcal\nEiweiß 0 g';
      final facts = NutritionLabelParser.parse(rawText);
      expect(facts.isEmpty, isFalse);
      expect(facts.protein100g, equals(0.0));
    });
  });

  group('NutritionLabelParser.parseNetWeightGrams()', () {
    test('parses bare grams from package front', () {
      expect(NutritionLabelParser.parseNetWeightGrams('Skyr Natur\n500 g'),
          equals(500));
      expect(NutritionLabelParser.parseNetWeightGrams('500g'), equals(500));
      expect(NutritionLabelParser.parseNetWeightGrams('500 g e'), equals(500));
    });

    test('parses kilograms and litres', () {
      expect(NutritionLabelParser.parseNetWeightGrams('1,5 kg'), equals(1500));
      expect(NutritionLabelParser.parseNetWeightGrams('0,5 l'), equals(500));
      expect(NutritionLabelParser.parseNetWeightGrams('330 ml'), equals(330));
      expect(NutritionLabelParser.parseNetWeightGrams('2 l'), equals(2000));
    });

    test('parses net weight with keyword in several languages', () {
      expect(
          NutritionLabelParser.parseNetWeightGrams('Nettogewicht 500 g'),
          equals(500));
      expect(
          NutritionLabelParser.parseNetWeightGrams('Poids net 1,5 kg'),
          equals(1500));
      expect(
          NutritionLabelParser.parseNetWeightGrams('peso neto 250 g'),
          equals(250));
      expect(
          NutritionLabelParser.parseNetWeightGrams('Nettovikt 250 g'),
          equals(250));
      expect(
          NutritionLabelParser.parseNetWeightGrams('net wt 200 g'),
          equals(200));
    });

    test('returns null for nutrition table lines without net weight', () {
      const rawText = '''
Nährwerte pro 100 g
Brennwert 259 kJ / 61 kcal
Eiweiß 11,0 g
Salz 0,1 g
''';
      expect(NutritionLabelParser.parseNetWeightGrams(rawText), isNull);
    });

    test('returns null when no mass present', () {
      expect(
          NutritionLabelParser.parseNetWeightGrams('Best before 2027'),
          isNull);
      expect(NutritionLabelParser.parseNetWeightGrams(''), isNull);
    });

    test('prefers net weight keyword over bare mass', () {
      const rawText = '500 g\nNettogewicht 250 g';
      expect(NutritionLabelParser.parseNetWeightGrams(rawText), equals(250));
    });
  });

  group('NutritionLabelParser.parseEuDouble()', () {
    test('parses comma decimals', () {
      expect(NutritionLabelParser.parseEuDouble('1,49'), equals(1.49));
      expect(NutritionLabelParser.parseEuDouble('0,5'), equals(0.5));
      expect(NutritionLabelParser.parseEuDouble('22,5'), equals(22.5));
    });

    test('parses dot decimals', () {
      expect(NutritionLabelParser.parseEuDouble('1.49'), equals(1.49));
      expect(NutritionLabelParser.parseEuDouble('22.5'), equals(22.5));
    });

    test('treats grouped separators as thousands', () {
      expect(NutritionLabelParser.parseEuDouble('1.878'), equals(1878));
      expect(NutritionLabelParser.parseEuDouble('1,878'), equals(1878));
      expect(NutritionLabelParser.parseEuDouble('1.878,5'), equals(1878.5));
      expect(NutritionLabelParser.parseEuDouble('1,878.5'), equals(1878.5));
    });

    test('strips comparison prefixes and whitespace', () {
      expect(NutritionLabelParser.parseEuDouble('<0,1'), equals(0.1));
      expect(NutritionLabelParser.parseEuDouble('  3  '), equals(3.0));
    });

    test('returns null for invalid input', () {
      expect(NutritionLabelParser.parseEuDouble('abc'), isNull);
      expect(NutritionLabelParser.parseEuDouble(''), isNull);
    });
  });

  group('NutritionLabelParser.parseEuInt()', () {
    test('rounds comma decimals to nearest int', () {
      expect(NutritionLabelParser.parseEuInt('22,5'), equals(23));
      expect(NutritionLabelParser.parseEuInt('22,4'), equals(22));
      expect(NutritionLabelParser.parseEuInt('500'), equals(500));
    });

    test('returns null for invalid input', () {
      expect(NutritionLabelParser.parseEuInt('abc'), isNull);
    });
  });

  group('NutritionLabelParser.formatEuNumber()', () {
    test('formats integers without decimals', () {
      expect(NutritionLabelParser.formatEuNumber(11.0), equals('11'));
      expect(NutritionLabelParser.formatEuNumber(209.0), equals('209'));
    });

    test('formats decimals with comma', () {
      expect(NutritionLabelParser.formatEuNumber(22.5), equals('22,5'));
      expect(NutritionLabelParser.formatEuNumber(0.09), equals('0,1'));
    });
  });

  group('NutritionLabelParser.parse() column layouts from ocr rows', () {
    test('reads the per-100g column of a two-column English grid', () {
      final rows =
          OcrLayout.groupRows(OcrLayout.parseHocrWords(enColumnHocr));

      final facts = NutritionLabelParser.parseRows(rows);

      // The printed 342 kcal come from the engine reading 1430 kJ.
      expect(facts.kcal100g, closeTo(341.78, 0.01));
      expect(facts.protein100g, equals(12.59));
      expect(facts.carbohydrates100g, equals(3.29));
      expect(facts.sugars100g, equals(3.29));
      expect(facts.salt100g, equals(0.06));
      expect(facts.fat100g, isNull);
    });

    test('reads the Bulgarian grid whose headers the engine dropped', () {
      final rows =
          OcrLayout.groupRows(OcrLayout.parseHocrWords(bgColumnHocr));

      final facts = NutritionLabelParser.parseRows(rows);

      expect(facts.kcal100g, closeTo(250.96, 0.01));
      // The engine dropped the whole per-100g protein cell, so only the
      // misread serving value survives; the flat text cannot tell them apart.
      expect(facts.protein100g, equals(3.0));
      expect(facts.fat100g, equals(11.0));
      expect(facts.carbohydrates100g, equals(4.77));
    });

    test('net weight survives row reconstruction', () {
      final rows =
          OcrLayout.groupRows(OcrLayout.parseHocrWords(enColumnHocr));

      expect(
        NutritionLabelParser.parseNetWeightGrams(OcrLayout.rowsToText(rows)),
        equals(500),
      );
    });

    test('prefers the per-100g column over the serving column', () {
      final rows = [
        OcrRow([
          word('per', 563, 108),
          word('100', 653, 108),
          word('g', 749, 108),
          word('per', 793, 108),
          word('30', 882, 108),
          word('g', 958, 108),
        ]),
        OcrRow([
          word('Protein', 84, 478),
          word('12,5', 564, 478),
          word('г', 650, 478),
          word('3,8', 793, 478),
          word('г', 856, 478),
        ]),
      ];

      final facts = NutritionLabelParser.parseRows(rows);

      expect(facts.protein100g, equals(12.5));
    });

    test('reads a merged header row without picking up 100 as a value', () {
      final rows = [
        OcrRow([
          word('Белтъци', 84, 268),
          word('на', 300, 268),
          word('100', 380, 268),
          word('г', 450, 268),
          word('12,5', 564, 268),
          word('г', 640, 268),
          word('на', 793, 268),
          word('30', 882, 268),
          word('г', 958, 268),
        ]),
      ];

      expect(NutritionLabelParser.parseRows(rows).protein100g, equals(12.5));
    });

    test('flat row labels keep their existing behaviour', () {
      final rows = [
        OcrRow([
          word('Средни', 84, 108),
          word('стойности', 269, 108),
          word('за', 269 + 220, 108),
          word('100', 564, 108),
          word('г', 630, 108),
        ]),
        OcrRow([
          word('Енергийна', 84, 266),
          word('стойност:', 296, 266),
          word('1050', 564, 266),
          word('кДж', 666, 266),
          word('(250', 563, 372),
          word('ккал)', 657, 372),
        ]),
        OcrRow([
          word('Белтъци:', 84, 898),
          word('11,0', 564, 898),
          word('г', 660, 898),
        ]),
      ];

      final facts = NutritionLabelParser.parseRows(rows);

      expect(facts.kcal100g, equals(250));
      expect(facts.protein100g, equals(11.0));
    });
  });

  group('NutritionFacts', () {
    test('equal facts have equal hashCodes', () {
      const facts1 = NutritionFacts(kcal100g: 61, protein100g: 11);
      const facts2 = NutritionFacts(kcal100g: 61, protein100g: 11);
      expect(facts1, equals(facts2));
      expect(facts1.hashCode, equals(facts2.hashCode));
    });

    test('different facts are not equal', () {
      const facts1 = NutritionFacts(kcal100g: 61, protein100g: 11);
      const facts2 = NutritionFacts(kcal100g: 61, protein100g: 12);
      expect(facts1, isNot(equals(facts2)));
    });

    test('isEmpty is true only when every value is missing', () {
      expect(const NutritionFacts().isEmpty, isTrue);
      expect(const NutritionFacts(kcal100g: 100).isEmpty, isFalse);
    });
  });
}
