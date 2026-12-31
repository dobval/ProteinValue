import '../models/nutrition_facts.dart';
import 'ocr_layout.dart';

class NutritionLabelParser {
  static const double _kjPerKcal = 4.184;
  static const int _minPlausibleNetGrams = 5;
  static const int _maxPlausibleNetGrams = 50000;

  static final RegExp _numberPattern = RegExp(r'\d+(?:[.,]\d+)*');
  static final RegExp _kcalValuePattern =
      RegExp(r'(\d+(?:[.,]\d+)*)\s*(?:kcal|kkal)');
  static final RegExp _kjValuePattern =
      RegExp(r'(\d+(?:[.,]\d+)*)\s*(?:kdzh|kj)');
  static final RegExp _netMassPattern =
      RegExp(r'(\d+(?:[.,]\d+)*)\s*(kg|gr|g|l|ml)\b');
  static final RegExp _bareMassPattern =
      RegExp(r'^(?:e\s*)?(\d+(?:[.,]\d+)?)\s*(kg|gr|g|l|ml)\s*(?:e)?$');
  static final RegExp _leadingNumberPattern = RegExp(r'^\d');
  static final RegExp _whitespacePattern = RegExp(r'\s+');
  static final RegExp _groupedThousandsPattern =
      RegExp(r'^\d{1,3}([.,]\d{3})+$');

  static final List<RegExp> _energyPatterns = [
    RegExp(r'\bkcal\b'),
    ..._prefixPatterns(['energ', 'brennwert']),
  ];
  // 'eiwei' also matches OCR misreads of Eiweiß (EiweifS, EiweiB): the English
  // model has no ß in its alphabet.
  static final List<RegExp> _proteinPatterns = _prefixPatterns(
      ['protein', 'proteina', 'proteiini', 'eiwei', 'eiwit', 'bialko', 'belta']);
  static final List<RegExp> _saturatesPatterns = _prefixPatterns(
      ['satur', 'gesattig', 'gesaettig', 'verzadig', 'matt', 'mettet', 'tyydyt', 'nasyc', 'nasit']);
  static final List<RegExp> _sugarsPatterns = _prefixPatterns([
    'sugar',
    'zucker',
    'sucre',
    'suiker',
    'azuca',
    'acuca',
    'zucche',
    'socker',
    'sukker',
    'sokeri',
    'cukr',
    'cukie',
    'zahar',
  ]);
  static final List<RegExp> _saltPatterns = [
    ..._prefixPatterns(['salt', 'salz', 'zout', 'suola']),
    ..._wordPatterns(['sel', 'sale', 'sal', 'sol']),
  ];
  static final List<RegExp> _fibrePatterns = _prefixPatterns(
      ['fibr', 'fiber', 'ballast', 'vezel', 'kuitu', 'blonnik', 'vlaknin']);
  static final List<RegExp> _carbohydratesPatterns = _prefixPatterns([
    'carbohydrate',
    'kohlenhyd',
    'glucide',
    'koolhyd',
    'hidrato',
    'carboidrat',
    'kolhydrat',
    'kulhydrat',
    'karbohydrat',
    'hiilihyd',
    'weglowodan',
    'vaglehid',
  ]);
  static final List<RegExp> _fatPatterns = _prefixPatterns([
    'fat',
    'fett',
    'vet',
    'fedt',
    'gras',
    'grassi',
    'grasa',
    'gordura',
    'rasva',
    'tluszcz',
    'maznin',
  ]);
  static final List<RegExp> _netWeightPatterns = _prefixPatterns([
    'netto',
    'net weight',
    'net wt',
    'net mass',
    'poids net',
    'peso neto',
    'peso liquido',
    'contenido neto',
    'masa netto',
    'netno',
  ]);
  static const List<String> _portionMarkers = [
    'per',
    'pro',
    '100',
    'portion',
    'porzione',
    'porcja',
    'racija',
    'annos',
    'porsjon',
    'referens',
  ];

  static NutritionFacts parse(String rawText) {
    final lines = _normalisedLines(rawText);
    return NutritionFacts(
      kcal100g: _parseRow(lines, _energyPatterns, extractValue: _energyValue),
      protein100g: _parseGrams(lines, _proteinPatterns),
      saturates100g: _parseGrams(lines, _saturatesPatterns),
      sugars100g: _parseGrams(lines, _sugarsPatterns),
      salt100g: _parseGrams(lines, _saltPatterns),
      fibre100g: _parseGrams(lines, _fibrePatterns),
      carbohydrates100g: _parseGrams(lines, _carbohydratesPatterns),
      fat100g: _parseGrams(lines, _fatPatterns),
    );
  }

