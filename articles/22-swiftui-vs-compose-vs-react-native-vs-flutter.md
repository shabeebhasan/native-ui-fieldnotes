# SwiftUI vs Compose vs React Native vs Flutter for animation

Watch the shop signs behind the courier. In the React Native recording they move steadily. In the Android recording they sometimes hold still and then jump. If I picked an architecture by watching these clips alone, I’d miss the most useful implementation detail in the whole experiment.

**I’d borrow the update pattern from Jetpack Compose.** It reads the animation clock inside the graphics layer, close to the pixels that move. React Native had the most continuous recorded motion on this particular run. Neither result tells me which phone used less power. The biggest saving I could verify across all four builds came from the artwork.

## One scooter, three different questions

Saffron draws seven original images in a 390 × 420 scene. A second copy of each street and skyline strip covers the wrap. The shop fronts travel 155 logical units per second, the skyline moves at 24% of that speed and each wheel has a radius of 30. The order bar repeats after 14 seconds. The pizza order stays the same.

That gives us three things we can check independently. Does the recording show continuous movement? How much UI code depends on each clock tick? How much space do the uncompressed images occupy?

## What the recordings actually show

I compared the first 7.5 seconds of the four individual MP4s. All four exports run at 20 frames per second. Each has 150 sampled frames in this window, giving 149 adjacent pairs. I cropped a 540 × 320 rectangle starting at pixel (0, 220) to keep the signs, road and rider in view and the order progress bar out.

| Recording | Nearly unchanged pairs | Share of pairs |
| --- | ---: | ---: |
| React Native, Expo Go on iOS | 0 / 149 | 0% |
| Flutter, iOS simulator | 3 / 149 | 2.0% |
| SwiftUI, iOS simulator | 11 / 149 | 7.4% |
| Jetpack Compose, Android emulator | 104 / 149 | 69.8% |

