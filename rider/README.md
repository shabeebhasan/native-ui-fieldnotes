# Saffron · one delivery ride in four frameworks

The same original courier drives past a row of shops. The demo plays automatically. Pause the ride when a shop sign reaches the helmet and resume after five seconds. The sign, scarf, wheels and progress indicator should pick up where they stopped. This is a motion study with a looping order indicator. There is no network, account or live GPS tracking.

| Implementation | Entry point | Run |
| --- | --- | --- |
| SwiftUI | [SaffronRide](../ios/Fieldnotes/FieldnotesApp.swift#L558) | Open the Fieldnotes project in Xcode and select study 18. |
| Jetpack Compose | [SaffronRide](../android/app/src/main/java/dev/fieldnotes/Saffron.kt) | Open the android project in Android Studio and select study 19. |
| React Native | [App.js](react-native/App.js) | In react-native run `npm ci` then `npm start` with the SDK 56 Expo Go client. |
| Flutter | [main.dart](flutter/lib/main.dart) | Use the instructions below to generate a local runner. |

### Flutter

From the rider directory, with Flutter installed, use a new destination outside the repository.

```sh
dest="$(mktemp -d)/runner"
flutter create --platforms=ios,android --project-name=saffron_rider --org dev.fieldnotes --no-pub "$dest"
cp -R flutter/art flutter/lib flutter/pubspec.yaml flutter/pubspec.lock "$dest/"
cd "$dest"
flutter pub get
flutter run -t lib/main.dart
```

### Artwork and motion

[draw.cjs](art/draw.cjs) draws the seven PNG layers with vector primitives. The exported images are included. To edit the artwork, install @resvg/resvg-js and run `node art/draw.cjs` from this directory. iOS reads art directly. Copy new PNGs into react-native/art, flutter/art and ../android/app/src/main/res/drawable-nodpi before rebuilding. Run `node check.cjs` to check image parity and the motion arithmetic.

The logical frame is 390 × 420. Road speed is 155 units per second. A second 780-unit tile follows the first. The skyline scrolls at 0.24 of road speed. Each 30-unit radius wheel turns by distance / radius in radians. On the Android side this angle is converted to degrees. A small sine wave moves the body while the tires remain grounded. The scarf pivots at the right edge. The buttons pause the demo clock, not a real delivery.

[Watch all four simulator recordings together](comparison.mp4)

## Measure the recorded motion and trim sprite padding

Run `python3 rider/audit.py` from the repository root with Pillow and FFmpeg installed. Add `--export /tmp/saffron-sprites` for a new directory of trimmed PNGs and logical [x, y, width, height] frames. The exporter checks exact reconstruction and leaves app resources alone. [Read the experiment and its limitations](../articles/22-swiftui-vs-compose-vs-react-native-vs-flutter.md).
