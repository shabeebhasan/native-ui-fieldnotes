# Native UI Fieldnotes

A series of small experiments in SwiftUI and Jetpack Compose by [Shabeeb Hasan](https://shabeeb.baydot.net). Each post starts with a UI problem you can reproduce, then shows the code and what to test.

**01 · [Liquid Glass in SwiftUI and a sharp mini player in Compose](articles/01-glass.md)**

The Night Radio demo places playback controls across a bright album cover. Switch between a solid panel and the platform treatment while changing the playback state. The player is a UI simulation with no audio or network dependency.

| Platform | Open | What to look for |
| --- | --- | --- |
| iOS | [SwiftUI](ios/Fieldnotes/FieldnotesApp.swift) | Native glass on iOS 26+, thick material on iOS 16–25 and a solid override for Reduce Transparency |
| Android | [Kotlin](android/app/src/main/java/dev/fieldnotes/MainActivity.kt) | Translucent Material 3 surface, sharp controls and a saved solid toggle on API 26+ |

## Run locally

Clone this repository and open the project for your platform.

- **iOS** — Open `ios/Fieldnotes.xcodeproj` in Xcode 26 or later. Select the Fieldnotes scheme and an iPhone simulator. Press Run. Use iOS 26 or later to see glass.
- **Android** — Open `android/` in Android Studio with Android SDK 35 and a JDK 17 or 21. Sync Gradle and press Run. For a debug APK from the command line use `cd android && ./gradlew :app:assembleDebug` with ANDROID_HOME configured.

Both debug builds compiled locally. Device accessibility and visual checks are tracked in [issue 1](https://github.com/shabeebhasan/native-ui-fieldnotes/issues/1).

## Follow the series

[12 research briefs](ROADMAP.md) · [Editorial tasks](https://github.com/shabeebhasan/native-ui-fieldnotes/issues)

Open `board.html` from your checkout to see the columns. It reads public GitHub issue labels on load and on refresh. Open a card title to update its status on GitHub. Use one workflow label per issue and close it after publication.
