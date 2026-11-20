import 'package:flutter_test/flutter_test.dart';
import 'package:proteinvalue/controllers/label_scan_controller.dart';

class FakeImageSource implements LabelImageSource {
  String? cameraPath;
  String? galleryPath;

  @override
  Future<String?> pickFromCamera() async => cameraPath;

  @override
  Future<String?> pickFromGallery() async => galleryPath;
}

class FakeTextRecognizer implements LabelTextRecognizer {
  FakeTextRecognizer(this.textByPath);

  final Map<String, String> textByPath;

  @override
  Future<LabelScanText> recognize(String imagePath) async {
    final text = textByPath[imagePath];
    if (text == null) throw ArgumentError('No text for $imagePath');
    return LabelScanText(text);
  }
}

void main() {
  const germanLabelText = '''
Brennwert 259 kJ / 61 kcal
Eiweiß 11,0 g
Nettogewicht 500 g
''';

  test('scanFromGallery parses facts and net weight from the photo text',
      () async {
    final controller = LabelScanController(
      imageSource: FakeImageSource()..galleryPath = '/tmp/label.jpg',
      recognizer: FakeTextRecognizer({'/tmp/label.jpg': germanLabelText}),
    );

    final result = await controller.scanFromGallery();

    expect(result, isNotNull);
    expect(result!.facts.protein100g, equals(11.0));
    expect(result.facts.kcal100g, equals(61.0));
    expect(result.netWeightGrams, equals(500));
    expect(result.isEmpty, isFalse);
  });

  test('scanFromCamera parses facts and net weight from the photo text',
      () async {
    final controller = LabelScanController(
      imageSource: FakeImageSource()..cameraPath = '/tmp/front.jpg',
      recognizer: FakeTextRecognizer({'/tmp/front.jpg': 'Skyr Natur\n500 g'}),
    );

    final result = await controller.scanFromCamera();

    expect(result, isNotNull);
    expect(result!.facts.isEmpty, isTrue);
    expect(result.netWeightGrams, equals(500));
  });

  test('returns null when the user cancels the photo picker', () async {
    final controller = LabelScanController(
      imageSource: FakeImageSource(),
      recognizer: FakeTextRecognizer({}),
    );

    final result = await controller.scanFromGallery();

    expect(result, isNull);
  });

  test('propagates recognizer errors', () async {
    final controller = LabelScanController(
      imageSource: FakeImageSource()..galleryPath = '/tmp/broken.jpg',
      recognizer: FakeTextRecognizer({}),
    );

    expect(
      controller.scanFromGallery(),
      throwsA(isA<ArgumentError>()),
    );
  });
}
