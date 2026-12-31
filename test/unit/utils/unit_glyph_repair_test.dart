import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:proteinvalue/utils/ocr_layout.dart';
import 'package:proteinvalue/utils/unit_glyph_repair.dart';

/// A blank image with one solid block per glyph, given as [left, top, bottom].
RgbaImage drawGlyphs(List<List<int>> glyphs, {int paper = 255, int ink = 0}) {
  const width = 200;
  const height = 60;
  final bytes = Uint8List(width * height * 4)
    ..fillRange(0, width * height * 4, paper);
  for (final [left, top, bottom] in glyphs) {
    for (var y = top; y < bottom; y++) {
      for (var x = left; x < left + 10; x++) {
        bytes.fillRange((y * width + x) * 4, (y * width + x) * 4 + 3, ink);
      }
    }
  }
  return RgbaImage(bytes, width, height);
}

String repair(String text, RgbaImage image, {int right = 46, int bottom = 36}) {
  final word = OcrWord(text, 10, 10, right, bottom);
  return UnitGlyphRepair.apply([word], image).single.text;
}

void main() {
  const digits = [
    [10, 10, 30],
    [23, 10, 30],
  ];

  test('reads a descending last glyph as the unit g', () {
    final image = drawGlyphs([
      ...digits,
      [36, 15, 36],
    ]);
    expect(repair('259', image), equals('25g'));
  });

  test('keeps a 9 that sits level with the digits', () {
    final image = drawGlyphs([
      ...digits,
      [36, 10, 30],
    ]);
    expect(repair('259', image, bottom: 30), equals('259'));
  });

  test('also repairs a g read as another digit', () {
    final image = drawGlyphs([
      ...digits,
      [36, 15, 36],
    ]);
    expect(repair('250', image), equals('25g'));
  });

  test('reads one g recognised as two characters', () {
    final image = drawGlyphs([
      ...digits,
      [36, 15, 36],
    ]);
    expect(repair('239g', image), equals('23g'));
    expect(repair('1190', image), equals('11g'));
  });

  test('restores a lost decimal comma', () {
    final image = drawGlyphs([
      ...digits,
      [36, 25, 34],
      [49, 10, 30],
      [62, 15, 36],
    ]);
    expect(repair('1759', image, right: 74), equals('17,5g'));
  });

  test('drops a number that lost a digit', () {
    final image = drawGlyphs([
      ...digits,
      [36, 15, 36],
    ]);
    expect(repair('1g', image), equals('g'));
  });

  test('reads the letter l before the unit as the digit 1', () {
    final image = drawGlyphs([
      ...digits,
      [36, 15, 36],
    ]);
    expect(repair('llg', image), equals('11g'));
  });

  test('handles light text on a dark label', () {
    final image = drawGlyphs(
      [
        ...digits,
        [36, 15, 36],
      ],
      paper: 0,
      ink: 255,
    );
    expect(repair('259', image), equals('25g'));
  });

  test('keeps a 9 on a slightly tilted line', () {
    final image = drawGlyphs([
      [10, 10, 30],
      [23, 11, 31],
      [36, 12, 32],
    ]);
    expect(repair('259', image, bottom: 32), equals('259'));
  });

  test('repairs a detached unit after a number', () {
    final image = drawGlyphs([
      ...digits,
      [60, 15, 36],
    ]);
    const words = [OcrWord('11', 10, 10, 33, 30), OcrWord('9', 59, 15, 71, 36)];
    expect(UnitGlyphRepair.apply(words, image).last.text, equals('g'));
  });

  test('leaves words alone when the image has no contrast', () {
    final image = drawGlyphs([
      ...digits,
      [36, 15, 36],
    ], ink: 250);
    expect(repair('259', image), equals('259'));
  });
}