I counted a pair when its average absolute grayscale difference was below one level on a 0–255 scale. At thresholds of 0.5 and 2, the Android count ranged from 102 to 104. The other counts stayed the same. The [analysis script](https://github.com/shabeebhasan/native-ui-fieldnotes/blob/main/rider/audit.py) prints all three thresholds.

**These counts describe encoded video.** A 20 fps file samples once every 50 ms. It can hide missed display deadlines and repeat frames during capture. The clips came from separate runs with different runtimes, host load and screen heights. The Android run deserves a fresh device trace before anyone blames Compose. Even a perfect score here cannot establish 60 fps.

## Where each implementation spends work

| Demo | Clock | What changes on a tick |
| --- | --- | --- |
| SwiftUI | TimelineView | The timeline closure includes the scene and the order panel |
| Compose | withFrameNanos | Sprite layer properties and a separate progress callback read elapsed time |
| React Native | requestAnimationFrame | The root component receives new state and computes sprite styles and bar width |
| Flutter | Ticker | The Ride state rebuilds and moving children get new Stack positions |

This is a source review. Frameworks can reuse unchanged children. Calling a build function doesn’t prove that every pixel was painted again.

### SwiftUI — move the clock down the view tree

In the [SwiftUI source](https://github.com/shabeebhasan/native-ui-fieldnotes/blob/main/ios/Fieldnotes/FieldnotesApp.swift#L559), TimelineView encloses the ScrollView. The button and the food description are inside that closure. I’d keep pause state and the start time in the parent, then pass the same time origin to the scene and the progress view. The order description can sit outside both timelines. The bar could update ten times a second if that still looks smooth.

Use [Apple’s SwiftUI performance guide](https://developer.apple.com/documentation/xcode/understanding-and-improving-swiftui-performance) to compare body updates before and after. If the order panel already costs almost nothing, keep the simpler version.

### Jetpack Compose — read state where the movement happens

This is the important part of the [Android sprite modifier](https://github.com/shabeebhasan/native-ui-fieldnotes/blob/main/android/app/src/main/java/dev/fieldnotes/Saffron.kt#L36), shortened to the horizontal motion.

```kotlin
.graphicsLayer {
    val d = elapsed.doubleValue * 155
    translationX = ((x - d * speed % 780) * scale * density).toFloat()
}
```

Reading elapsed time here lets the street translate without the surrounding order details reading that value during composition. [Compose phases](https://developer.android.com/develop/ui/compose/performance/phases) explain why the location of a state read matters.

There’s still wasted work. Even the sky and shadow read the clock before multiplying by zero. I’d give those two static images fixed positions and check whether the number of layer updates falls. If drawing remains expensive, inspect the area covered by the two long strips before changing the clock.

### React Native — try a busy JavaScript thread

The [React Native version](https://github.com/shabeebhasan/native-ui-fieldnotes/blob/main/rider/react-native/App.js#L14) calls setTime from requestAnimationFrame. It looks good in this quiet scene. An order screen also has to handle incoming messages, recalculate prices and respond to taps.

I’d start by extracting the order panel and separating the bar from the moving sprites. Then I’d compare a native-driven translation and rotation against the current JavaScript loop while replaying the same order updates. As the [React Native animation guide](https://reactnative.dev/docs/animations) explains, the native driver supports transforms. Width is a layout property, so the current percentage-width bar needs a separate strategy. A clipped fill translated from the left keeps the same alignment.

### Flutter — keep layout stable while the shops move

In the [Flutter build](https://github.com/shabeebhasan/native-ui-fieldnotes/blob/main/rider/flutter/lib/main.dart#L31), a Ticker calls setState on Ride. The layer helper changes Positioned coordinates. I’d put the animation listener around the moving stack, keep each image as a reusable child and use Transform.translate for motion within a fixed box. That lets me test a paint change separately from a layout change.

Follow [Flutter’s performance guidance](https://docs.flutter.dev/perf/best-practices) and inspect build and raster times separately. A faster build with the same slow raster frames would send me back to the images.

## A smaller sprite set with identical source pixels

The rider occupied a full scene-sized transparent canvas. Most of the sky was also transparent in the two moving strips. I wrote an exporter that finds the visible bounds, rounds outward to the three-pixel grid and retains one logical unit of padding where possible.

| Sprite | Original logical size | Trimmed size | Placement offset |
| --- | --- | --- | --- |
| Town | 780 × 420 | 780 × 247 | (0, 118) |
| Street | 780 × 420 | 780 × 272 | (0, 148) |
| Rider | 390 × 420 | 235 × 242 | (70, 115) |

The other four images kept their sizes. Across seven unique images, width × height × four bytes dropped from **34.12 MiB to 21.86 MiB**, a **35.95% reduction** in raw RGBA storage. The script pastes each trimmed sprite back onto its original canvas and checks every byte. This assumes one full-resolution RGBA copy per unique image. Device decoding, cache reuse and graphics memory allocation can change actual memory use.

Run these commands from the repository root with Python 3, Pillow, Node and FFmpeg installed. Pick an output folder that doesn’t exist yet.

```sh
node rider/check.cjs
python3 rider/audit.py --export /tmp/saffron-sprites
```

The export includes frames.json. To try the rider, draw the smaller image at (70, 115 + bounce) using a 235 × 242 box. Keep the wheel anchors where they were and apply the scene scale once. The moving strips still wrap at 780. The published apps use the original art so the four recordings remain reproducible. Check seams at fractional scales before shipping the smaller set.

## How I’d choose for a production delivery app

For an existing app, I’d keep its framework and first measure the targeted change above. For a new Android screen I’d start with the Compose layer approach. For an iPhone-only product I’d use SwiftUI with a narrower timeline. For a shared app, a React team can test the native driver first. A Flutter team can keep one ticker and isolate its listeners. Switching stacks on the strength of a screen recording would be a costly guess.

For an actual efficiency comparison, run SwiftUI, Flutter and React Native on the same iPhone. Run Compose, Flutter and React Native on the same Android phone. Keep the two result tables separate. Use release builds for timing and separate profiling runs to diagnose slow frames.

1. Fix brightness and refresh rate. Warm the image cache, let the phone cool and rotate the run order.
2. Replay five 60-second rides per build without recording the screen. Include an identical burst of order updates. Record median and p95 frame time, missed deadlines and peak memory.
3. Pause for 30 seconds and check whether the animation callbacks stop. Background the app and check again. Measure power separately over longer repeated runs.
4. Change one variable at a time. Start with the trimmed sprites, then narrow the clock’s scope. Check the storefront seam and pause position after each change.

At 60 Hz the display has roughly 16.7 ms between refreshes. At 120 Hz it has 8.3 ms. I’d choose the simplest implementation that consistently meets the target on the slowest supported phone while an order is changing.

## Run each version

The four walkthroughs cover [SwiftUI timing](https://shabeeb.baydot.net/blog/swiftui-delivery-rider-animation/), [Compose parallax](https://shabeeb.baydot.net/blog/compose-delivery-rider-parallax/), [React Native transforms](https://shabeeb.baydot.net/blog/react-native-rider-animation/) and [Flutter’s scarf pivot](https://shabeeb.baydot.net/blog/flutter-ticker-delivery-rider/). The [setup notes](https://github.com/shabeebhasan/native-ui-fieldnotes/blob/main/rider/README.md) include the manual pause test.
