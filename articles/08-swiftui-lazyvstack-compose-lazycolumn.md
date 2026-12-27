# Scrolling 1,000 rows in SwiftUI and Compose

An album name repeats every six rows in this fixture. That is intentional. Use the album title as a key and a list of 1,000 episodes suddenly has just six identities. The visible symptom might be a jump, a misplaced selection or a duplicate-key failure.

Each row instead has an integer ID, a small generated cover and a fixed label. The dataset never reorders. A production feed that inserts episodes at the top needs a server ID rather than a position.

## Change one variable

On Android, toggle Build all rows. The two branches share the Episode composable. The eager branch composes every item in a scrollable column. LazyColumn can limit work to the visible area and nearby items.

```kotlin
private fun Episodes() {
    var eager by rememberSaveable { mutableStateOf(false) }
    TextButton({eager=!eager}) { Text(if(eager) "Use lazy rows" else "Build all rows") }
    if(eager) Column(Modifier.verticalScroll(rememberScrollState())) { repeat(1000) { Episode(it) } }
    else LazyColumn { items(1000,key={it}) { Episode(it) } }
}
```

[Open the source](https://github.com/shabeebhasan/native-ui-fieldnotes/blob/main/android/app/src/main/java/dev/fieldnotes/Studies.kt#L160-L165)

The SwiftUI version puts either a VStack or a LazyVStack inside a ScrollView. The same row definition supplies both branches. Switching branches can reset scroll position, so return to the top before each comparison.

## Measure the right delay

1. Launch the study in a release build and record time to the first usable screen.
2. Scroll the same distance with the same input. Record frame durations separately from startup.
3. Repeat each configuration three times. Keep device, operating system, thermal state and build flags in the notes.
4. Repeat with real thumbnail loading only after the fixture is understood.

A lazy list can reduce initial work and still hitch when a newly visible row needs expensive decoding. A fast first screen alone tells you very little about that case.

## What the clip establishes

The sample generates shapes locally, so it isolates layout and drawing from disk and network latency. The recording illustrates the traversal. It provides no frame-time measurement. Use Instruments on iOS or a system trace on Android before claiming a speedup.

## Further reading

[Apple · creating-performant-scrollable-stacks](https://developer.apple.com/documentation/swiftui/creating-performant-scrollable-stacks) · [Android · lists](https://developer.android.com/develop/ui/compose/lists)

[Run study 08](https://github.com/shabeebhasan/native-ui-fieldnotes#run-locally) · [Watch the demo](https://shabeeb.baydot.net/blog/swiftui-lazyvstack-compose-lazycolumn/)

[SwiftUI project](https://github.com/shabeebhasan/native-ui-fieldnotes/tree/main/ios) · [Android project](https://github.com/shabeebhasan/native-ui-fieldnotes/tree/main/android)
