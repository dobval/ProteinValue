import 'package:image_picker/image_picker.dart';
import 'package:tesseract_ocr/ocr_engine_config.dart';
import 'package:tesseract_ocr/tesseract_ocr.dart';
import '../models/label_scan_result.dart';
import '../utils/nutrition_label_parser.dart';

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

abstract class LabelTextRecognizer {
  Future<String> recognize(String imagePath);
}

/// Fully offline FOSS recognition (Apache-2.0 Tesseract, no Play Services).
/// The bundled English model already covers digits and Latin letters, so the
/// accent-folding parser reads EU labels in all supported languages.
class TesseractLabelRecognizer implements LabelTextRecognizer {
  static const String _language = 'eng';

  const TesseractLabelRecognizer();

  @override
  Future<String> recognize(String imagePath) {
    return TesseractOcr.extractText(
      imagePath,
      config: const OCRConfig(
        language: _language,
        engine: OCREngine.tesseract,
        options: {
          TesseractConfig.preserveInterwordSpaces: '1',
        },
      ),
    );
  }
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
    final rawText = await recognizer.recognize(imagePath);
    return LabelScanResult(
      facts: NutritionLabelParser.parse(rawText),
      netWeightGrams: NutritionLabelParser.parseNetWeightGrams(rawText),
    );
  }
}
