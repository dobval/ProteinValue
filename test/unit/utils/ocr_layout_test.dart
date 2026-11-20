import 'package:flutter_test/flutter_test.dart';
import 'package:proteinvalue/utils/ocr_layout.dart';

import 'column_label_hocr.dart';

OcrWord word(String text, int left, int top) =>
    OcrWord(text, left, top, left + text.length * 15, top + 30);

void main() {
  group('OcrLayout.parseHocrWords()', () {
    test('reads every ocrx_word span with its box', () {
      final words = OcrLayout.parseHocrWords(enColumnHocr);

      expect(words, hasLength(40));
      final protein = words.firstWhere((w) => w.text == 'Protein');
      expect(protein.left, equals(84));
      expect(protein.top, equals(477));
      expect(protein.centerX, equals((84 + 203) ~/ 2));
    });

    test('tolerates attributes between title and content', () {
      // word_1_12 carries lang='bul' after the title attribute.
      final words = OcrLayout.parseHocrWords(enColumnHocr);
      expect(words.map((w) => w.text), contains('500'));
    });
  });

  group('OcrLayout.groupRows()', () {
    test('re-joins the linearised column blocks into visual rows', () {
      final rows = OcrLayout.groupRows(
          OcrLayout.parseHocrWords(enColumnHocr));

      final proteinRow = rows
          .firstWhere((row) => row.words.any((w) => w.text == 'Protein'));
      expect(
        proteinRow.words.map((w) => w.text),
        equals(['Protein', '12.59', '3.8g']),
      );
    });

    test('keeps vertically separated rows apart', () {
      final rows = OcrLayout.groupRows(
          OcrLayout.parseHocrWords(bgColumnHocr));

      final names = rows
          .map((row) => row.words.map((w) => w.text).join(' '))
          .toList();
      expect(names, contains('Средни стойности'));
      expect(names, contains('Мазнини 11,0г 3,37'));
      expect(names, contains('Белтъци 3, 8г'));
      expect(names, contains('Нетно тегло: 500 г'));
    });
  });

  group('OcrLayout.per100gText()', () {
    test('strips the per-serving column from a two-column grid', () {
      final rows = OcrLayout.groupRows(
          OcrLayout.parseHocrWords(enColumnHocr));

      final text = OcrLayout.per100gText(rows);

      expect(text, contains('Energy 1430 kJ'));
      expect(text, contains('Protein 12.59'));
      expect(text, contains('Salt 0.06 g'));
      expect(text, contains('Net weight:'));
      expect(text, isNot(contains('3.8g')));
      expect(text, isNot(contains('429')));
      expect(text, isNot(contains('(103')));
      expect(text, isNot(contains('1.09')));
    });

    test('returns the full text when no column header is readable', () {
      final rows = OcrLayout.groupRows(
          OcrLayout.parseHocrWords(bgColumnHocr));

      // The engine dropped both header cells, so no per-100 g column can be
      // located and the flat text passes through unchanged.
      expect(OcrLayout.per100gText(rows), equals(OcrLayout.rowsToText(rows)));
    });

    test('cleans a header row merged into a nutrient row', () {
      final rows = [
        OcrRow([
          word('Protein', 84, 108),
          word('per', 300, 108),
          word('100', 380, 108),
          word('g', 450, 108),
          word('12.5', 564, 108),
          word('g', 620, 108),
          word('per', 793, 108),
          word('30', 882, 108),
          word('g', 958, 108),
        ]),
      ];

      expect(OcrLayout.per100gText(rows), equals('Protein 12.5 g'));
    });

    test('drops serving values when the columns are reversed', () {
      final rows = [
        OcrRow([
          word('на', 90, 108),
          word('30', 150, 108),
          word('г', 190, 108),
          word('на', 400, 108),
          word('100', 470, 108),
          word('г', 520, 108),
        ]),
        OcrRow([
          word('Белтъци', 90, 268),
          word('3,8', 150, 268),
          word('г', 190, 268),
          word('12,5', 470, 268),
          word('г', 530, 268),
        ]),
      ];

      expect(OcrLayout.per100gText(rows), equals('Белтъци 12,5 г'));
    });

    test('keeps plain rows intact', () {
      final rows = [
        OcrRow([
          word('Белтъци', 84, 268),
          word('11,0', 564, 268),
          word('г', 669, 268),
        ]),
        OcrRow([word('Нетно', 84, 1199), word('тегло:', 233, 1199)]),
      ];

      expect(OcrLayout.per100gText(rows),
          equals('Белтъци 11,0 г\nНетно тегло:'));
    });
  });

  group('OcrLayout.rowsToText()', () {
    test('joins rows in reading order', () {
      final rows = OcrLayout.groupRows(
          OcrLayout.parseHocrWords(enColumnHocr));

      final text = OcrLayout.rowsToText(rows);
      expect(text, contains('Net weight: 500 g'));
      expect(text, contains('Salt 0.06 g 0.02 g'));
    });
  });
}
