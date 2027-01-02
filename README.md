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


## Study index

Select a numbered study from the launcher. On Android, use the system Back gesture to leave a study. On iOS, choose All studies. The capture scripts use built-in artwork and demonstration state only.

| Study | Article | Source | Recording |
| --- | --- | --- | --- |
| 01 · Both | [Liquid Glass in SwiftUI and a sharp mini player in Compose](https://shabeeb.baydot.net/blog/swiftui-liquid-glass-compose-mini-player/) | [Markdown](articles/01-glass.md) | [Watch](media/01.mp4) · [Still](media/01.webp) |
| 02 · iOS | [SwiftUI Liquid Glass buttons that merge and separate](https://shabeeb.baydot.net/blog/swiftui-liquid-glass-morphing/) | [Markdown](articles/02-swiftui-liquid-glass-morphing.md) | [Watch](media/02.mp4) · [Still](media/02.webp) |
| 03 · Android | [Jetpack Compose blur without fuzzy text](https://shabeeb.baydot.net/blog/compose-blur-background-sharp-text/) | [Markdown](articles/03-compose-blur-background-sharp-text.md) | [Watch](media/03.mp4) · [Still](media/03.webp) |
| 04 · Both | [Accessible glass controls in SwiftUI and Compose](https://shabeeb.baydot.net/blog/accessible-glass-controls-swiftui-compose/) | [Markdown](articles/04-accessible-glass-controls-swiftui-compose.md) | [Watch](media/04.mp4) · [Still](media/04.webp) |
| 05 · Both | [SceneStorage and rememberSaveable for an album picker](https://shabeeb.baydot.net/blog/swiftui-scenestorage-compose-remembersaveable/) | [Markdown](articles/05-swiftui-scenestorage-compose-remembersaveable.md) | [Watch](media/05.mp4) · [Still](media/05.webp) |
| 06 · Both | [Adaptive navigation in SwiftUI and Jetpack Compose](https://shabeeb.baydot.net/blog/swiftui-compose-adaptive-navigation/) | [Markdown](articles/06-swiftui-compose-adaptive-navigation.md) | [Watch](media/06.mp4) · [Still](media/06.webp) |
| 07 · Both | [Photo picker previews in SwiftUI and Android](https://shabeeb.baydot.net/blog/swiftui-android-photo-picker-thumbnail/) | [Markdown](articles/07-swiftui-android-photo-picker-thumbnail.md) | [Watch](media/07.mp4) · [Still](media/07.webp) |
| 08 · Both | [Scrolling 1,000 rows in SwiftUI and Compose](https://shabeeb.baydot.net/blog/swiftui-lazyvstack-compose-lazycolumn/) | [Markdown](articles/08-swiftui-lazyvstack-compose-lazycolumn.md) | [Watch](media/08.mp4) · [Still](media/08.webp) |
| 09 · Android | [Stop stale Jetpack Compose search results](https://shabeeb.baydot.net/blog/compose-search-cancellation-launchedeffect/) | [Markdown](articles/09-compose-search-cancellation-launchedeffect.md) | [Watch](media/09.mp4) · [Still](media/09.webp) |
| 10 · Android | [Shared element transitions for album art in Compose](https://shabeeb.baydot.net/blog/compose-shared-element-album-art/) | [Markdown](articles/10-compose-shared-element-album-art.md) | [Watch](media/10.mp4) · [Still](media/10.webp) |
| 11 · Android | [Measure Android startup with a Baseline Profile](https://shabeeb.baydot.net/blog/android-baseline-profile-startup-macrobenchmark/) | [Markdown](articles/11-android-baseline-profile-startup-macrobenchmark.md) | [Watch](media/11.mp4) · [Still](media/11.webp) |
| 12 · iOS | [Trace SwiftUI view updates with Instruments](https://shabeeb.baydot.net/blog/swiftui-instruments-view-updates/) | [Markdown](articles/12-swiftui-instruments-view-updates.md) | [Watch](media/12.mp4) · [Still](media/12.webp) |
| 13 · iOS | [Keep SwiftUI buttons visible when a title gets longer](https://shabeeb.baydot.net/blog/swiftui-viewthatfits-adaptive-buttons/) | [Markdown](articles/13-swiftui-viewthatfits-adaptive-buttons.md) | [Watch](media/13.mp4) · [Still](media/13.webp) |
| 14 · Android | [Wrap filter chips in Jetpack Compose with FlowRow](https://shabeeb.baydot.net/blog/jetpack-compose-flowrow-filter-chips/) | [Markdown](articles/14-jetpack-compose-flowrow-filter-chips.md) | [Watch](media/14.mp4) · [Still](media/14.webp) |
| 15 · iOS | [Empty library or no matches in SwiftUI?](https://shabeeb.baydot.net/blog/swiftui-empty-library-search-results/) | [Markdown](articles/15-swiftui-empty-library-search-results.md) | [Watch](media/15.mp4) · [Still](media/15.webp) |
| 16 · Android | [Keep expanded rows with their albums in a Compose LazyColumn](https://shabeeb.baydot.net/blog/compose-lazycolumn-stable-keys/) | [Markdown](articles/16-compose-lazycolumn-stable-keys.md) | [Watch](media/16.mp4) · [Still](media/16.webp) |
| 17 · iOS | [Keep the last SwiftUI row visible with safeAreaInset](https://shabeeb.baydot.net/blog/swiftui-safeareainset-bottom-bar/) | [Markdown](articles/17-swiftui-safeareainset-bottom-bar.md) | [Watch](media/17.mp4) · [Still](media/17.webp) |
| 18 · iOS | [Animate a delivery scooter in SwiftUI with TimelineView](https://shabeeb.baydot.net/blog/swiftui-delivery-rider-animation/) | [Markdown](articles/18-swiftui-delivery-rider-animation.md) | [Watch](media/18.mp4) · [Still](media/18.webp) |
| 19 · Android | [Build a looping delivery street with Jetpack Compose](https://shabeeb.baydot.net/blog/compose-delivery-rider-parallax/) | [Markdown](articles/19-compose-delivery-rider-parallax.md) | [Watch](media/19.mp4) · [Still](media/19.webp) |
| 20 · React Native | [Pause a React Native delivery animation without a jump](https://shabeeb.baydot.net/blog/react-native-rider-animation/) | [Markdown](articles/20-react-native-rider-animation.md) | [Watch](media/20.mp4) · [Still](media/20.webp) |
| 21 · Flutter | [Drive a Flutter delivery rider with one Ticker](https://shabeeb.baydot.net/blog/flutter-ticker-delivery-rider/) | [Markdown](articles/21-flutter-ticker-delivery-rider.md) | [Watch](media/21.mp4) · [Still](media/21.webp) |
| 22 · Comparison | [SwiftUI vs Compose vs React Native vs Flutter for animation](https://shabeeb.baydot.net/blog/swiftui-vs-compose-vs-react-native-vs-flutter/) | [Markdown](articles/22-swiftui-vs-compose-vs-react-native-vs-flutter.md) | [Watch](media/22.mp4) · [Still](media/22.webp) |
| 23 · iOS | [Keep a SwiftUI price steady when it gains a digit](https://shabeeb.baydot.net/blog/swiftui-stable-price-numeric-text/) | [Markdown](articles/23-swiftui-stable-price-numeric-text.md) | [Watch](media/23.mp4) · [Still](media/23.webp) |
| 24 · Android | [Fix Select all in Jetpack Compose when some rows are disabled](https://shabeeb.baydot.net/blog/compose-select-all-tristate-checkbox/) | [Markdown](articles/24-compose-select-all-tristate-checkbox.md) | [Watch](media/24.mp4) · [Still](media/24.webp) |
| 25 · iOS | [Fix the wrong year in SwiftUI dates with yyyy instead of YYYY](https://shabeeb.baydot.net/blog/swiftui-dateformatter-wrong-year/) | [Markdown](articles/25-swiftui-dateformatter-wrong-year.md) | [Watch](media/25.mp4) · [Still](media/25.webp) |
| 26 · Android | [Fix a Jetpack Compose progress bar stuck at zero until the last file](https://shabeeb.baydot.net/blog/compose-progress-stuck-at-zero/) | [Markdown](articles/26-compose-progress-stuck-at-zero.md) | [Watch](media/26.mp4) · [Still](media/26.webp) |
| 27 · iOS | [Stop a SwiftUI image from overflowing its frame with clipped()](https://shabeeb.baydot.net/blog/swiftui-scaledtofill-clip-thumbnail/) | [Markdown](articles/27-swiftui-scaledtofill-clip-thumbnail.md) | [Watch](media/27.mp4) · [Still](media/27.webp) |
| 28 · Android | [Keep the last Text visible in a Jetpack Compose Row with weight](https://shabeeb.baydot.net/blog/compose-row-weight-keep-duration-visible/) | [Markdown](articles/28-compose-row-weight-keep-duration-visible.md) | [Watch](media/28.mp4) · [Still](media/28.webp) |

## Reproduce a recording

- In the iOS scheme's Run environment, set LAB to a supported study number and CAPTURE to 1 for scripted changes. Remove both for manual testing.
- On Android, after installing the app, try `adb shell am start -S -n dev.fieldnotes/.MainActivity --ei lab 9 --ez capture true`. Scripted sequences are available for studies 3, 9, 10 and 11. Use `--ei lab 28` to cycle through the three track names. Omit the capture flag for manual selection.
- The photo study shows built-in covers in the recording. Choose your own image to exercise the picker. The player does not output audio.
- The benchmark module includes a generator and comparison test. See study 11 for separate commands. The emulator recording shows the journey only. No physical-device measurements or accessibility certification are claimed.

[Research briefs](ROADMAP.md) · [Editorial tasks](https://github.com/shabeebhasan/native-ui-fieldnotes/issues)

Open `board.html` from your checkout to load the issue status from GitHub. Published means that the article is live. Device-specific checks may still be open inside the issue.
