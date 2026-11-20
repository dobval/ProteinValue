# ProteinValue

Android App for adding and managing food entries with price, weight, protein/100g, kcal/100g. The goal is to gain insights on protein-dense, cheap, low-calorie foods.
Ever wondered if powdered protein offers more than skyr, meat etc? Well I sure did, so I made this.
foods.

<div align="center">
    <img src="https://github.com/user-attachments/assets/02b22067-d75b-4b25-b5f5-d38134b0163b" align=center width=300>
    <img src="https://github.com/user-attachments/assets/ec36c034-386e-4b41-801f-d144dea5438d" align=center width=300>
    <img src="https://github.com/user-attachments/assets/98f92a64-5061-4206-86b2-059e7c73bba6" align=center width=300>
    <img src="https://github.com/user-attachments/assets/bbc71091-4257-4cb7-aa48-abb7b1c03de7" align=center width=300>
</div>

## Setup

### Prerequisites

Ensure you have the following installed:
- [Android Studio](https://developer.android.com/studio)
- [Flutter](https://flutter.dev/docs/get-started/install) (for Dart)
- [Dart SDK](https://dart.dev/get-dart)
- [Kotlin](https://kotlinlang.org/docs/tutorials/getting-started.html)
- [Git](https://git-scm.com/book/en/v2/Getting-Started-Installing-Git)

### Installation

1. **Clone the repository**:
    ```bash
    git clone https://github.com/dobval/ProteinValue.git
    cd ProteinValue
    ```

2. **Install dependencies**:
    For Dart (Flutter):
    ```bash
    flutter pub get
    ```

    For Kotlin (using Gradle):
    ```bash
    ./gradlew build
    ```

### Running the Project

Build and debug in Android Studio or
use the command line:
```bash
flutter run
```

## Label Scanning

The scan button on the food list replaces manual entry: photograph the nutrition table (EU labels in any language), confirm the recognised protein and kcal per 100 g, optionally capture the package front to read the net weight, then verify and save. Manual entry stays available from the scan dialog as a fallback.

Recognition runs fully offline with the FOSS [Tesseract](https://github.com/tesseract-ocr/tesseract) engine (Apache-2.0, bundled `eng` and `bul` traineddata from [tessdata_fast](https://github.com/tesseract-ocr/tessdata_fast)) — no Google Play Services, so F-Droid builds stay clean. The models read Latin and Cyrillic text, and the parser folds accents and transliterates Cyrillic onto Latin stems, so row names are recognised across EU languages plus Bulgarian, with comma or dot decimals.

Column-style tables (nutrient names on the left, values under a `per 100 g` / `per serving` header) are reconstructed from word geometry: Tesseract's hOCR word boxes are grouped back into visual rows and the per-serving column is filtered out, so the parser always reads the per-100 g value even when the engine linearises the table into separate text blocks.