  /// A nutrient cannot weigh more than the 100 g it is part of, so a larger
  /// number is a misread and is reported as not found.
  static double? _parseGrams(List<String> lines, List<RegExp> patterns) {
    final value = _parseRow(lines, patterns);
    return value == null || value > 100 ? null : value;
  }

  /// Column-layout labels arrive as rows reconstructed from word boxes;
  /// the per-100 g column filter reduces them to the flat shape [parse] reads.
  static NutritionFacts parseRows(List<OcrRow> rows) =>
      parse(OcrLayout.per100gText(rows));

  static int? parseNetWeightGrams(String rawText) {
    final lines = _normalisedLines(rawText);
    return _gramsFromNetWeightLine(lines) ?? _gramsFromBareMassLine(lines);
  }

  static double? parseEuDouble(String raw) {
    var cleaned = raw
        .toLowerCase()
        .replaceAll(RegExp(r'[<>≤≥~≈]'), '')
        .replaceAll(_whitespacePattern, '')
        .replaceAll("'", '');
    if (cleaned.isEmpty) return null;
    final commaIndex = cleaned.indexOf(',');
    final dotIndex = cleaned.indexOf('.');
    if (commaIndex >= 0 && dotIndex >= 0) {
      cleaned = commaIndex > dotIndex
          ? cleaned.replaceAll('.', '').replaceAll(',', '.')
          : cleaned.replaceAll(',', '');
    } else if (commaIndex >= 0) {
      cleaned = _groupedThousandsPattern.hasMatch(cleaned)
          ? cleaned.replaceAll(',', '')
          : cleaned.replaceFirst(',', '.');
    } else if (dotIndex >= 0) {
      if (_groupedThousandsPattern.hasMatch(cleaned)) {
        cleaned = cleaned.replaceAll('.', '');
      }
    }
    return double.tryParse(cleaned);
  }

  static int? parseEuInt(String raw) => parseEuDouble(raw)?.round();

  static String formatEuNumber(double value) {
    final rounded = value.roundToDouble();
    if (value == rounded) return rounded.toInt().toString();
    return value.toStringAsFixed(1).replaceAll('.', ',');
  }

  /// Tesseract occasionally merges table rows into one line, so several
  /// fields may share a line and each reads the first number after its own
  /// keyword instead of claiming the line for itself.
  static double? _parseRow(
    List<String> lines,
    List<RegExp> patterns, {
    double? Function(String line)? extractValue,
  }) {
    for (var i = 0; i < lines.length; i++) {
      final match = _firstPatternMatch(lines[i], patterns);
      if (match == null) continue;
      final value =
          extractValue?.call(lines[i]) ?? _valueAfterMatch(lines[i], match);
      if (value != null) return value;
      final followerValue = _valueOnFollowingLine(lines, i);
      if (followerValue != null) return followerValue;
    }
    return null;
  }

  static double? _energyValue(String line) {
    final kcalMatch = _kcalValuePattern.firstMatch(line);
    if (kcalMatch != null) return parseEuDouble(kcalMatch.group(1)!);
    final kjMatch = _kjValuePattern.firstMatch(line);
    if (kjMatch != null) return parseEuDouble(kjMatch.group(1)!)! / _kjPerKcal;
    return _firstNumberOnLine(line);
  }

  static double? _firstNumberOnLine(String line) {
    final match = _numberPattern.firstMatch(line);
    if (match == null) return null;
    return parseEuDouble(match.group(0)!);
  }

  static double? _valueOnFollowingLine(List<String> lines, int index) {
    if (index + 1 >= lines.length) return null;
    final next = lines[index + 1];
    return _leadingNumberPattern.hasMatch(next)
        ? _firstNumberOnLine(next)
        : null;
  }

  static bool _matchesAny(String line, List<RegExp> patterns) =>
      patterns.any((pattern) => pattern.hasMatch(line));

  static RegExpMatch? _firstPatternMatch(String line, List<RegExp> patterns) {
    for (final pattern in patterns) {
      final match = pattern.firstMatch(line);
      if (match != null) return match;
    }
    return null;
  }

