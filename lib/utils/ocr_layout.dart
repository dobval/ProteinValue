import 'dart:math' as math;

/// One recognised word with its page position, straight out of hOCR.
class OcrWord {
  static final RegExp _digitPattern = RegExp(r'\d');

  final String text;
  final int left;
  final int top;
  final int right;
  final int bottom;

  const OcrWord(this.text, this.left, this.top, this.right, this.bottom);

  int get centerX => (left + right) ~/ 2;

  bool get hasDigit => _digitPattern.hasMatch(text);
}

/// A visual row of words sharing a vertical band, ordered left to right.
class OcrRow {
  final List<OcrWord> words;

  const OcrRow(this.words);
}

/// Turns hOCR output into layout-aware text.
///
/// Tesseract's layout analysis linearises column-based nutrition tables into
/// separate text blocks (row names first, then one block per value column),
/// so flat text loses the pairing between a nutrient and its per-100 g
/// value. Word boxes recover it: words sharing a vertical band are grouped
/// back into visual rows, and the per-serving column plus the column header
/// phrases are removed so the row parser sees one value per row.
class OcrLayout {
  static final RegExp _hocrWordPattern = RegExp(
    r"<span class='ocrx_word'[^>]*bbox (\d+) (\d+) (\d+) (\d+)[^>]*>([^<]+)</span>",
  );
  static final RegExp _headerNumberPattern =
      RegExp(r'^(\d+)(gr|g|ml|гр|г|мл|м)?$', caseSensitive: false);

  /// Markers that introduce a column header ("per 100 g", "на 100 г",
  /// "pro 100 g"). Raw and folded Cyrillic spellings are both listed because
  /// this layer sees raw OCR text, before the parser folds accents.
  static const List<String> _portionMarkers = [
    'per', 'na', 'pro', 'pour', 'za', 'por', 'je', 'на', 'за',
  ];
  static const List<String> _massUnits = ['g', 'gr', 'ml', 'г', 'гр', 'мл'];
  static const int _markerLookback = 2;

  static final RegExp _hocrPagePattern = RegExp(
    r"class='ocr_page'[^>]*bbox 0 0 (\d+) (\d+)",
  );

  /// Size of the image the word boxes refer to, or null if hOCR omits it.
  static (int, int)? parseHocrPageSize(String hocr) {
    final match = _hocrPagePattern.firstMatch(hocr);
    if (match == null) return null;
    return (int.parse(match.group(1)!), int.parse(match.group(2)!));
  }

  static List<OcrWord> parseHocrWords(String hocr) {
    final words = <OcrWord>[];
    for (final match in _hocrWordPattern.allMatches(hocr)) {
      words.add(OcrWord(
        _unescape(match.group(5)!),
        int.parse(match.group(1)!),
        int.parse(match.group(2)!),
        int.parse(match.group(3)!),
        int.parse(match.group(4)!),
      ));
    }
    return words;
  }

  static List<OcrRow> groupRows(List<OcrWord> words) {
    final sorted = List<OcrWord>.of(words)
      ..sort((a, b) => a.top.compareTo(b.top));
    final bands = <List<OcrWord>>[];
    final tops = <int>[];
    final bottoms = <int>[];
    for (final word in sorted) {
      var best = -1;
      var bestOverlap = 0;
      for (var i = 0; i < bands.length; i++) {
        final overlap = math.min<int>(word.bottom, bottoms[i]) -
            math.max<int>(word.top, tops[i]);
        if (overlap > bestOverlap) {
          best = i;
          bestOverlap = overlap;
        }
      }
      // Half of the word's height must sit inside the band: slightly skewed
      // photos stay on one row while separated table rows stay apart.
      if (best >= 0 && bestOverlap * 2 >= word.bottom - word.top) {
        bands[best].add(word);
        tops[best] = math.min(tops[best], word.top);
        bottoms[best] = math.max(bottoms[best], word.bottom);
      } else {
        bands.add([word]);
        tops.add(word.top);
        bottoms.add(word.bottom);
      }
    }
    return [
      for (final band in bands)
        OcrRow(List.unmodifiable(band..sort((a, b) => a.left.compareTo(b.left))))
    ];
  }

  static String rowsToText(List<OcrRow> rows) => rows
      .map((row) => row.words.map((word) => word.text).join(' '))
      .where((line) => line.isNotEmpty)
      .join('\n');

