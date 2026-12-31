import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:tesseract_ocr/ocr_engine_config.dart';
import 'package:tesseract_ocr/src/io_helper.dart' as tessdata;
import 'package:tesseract_ocr/tesseract_ocr.dart';
import '../models/label_scan_result.dart';
import '../utils/nutrition_label_parser.dart';
import '../utils/ocr_layout.dart';
import '../utils/unit_glyph_repair.dart';

/// What a recognizer hands back for one label photo.
class LabelScanText {
  final String rawText;

  /// Words grouped into visual rows; empty when the engine only produced
  /// plain text.
  final List<OcrRow> rows;

  const LabelScanText(this.rawText, {this.rows = const []});
}

abstract class LabelTextRecognizer {
  Future<LabelScanText> recognize(String imagePath);
}

abstract class LabelImageSource {
  Future<String?> pickFromCamera();
  Future<String?> pickFromGallery();
}

class CameraGalleryImageSource implements LabelImageSource {
  static const double _maxImageWidth = 2048;
  static const int _imageQuality = 90;

  final ImagePicker _picker = ImagePicker();

  @override
  Future<String?> pickFromCamera() => _pickImage(ImageSource.camera);

  @override
  Future<String?> pickFromGallery() => _pickImage(ImageSource.gallery);

  Future<String?> _pickImage(ImageSource source) async {
    final image = await _picker.pickImage(
      source: source,
      maxWidth: _maxImageWidth,
      imageQuality: _imageQuality,
    );
    return image?.path;
  }
}

/// Fully offline FOSS recognition (Apache-2.0 Tesseract, no Play Services).
/// The bundled English and Bulgarian models cover Latin and Cyrillic, and the
/// parser folds both scripts onto the same Latin row stems.
///
/// Recognition goes through the plugin's `extractHocr` channel method so the
/// word boxes survive: column-based nutrition tables are only recoverable
/// from geometry, and the plugin's Dart wrapper only exposes plain text.
/// The channel contract is pinned by pubspec; plain text stays the fallback
/// if the contract ever breaks.
class TesseractLabelRecognizer implements LabelTextRecognizer {
  static const MethodChannel _channel = MethodChannel('tesseract_ocr');
  static const String _language = 'bul+eng';

  const TesseractLabelRecognizer();

  @override
  Future<LabelScanText> recognize(String imagePath) async {
    try {
      return await _recognizeWithLayout(imagePath);
    } on Exception {
      return LabelScanText(await _plainText(imagePath));
    }
  }

  Future<LabelScanText> _recognizeWithLayout(String imagePath) async {
    final tessData = await tessdata.loadTessDataToAppDocuments(
      TesseractOcr.TESS_DATA_CONFIG,
      TesseractOcr.TESS_DATA_PATH,
    );
    final hocr = await _channel.invokeMethod<String>('extractHocr', {
      'imagePath': imagePath,
      'tessData': tessData,
      'language': _language,
      'engine': 'tesseract',
    });
    final words = await _repairUnits(imagePath, hocr ?? '');
    final rows = OcrLayout.groupRows(words);
    return LabelScanText(OcrLayout.rowsToText(rows), rows: rows);
  }

  /// Best effort: if the photo cannot be decoded here, or decodes to another
  /// size than Tesseract saw, the words are used as recognised.
  Future<List<OcrWord>> _repairUnits(String imagePath, String hocr) async {
    final words = OcrLayout.parseHocrWords(hocr);
    try {
      final codec = await ui.instantiateImageCodec(
        await File(imagePath).readAsBytes(),
      );
      final image = (await codec.getNextFrame()).image;
      final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      final size = (image.width, image.height);
      image.dispose();
      codec.dispose();
      if (data == null || size != OcrLayout.parseHocrPageSize(hocr)) {
        return words;
      }
      return UnitGlyphRepair.apply(
        words,
        RgbaImage(data.buffer.asUint8List(), size.$1, size.$2),
      );
    } on Exception {
      return words;
    }
  }

  Future<String> _plainText(String imagePath) => TesseractOcr.extractText(
        imagePath,
        config: const OCRConfig(
          language: _language,
          engine: OCREngine.tesseract,
        ),
      );
}

class LabelScanController {
  final LabelImageSource imageSource;
  final LabelTextRecognizer recognizer;

  LabelScanController({
    LabelImageSource? imageSource,
    LabelTextRecognizer? recognizer,
  })  : imageSource = imageSource ?? CameraGalleryImageSource(),
        recognizer = recognizer ?? const TesseractLabelRecognizer();

  Future<LabelScanResult?> scanFromCamera() =>
      _scanLabel(imageSource.pickFromCamera());

  Future<LabelScanResult?> scanFromGallery() =>
      _scanLabel(imageSource.pickFromGallery());

  Future<LabelScanResult?> _scanLabel(Future<String?> imagePathFuture) async {
    final imagePath = await imagePathFuture;
    if (imagePath == null) return null;
    final scan = await recognizer.recognize(imagePath);
    return LabelScanResult(
      facts: scan.rows.isEmpty
          ? NutritionLabelParser.parse(scan.rawText)
          : NutritionLabelParser.parseRows(scan.rows),
      netWeightGrams:
          NutritionLabelParser.parseNetWeightGrams(scan.rawText),
    );
  }
}