  static double? _valueAfterMatch(String line, RegExpMatch match) {
    final afterMatch = _numberPattern.firstMatch(line.substring(match.end));
    return afterMatch != null
        ? parseEuDouble(afterMatch.group(0)!)
        : _firstNumberOnLine(line);
  }

  static int? _gramsFromNetWeightLine(List<String> lines) {
    for (final line in lines) {
      if (_portionMarkers.any(line.contains)) continue;
      if (!_matchesAny(line, _netWeightPatterns)) continue;
      final grams =
          _gramsFromMassMatch(_netMassPattern.firstMatch(line));
      if (grams != null) return grams;
    }
    return null;
  }

  static int? _gramsFromBareMassLine(List<String> lines) {
    for (final line in lines) {
      final grams = _gramsFromMassMatch(_bareMassPattern.firstMatch(line));
      if (grams != null) return grams;
    }
    return null;
  }

  static int? _gramsFromMassMatch(RegExpMatch? match) {
    if (match == null) return null;
    final value = parseEuDouble(match.group(1)!);
    if (value == null) return null;
    final grams = switch (match.group(2)!) {
      'kg' || 'l' => value * 1000,
      _ => value,
    };
    final rounded = grams.round();
    if (rounded < _minPlausibleNetGrams || rounded > _maxPlausibleNetGrams) {
      return null;
    }
    return rounded;
  }

  static List<String> _normalisedLines(String rawText) {
    return rawText
        .toLowerCase()
        .split(RegExp(r'\r?\n'))
        .map(_foldAccents)
        .map((line) => line.replaceAll(_whitespacePattern, ' ').trim())
        .where((line) => line.isNotEmpty)
        .toList();
  }

  static String _foldAccents(String line) {
    const foldMap = <String, String>{
      'á': 'a', 'à': 'a', 'â': 'a', 'ä': 'a', 'ã': 'a', 'å': 'a', 'ą': 'a',
      'é': 'e', 'è': 'e', 'ê': 'e', 'ë': 'e', 'ę': 'e',
      'í': 'i', 'ì': 'i', 'î': 'i', 'ï': 'i',
      'ó': 'o', 'ò': 'o', 'ô': 'o', 'ö': 'o', 'õ': 'o', 'ø': 'o', 'ő': 'o',
      'ú': 'u', 'ù': 'u', 'û': 'u', 'ü': 'u', 'ů': 'u',
      'ý': 'y', 'ÿ': 'y',
      'ñ': 'n', 'ń': 'n',
      'ç': 'c', 'ć': 'c',
      'ß': 'ss',
      'ł': 'l',
      'đ': 'd',
      'ś': 's',
      'ź': 'z', 'ż': 'z',
      'æ': 'ae',
      // Cyrillic: the eng+bul models can emit either script for lookalike
      // glyphs, so everything folds onto the Latin stems.
      'а': 'a', 'б': 'b', 'в': 'v', 'г': 'g', 'д': 'd', 'е': 'e',
      'ж': 'zh', 'з': 'z', 'и': 'i', 'й': 'y', 'к': 'k', 'л': 'l',
      'м': 'm', 'н': 'n', 'о': 'o', 'п': 'p', 'р': 'r', 'с': 's',
      'т': 't', 'у': 'u', 'ф': 'f', 'х': 'h', 'ц': 'ts', 'ч': 'ch',
      'ш': 'sh', 'щ': 'sht', 'ъ': 'a', 'ы': 'y', 'ь': '', 'э': 'e',
      'ю': 'yu', 'я': 'ya', 'ё': 'e', 'ў': 'u', 'ї': 'yi', 'є': 'e',
      'ґ': 'g', 'ј': 'j', 'љ': 'lj', 'њ': 'nj', 'ќ': 'kj', 'џ': 'dz',
    };
    var folded = line;
    foldMap.forEach((accent, ascii) => folded = folded.replaceAll(accent, ascii));
    return folded;
  }

  static List<RegExp> _prefixPatterns(List<String> stems) =>
      stems.map((stem) => RegExp('\\b$stem')).toList();

  static List<RegExp> _wordPatterns(List<String> stems) =>
      stems.map((stem) => RegExp('\\b$stem\\b')).toList();
}