  /// Text restricted to the per-100 g column when the label carries a
  /// readable two-column header, the full text otherwise.
  static String per100gText(List<OcrRow> rows) {
    for (var r = 0; r < rows.length; r++) {
      final cells = _headerCells(rows[r]);
      if (cells.length < 2) continue;
      return _columnText(rows, r, cells);
    }
    return rowsToText(rows);
  }

  static String _columnText(
      List<OcrRow> rows, int headerIndex, List<_HeaderCell> cells) {
    final hundred = cells.firstWhere((c) => c.number == 100,
        orElse: () => cells.first);
    final next =
        cells.where((c) => c.start > hundred.start).toList();
    final slack = _averageHeight(rows[headerIndex]);
    final left = math.max(0, hundred.start - slack);
    final right = next.isEmpty ? null : next.first.start - slack;

    final excluded = <int>{};
    for (final cell in cells) {
      for (var i = cell.markerIndex ?? cell.numberIndex;
          i <= cell.endIndex;
          i++) {
        excluded.add(i);
      }
    }

    final lines = <String>[];
    for (var r = 0; r < rows.length; r++) {
      final kept = <String>[];
      for (var i = 0; i < rows[r].words.length; i++) {
        final word = rows[r].words[i];
        if (r == headerIndex && excluded.contains(i)) continue;
        if (right != null && word.centerX >= right) continue;
        // Numbers outside the per-100 g column are foreign values (net
        // weight, prices, the per-serving column); row names survive so the
        // parser can still find its keywords, orphaned units do not.
        if (word.centerX < left &&
            (word.hasDigit ||
                _massUnits.contains(word.text.toLowerCase()))) {
          continue;
        }
        kept.add(word.text);
      }
      if (kept.isNotEmpty) lines.add(kept.join(' '));
    }
    return lines.join('\n');
  }

  static List<_HeaderCell> _headerCells(OcrRow row) {
    final cells = <_HeaderCell>[];
    final lowered = [for (final word in row.words) word.text.toLowerCase()];
    for (var i = 0; i < lowered.length; i++) {
      final match = _headerNumberPattern.firstMatch(lowered[i]);
      if (match == null) continue;
      final number = int.parse(match.group(1)!);
      final markerIndex = _precedingMarkerIndex(lowered, i);
      final unitAfter = _isMassUnit(lowered, i + 1);
      final isHeader = markerIndex != null ||
          (number == 100 && (match.group(2) != null || unitAfter));
      if (!isHeader) continue;
      cells.add(_HeaderCell(
        start: row.words[markerIndex ?? i].left,
        number: number,
        markerIndex: markerIndex,
        numberIndex: i,
        endIndex: unitAfter ? i + 1 : i,
      ));
    }
    cells.sort((a, b) => a.start.compareTo(b.start));
    return cells;
  }

  static int? _precedingMarkerIndex(List<String> lowered, int index) {
    for (var j = index - 1; j >= index - _markerLookback && j >= 0; j--) {
      if (_portionMarkers.contains(lowered[j])) return j;
      if (_headerNumberPattern.firstMatch(lowered[j]) != null) return null;
    }
    return null;
  }

  static bool _isMassUnit(List<String> lowered, int index) =>
      index < lowered.length && _massUnits.contains(lowered[index]);

  static int _averageHeight(OcrRow row) {
    if (row.words.isEmpty) return 0;
    final total = row.words.fold(
        0, (sum, word) => sum + word.bottom - word.top);
    return total ~/ row.words.length;
  }

  static String _unescape(String raw) => raw
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>')
      .replaceAll('&quot;', '"')
      .replaceAll('&apos;', "'")
      .replaceAll('&#39;', "'")
      .replaceAll('&amp;', '&');
}

/// One column header cell: a marker or mass-unit number such as the "100" in
/// "per 100 g", tracked as a word-index phrase so merged header rows can be
/// cleaned before parsing.
class _HeaderCell {
  final int start;
  final int number;
  final int? markerIndex;
  final int numberIndex;
  final int endIndex;

  const _HeaderCell({
    required this.start,
    required this.number,
    required this.markerIndex,
    required this.numberIndex,
    required this.endIndex,
  });
}
