# Trace SwiftUI view updates with Instruments

An elapsed-time label changes every second. The title of episode 742 does not. Should the view that owns the entire library subscribe to that clock?

Study 12 puts a one-second counter above the episode list. The two versions share one clock, one row implementation and the same data. A toggle changes which view subscribes to the timer.

## Isolate the dependency

Playback is a reference object. The feed holds it in State so that the instance stays alive across view updates. In the narrow version only Meter uses ObservedObject to subscribe to ticks.

```swift
final class Playback: ObservableObject { @Published var tick = 0 }
struct Meter: View {
    @ObservedObject var clock: Playback
    var body: some View { Text("Elapsed  ·  \(clock.tick) s").monospacedDigit() }
}
```

[Open the source](https://github.com/shabeebhasan/native-ui-fieldnotes/blob/main/ios/Fieldnotes/FieldnotesApp.swift#L266-L270)

Turn on Observe in parent to move that subscription up the tree. ParentFeed reads the same tick while also returning Rows.

```swift
struct ParentFeed: View {
    @ObservedObject var clock: Playback
    var body: some View { Text("Elapsed  ·  \(clock.tick) s"); Rows() }
}
```

[Open the source](https://github.com/shabeebhasan/native-ui-fieldnotes/blob/main/ios/Fieldnotes/FieldnotesApp.swift#L295-L298)

A parent body evaluation does not automatically mean all 1,000 rows were rendered. SwiftUI can skip unchanged subtrees. Counting body calls and measuring frame time answer different questions.

## Run a controlled trace

1. Open the project in Xcode and choose Product → Profile. Select the SwiftUI instrument.
2. Open study 12 and leave the list still for ten seconds with the switch off.
3. Enable the switch. Ignore the transition itself because changing branches can rebuild the list. Record a second ten-second interval.
4. Compare updates for Meter, ParentFeed and Rows. Then repeat the same scroll gesture in each configuration.

The capture mode automatically switches the observer for illustration. Leave CAPTURE unset during profiling. That keeps scripted scrolling out of the comparison.

If both traces look similar, record that result. The next place to look might be thumbnail decoding or layout work. This sample intentionally uses generated artwork and makes no numerical performance claim.

## Further reading

[Apple · creating-performant-scrollable-stacks](https://developer.apple.com/documentation/swiftui/creating-performant-scrollable-stacks)

[Run study 12](https://github.com/shabeebhasan/native-ui-fieldnotes#run-locally) · [Watch the demo](https://shabeeb.baydot.net/blog/swiftui-instruments-view-updates/)
