import 'dart:math' as math;
import 'dart:typed_data';

import 'ocr_layout.dart';

/// The pixels of a label photo, four bytes (RGBA) per pixel.
class RgbaImage {
  final Uint8List bytes;
  final int width;
  final int height;

  const RgbaImage(this.bytes, this.width, this.height);

  int luminance(int x, int y) {
    final i = (y * width + x) * 4;
    return (bytes[i] * 299 + bytes[i + 1] * 587 + bytes[i + 2] * 114) ~/ 1000;
  }
}

/// Tesseract often drops the space before the unit and reads "g" as a digit,
/// mostly "9", so "25 g" arrives as "259". The text alone cannot tell the two
/// apart, the ink can: a "g" starts lower than a digit and descends below the
/// baseline.
class UnitGlyphRepair {
  static final RegExp _startsWithDigit = RegExp(r'^\d');
  // A number, possibly with its unit, or a unit on its own.
  static final RegExp _number = RegExp(r'^([<>]?\d[\d.,]*g?|\d)$');
  static final RegExp _wholeNumber = RegExp(r'^\d+g$');
  static final RegExp _onesAsL = RegExp(r'^[1l]{2}g$');
  static final RegExp _splitUnit = RegExp(r'(9g|90|99)$');

  // Shares of the neighbouring digit's height. A real digit is level with it.
  static const double _minTopDrop = 0.12;
  static const double _minBottomDrop = 0.15;

  // A comma or full stop starts in the lower part of the line.
  static const double _minMarkTop = 0.55;

  static const int _minContrast = 40;

  static List<OcrWord> apply(List<OcrWord> words, RgbaImage image) => [
    for (final word in words)
      OcrWord(
        _textOf(word, words, image),
        word.left,
        word.top,
        word.right,
        word.bottom,
      ),
  ];

  /// The word's text, corrected where the printed glyphs contradict it.
  static String _textOf(OcrWord word, List<OcrWord> words, RgbaImage image) {
    var text = word.text;
    // "11 g" also arrives as "llg" or "1lg".
    if (_onesAsL.hasMatch(text)) text = text.replaceAll('l', '1');
    if (!_number.hasMatch(text)) return text;
    final glyphs = _glyphs(word, image);
    if (glyphs.isEmpty) return text;
    final unit = glyphs.last;

    final _Glyph? digit;
    if (glyphs.length == 1) {
      // A detached unit ("per 100 9") is compared with the number before it.
      if (text.length != 1) return text;
      final number = _numberBefore(word, words);
      digit = number == null ? null : _digitAmong(_glyphs(number, image));
    } else {
      // Nearest full-height glyph, which skips "." and ",". The closest
      // neighbour keeps a tilted photo from looking like a descender.
      digit = _digitAmong(glyphs.sublist(0, glyphs.length - 1));
    }
    if (digit == null) return text;

    final height = digit.bottom - digit.top;
    if (unit.top - digit.top < height * _minTopDrop ||
        unit.bottom - digit.bottom < height * _minBottomDrop) {
      return text;
    }

    final number = glyphs.sublist(0, glyphs.length - 1);
    // Touching digits form one wide run, and then runs cannot be counted.
    final separate = number.every((g) => g.width <= height);

    // One "g" can come out as two characters: "9g", "90" or "99".
    if (separate &&
        text.length == glyphs.length + 1 &&
        _splitUnit.hasMatch(text)) {
      text = '${text.substring(0, text.length - 2)}g';
    } else if (!text.endsWith('g')) {
      text = '${text.substring(0, text.length - 1)}g';
    }
    if (!separate || !_wholeNumber.hasMatch(text)) return text;

    final digits = text.substring(0, text.length - 1);
    final marks = [
      for (var i = 0; i < number.length; i++)
        if (number[i].top - digit.top > height * _minMarkTop) i,
    ];
    // A digit was lost ("11 g" read as "1g"): no number beats a wrong one.
    if (number.length - marks.length > digits.length) return 'g';
    // The decimal comma was lost ("17,5 g" read as "175g").
    if (marks.length == 1 &&
        marks.single > 0 &&
        marks.single < digits.length &&
        number.length == digits.length + 1) {
      return '${digits.substring(0, marks.single)},'
          '${digits.substring(marks.single)}g';
    }
    return text;
  }

  static _Glyph? _digitAmong(List<_Glyph> glyphs) {
    if (glyphs.isEmpty) return null;
    final tallest = glyphs.map((g) => g.bottom - g.top).reduce(math.max);
    return glyphs.lastWhere((g) => (g.bottom - g.top) * 3 >= tallest * 2);
  }

  static OcrWord? _numberBefore(OcrWord unit, List<OcrWord> words) {
    OcrWord? best;
    for (final word in words) {
      if (word.right > unit.left || !_startsWithDigit.hasMatch(word.text)) {
        continue;
      }
      final overlap =
          math.min(word.bottom, unit.bottom) - math.max(word.top, unit.top);
      final gap = unit.left - word.right;
      if (overlap <= 0 || gap > (unit.bottom - unit.top) * 2) continue;
      if (best == null || word.right > best.right) best = word;
    }
    return best;
  }

  /// Ink extents inside the word box, one entry per run of inked columns.
  static List<_Glyph> _glyphs(OcrWord word, RgbaImage image) {
    final left = math.max(0, word.left);
    final top = math.max(0, word.top);
    final right = math.min(image.width, word.right);
    final bottom = math.min(image.height, word.bottom);
    if (right <= left || bottom <= top) return const [];

    var darkest = 255;
    var lightest = 0;
    for (var y = top; y < bottom; y++) {
      for (var x = left; x < right; x++) {
        final value = image.luminance(x, y);
        darkest = math.min(darkest, value);
        lightest = math.max(lightest, value);
      }
    }
    if (lightest - darkest < _minContrast) return const [];
    final threshold = (darkest + lightest) / 2;

    // Light-on-dark labels: the pixels just around the box are background.
    var around = 0;
    var samples = 0;
    final above = math.max(0, top - 2);
    final below = math.min(image.height - 1, bottom + 1);
    for (var x = left; x < right; x++) {
      around += image.luminance(x, above) + image.luminance(x, below);
      samples += 2;
    }
    final darkInk = around / samples > threshold;

    final glyphs = <_Glyph>[];
    int? runTop;
    var runBottom = 0;
    var runStart = 0;
    for (var x = left; x <= right; x++) {
      int? first;
      var end = 0;
      if (x < right) {
        for (var y = top; y < bottom; y++) {
          if ((image.luminance(x, y) < threshold) == darkInk) {
            first ??= y;
            end = y + 1;
          }
        }
      }
      if (first != null) {
        if (runTop == null) runStart = x;
        runTop = math.min(runTop ?? first, first);
        runBottom = math.max(runBottom, end);
      } else if (runTop != null) {
        glyphs.add(_Glyph(runTop, runBottom, x - runStart));
        runTop = null;
        runBottom = 0;
      }
    }
    return glyphs;
  }
}

class _Glyph {
  final int top;
  final int bottom;
  final int width;

  const _Glyph(this.top, this.bottom, this.width);
}
