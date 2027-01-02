# Editorial roadmap

Start with the same player on both platforms. Reuse its library, search and covers in later experiments. The order follows implementation dependencies and reader questions. Search volume has not been measured.

## 01 · Liquid Glass in SwiftUI and a Compose mini player

Why do playback controls turn fuzzy when you blur a whole card?

Build matching play and solid-surface toggles. Compare iOS 26 glass, older material and a translucent Compose Surface.

**Acceptance check** — Confirm all three surfaces keep the glyph sharp. Check a small phone and large text.

[Apple · Applying-Liquid-Glass-to-custom-views](https://developer.apple.com/documentation/SwiftUI/Applying-Liquid-Glass-to-custom-views) · [Android · blur.modifier](https://developer.android.com/reference/kotlin/androidx/compose/ui/draw/blur.modifier)

## 02 · SwiftUI glass controls that merge and separate

What makes two nearby controls look like one piece of glass?

Build an expanding bookmark menu with GlassEffectContainer, spacing and stable glass IDs.

**Acceptance check** — Capture the spacing boundary and a Reduce Motion run.

[Apple · glasseffectcontainer](https://developer.apple.com/documentation/swiftui/glasseffectcontainer) · [Apple · accessibilityreducemotion](https://developer.apple.com/documentation/swiftui/environmentvalues/accessibilityreducemotion)

## 03 · Android blur without blurry text

How do you frost only the artwork?

Create a split view with blur on a background copy and a separate crisp foreground. Add an opaque API 30 fallback.

**Acceptance check** — Compare API 30 and 31 screenshots and record clipping at each edge.

[Android · blur.modifier](https://developer.android.com/reference/kotlin/androidx/compose/ui/draw/blur.modifier)

## 04 · When glass fails accessibility checks

Can a listener operate the player without seeing its icons?

Add VoiceOver and TalkBack labels, a grouped switch, large-text layouts and solid controls.

**Acceptance check** — Document focus order, measured contrast on light and dark art, and a screen-reader walkthrough.

[Apple · accessibilityreducetransparency](https://developer.apple.com/documentation/swiftui/environmentvalues/accessibilityreducetransparency) · [Android · semantics](https://developer.android.com/develop/ui/compose/accessibility/semantics)

## 05 · SwiftUI and Compose state after rotation or relaunch

Why did the selected episode reset?

Contrast transient view state, SceneStorage and rememberSaveable with durable favorites.

**Acceptance check** — Publish a matrix for rotation, scene recreation, process recreation and cold launch.

[Apple · scenestorage](https://developer.apple.com/documentation/swiftui/scenestorage) · [Android · state-saving](https://developer.android.com/develop/ui/compose/state-saving)

## 06 · From phone tabs to tablet navigation

Can you resize the library without losing the selected album?

Build a NavigationSplitView and an adaptive Compose navigation suite backed by stable album IDs.

**Acceptance check** — Resize the window in both directions, test back navigation and verify selection survives.

[Apple · navigationsplitview](https://developer.apple.com/documentation/swiftui/navigationsplitview) · [Android · build-adaptive-navigation](https://developer.android.com/develop/ui/compose/layouts/adaptive/build-adaptive-navigation)

## 07 · A photo picker for album covers

What happens when a user cancels or chooses a huge photo?

Implement PhotosPicker and PickVisualMedia, downsample a preview and show loading and failed states.

**Acceptance check** — Exercise cancel, repeat selection and a large image. Document memory and permission behavior.

[Apple · bringing-photos-picker-to-your-swiftui-app](https://developer.apple.com/documentation/photokit/bringing-photos-picker-to-your-swiftui-app) · [Android · photopicker](https://developer.android.com/training/data-storage/shared/photopicker)

## 08 · Smooth scrolling through 1,000 episodes

Which work is actually slowing down the list?

Generate deterministic episode fixtures, compare eager and lazy containers, then move thumbnail work off the scroll path.

**Acceptance check** — Record device, build mode and three comparable traces on each platform. Publish raw measurements.

[Apple · creating-performant-scrollable-stacks](https://developer.apple.com/documentation/swiftui/creating-performant-scrollable-stacks) · [Android · lists](https://developer.android.com/develop/ui/compose/lists)

## 09 · Compose search with cancellation

What if the first search finishes after the latest one?

Use LaunchedEffect keyed by query and a fake repository with controlled delays.

**Acceptance check** — Test rapid typing, empty query, navigation away and stale responses.

[Android · side-effects](https://developer.android.com/develop/ui/compose/side-effects)

## 10 · Shared album artwork in Compose

How can a thumbnail expand without a jump?

Build list-to-detail shared element transitions with stable keys and a simple fallback.

**Acceptance check** — Check reverse navigation, rapid taps and reduced motion.

[Android · shared-elements](https://developer.android.com/develop/ui/compose/animation/shared-elements)

## 11 · Measure Compose startup with Baseline Profiles

Does precompiling the library path help this app?

Create a Macrobenchmark journey and generate a profile for playback and library navigation.

**Acceptance check** — Compare release builds on one physical device. Include median, range and commands to reproduce.

[Android · baseline-profiles](https://developer.android.com/develop/ui/compose/performance/baseline-profiles)

## 12 · SwiftUI performance clinic for scrolling artwork

Why does changing one playback label update the library?

Compare broad state reads and a local observation boundary using an Instruments trace.

**Acceptance check** — Publish the minimal code diff and traces with identical scrolling and playback inputs.

[Apple · creating-performant-scrollable-stacks](https://developer.apple.com/documentation/swiftui/creating-performant-scrollable-stacks)

## 13 · Keep SwiftUI buttons visible when a title gets longer

How can an action stay readable when the album name grows?

Compare the same saved action at two widths and with a long title.

**Acceptance check** — Check the filled bookmark survives the change from a horizontal to a vertical layout.

[Reference 1](https://developer.apple.com/documentation/swiftui/viewthatfits) · [Reference 2](https://developer.apple.com/documentation/swiftui/view/fixedsize%28horizontal%3Avertical%3A%29)

## 14 · Wrap filter chips in Jetpack Compose with FlowRow

How can filter chips stay visible as the available width changes?

Wrap six different genre names in a resizable panel.

**Acceptance check** — Confirm the selected chip follows its label and remains visible as the panel narrows.

[Reference 1](https://developer.android.com/develop/ui/compose/layouts/flow) · [Reference 2](https://developer.android.com/develop/ui/compose/layouts/constraints-modifiers)

## 15 · Empty library or no matches in SwiftUI?

Which action should a SwiftUI list offer when the last row disappears?

Keep the query in place while removing and restoring the sample records.

**Acceptance check** — Check whitespace, duplicate titles, mixed case, a miss, empty data and recovery.

[Reference 1](https://developer.apple.com/documentation/swiftui/contentunavailableview/search%28text%3A%29)

## 16 · Keep expanded rows with their albums in a Compose LazyColumn

Why does the wrong row expand after a queue changes order?

Move the first album to the end and follow album #52 through the queue.

**Acceptance check** — Check that the open track count stays under Blue hour at all three positions.

[Reference 1](https://developer.android.com/develop/ui/compose/lists#item-keys)

## 17 · Keep the last SwiftUI row visible with safeAreaInset

How can a bottom bar grow without covering the last track?

Switch between an overlay and two inset heights while viewing the end of a twelve-track queue.

**Acceptance check** — Check that track 12 and its END marker appear above both inset heights.

[Reference 1](https://developer.apple.com/documentation/swiftui/view/safeareainset%28edge%3Aalignment%3Aspacing%3Acontent%3A%29-4s51l)

## 18 · Animate a delivery scooter in SwiftUI with TimelineView

How do the tires keep pace with a moving street?

Turn the wheels by the distance covered and bounce only the chassis.

**Acceptance check** — Watch the axles as the helmet rises and falls.

[Reference 1](https://developer.apple.com/documentation/SwiftUI/TimelineView)

## 19 · Build a looping delivery street with Jetpack Compose

How can a street scroll forever without a gap?

Place two repeating strips inside the viewport.

**Acceptance check** — Check the right edge as one strip wraps and the other continues.

[Reference 1](https://developer.android.com/develop/ui/compose/graphics/draw/modifiers)

## 20 · Pause a React Native delivery animation without a jump

How can multiple pieces of a delivery scene pause together?

Save the last elapsed time before resuming frame callbacks.

**Acceptance check** — Compare road movement, both wheels and route progress.

[Reference 1](https://reactnative.dev/docs/animations)

## 21 · Drive a Flutter delivery rider with one Ticker

Where should a scarf pivot as a scooter moves?

Position the rider inside a FittedBox and pivot the scarf at the collar.

**Acceptance check** — Compare how far the two ends of the scarf move.

[Reference 1](https://api.flutter.dev/flutter/scheduler/Ticker-class.html)

## 22 · SwiftUI vs Compose vs React Native vs Flutter for animation

Which parts of a delivery screen need to update on every frame?

Compare four recordings, audit state reads and trim transparent sprite margins.

**Acceptance check** — Reconstruct each original image byte for byte and compare 149 adjacent frame pairs per clip.

[Reference 1](https://developer.apple.com/documentation/xcode/understanding-and-improving-swiftui-performance) · [Reference 2](https://developer.android.com/develop/ui/compose/performance/phases) · [Reference 3](https://reactnative.dev/docs/animations) · [Reference 4](https://docs.flutter.dev/perf/best-practices)

## 23 · Keep a SwiftUI price steady when it gains a digit

How can a price gain a digit without moving its units column?

Change a cinema order from nine to ten tickets and compare centered and trailing totals against an orange rule.

**Acceptance check** — Confirm the price stays next to the line in Reserved mode and quantities stay between 1 and 12.

[Reference 1](https://developer.apple.com/documentation/swiftui/view/monospaceddigit%28%29) · [Reference 2](https://developer.apple.com/documentation/swiftui/contenttransition/numerictext%28value%3A%29)

## 24 · Fix Select all in Jetpack Compose when some rows are disabled

Why does Select all still show a dash after every available seat is checked?

Select individual seats and toggle the whole row while C3 stays sold out.

**Acceptance check** — Check Off, Indeterminate and On against the three available IDs and verify that an empty inventory yields Off.

[Reference 1](https://developer.android.com/develop/ui/compose/components/checkbox) · [Reference 2](https://developer.android.com/develop/ui/compose/accessibility/api-defaults)

## 25 · Fix the wrong year in SwiftUI dates with yyyy instead of YYYY

Why can a January receipt export with the previous year?

Switch between calendar and week years on three dates while the ISO calendar and UTC stay fixed.

**Acceptance check** — Verify January 1 and December 30 move in opposite directions with YYYY, then check that January 4 matches in both modes.

[Reference 1](https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/DataFormatting/Articles/dfDateFormatting10_4.html) · [Reference 2](https://developer.apple.com/documentation/foundation/date/formatstyle/symbol/yearforweekofyear) · [Reference 3](https://developer.apple.com/documentation/foundation/DateFormatter)

## 26 · Fix a Jetpack Compose progress bar stuck at zero until the last file

Why does a progress bar show 0% while the completed file count keeps rising?

Compare two conversion orders with five simulated files, undo a step or clear the queue.

**Acceptance check** — Verify three files show 0% and 60%, both bars reach 100% at five and an empty queue has no fraction.

[Reference 1](https://developer.android.com/develop/ui/compose/components/progress) · [Reference 2](https://developer.android.com/develop/ui/compose/quick-guides/content/create-progress-indicator)

## 27 · Stop a SwiftUI image from overflowing its frame with clipped()

Why does a wide SwiftUI image draw outside a square frame?

Compare fill, center crop and fit on a landscape cover. Switch to the original aspect ratio for a control.

**Acceptance check** — Check the sun and sail outside the square, hidden by the crop and visible within the fitted image. Check the 2:1 frame.

[Reference 1](https://developer.apple.com/documentation/swiftui/fitting-images-into-available-space) · [Reference 2](https://developer.apple.com/documentation/swiftui/view/clipped%28antialiased%3A%29)

## 28 · Keep the last Text visible in a Jetpack Compose Row with weight

Why does a track duration disappear even with ellipsis enabled on the title?

Switch between a short title, a long title and a filename while comparing two rows with identical text overflow settings.

**Acceptance check** — Check both rows show 4:08 for Dawn. Verify the weighted title leaves room for 4:08 and 1:12:36 on the two longer samples.

[Reference 1](https://developer.android.com/reference/kotlin/androidx/compose/foundation/layout/Row.composable) · [Reference 2](https://developer.android.com/reference/kotlin/androidx/compose/foundation/layout/RowScope) · [Reference 3](https://developer.android.com/develop/ui/compose/text/configure-layout)
