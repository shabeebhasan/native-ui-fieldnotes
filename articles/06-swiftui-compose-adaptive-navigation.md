# Adaptive navigation in SwiftUI and Jetpack Compose

Rotate a tablet while an album is open. If the detail disappears, inspect who owns the selection before changing the layout. Replacing a tab bar with a rail can also replace the view that stored the selected item.

This library has six albums on iOS and three top-level destinations in the Android navigation sample. Both keep their selection outside the individual rows.

## Give the split view room to navigate

A SwiftUI split view can present the sidebar and detail side by side, or fold them into a compact navigation experience. In my first simulator capture the library sat inside another navigation stack. The toolbar appeared above an empty screen. I moved the split view to the root of that study so it could manage its own columns.

```swift
NavigationSplitView {
    List(albums.indices, id: \.self, selection: $selection) { i in
        NavigationLink(value: i) { Label(albums[i], systemImage: "waveform") }
    }.navigationTitle("Library")
} detail: {
    if let i = selection, albums.indices.contains(i) {
        VStack { Cover(index: i).aspectRatio(1,contentMode: .fit)
            Text(albums[i]).font(.title) }.padding()
    } else { Text("Select an album") }
}
```

[Open the source](https://github.com/shabeebhasan/native-ui-fieldnotes/blob/main/ios/Fieldnotes/FieldnotesApp.swift#L133-L148)

The detail handles an absent selection and checks the index before reading the array. That second guard is easy to miss when working with a fixed demo dataset. Use persistent IDs for a changing collection.

## Android has a different layout decision

NavigationSuiteScaffold chooses a navigation component for the available window. A top-level destination and a selected list row do different jobs. The Android example keeps the three albums as destinations so you can observe a bar changing to a rail without writing a second navigation graph.

```kotlin
var selected by rememberSaveable { mutableIntStateOf(0) }
NavigationSuiteScaffold(navigationSuiteItems={
    albums.take(3).forEachIndexed { index,title ->
        item(selected=selected==index,onClick={selected=index},icon={Text("0${index+1}")},label={Text(title)})
    }
}) {
    Column(Modifier.safeDrawingPadding().padding(24.dp)) {
        Text(albums[selected],style=MaterialTheme.typography.headlineMedium)
        Cover(selected,Modifier.padding(top=20.dp).fillMaxWidth().height(280.dp))
    }
}
```

[Open the source](https://github.com/shabeebhasan/native-ui-fieldnotes/blob/main/android/app/src/main/java/dev/fieldnotes/Studies.kt#L120-L130)

## Test the return path

Start on the second album. Resize the window in both directions, then navigate back and forward. Check that the highlighted item, heading and artwork still refer to the same album. Also try starting the iOS study with no album selected. A deliberate empty-state prompt is much easier to diagnose than a blank detail pane.

The phone clip covers compact navigation. To test the wider case, run on a tablet or resize a resizable emulator window.

## Further reading

[Apple · navigationsplitview](https://developer.apple.com/documentation/swiftui/navigationsplitview) · [Android · build-adaptive-navigation](https://developer.android.com/develop/ui/compose/layouts/adaptive/build-adaptive-navigation)

[Run study 06](https://github.com/shabeebhasan/native-ui-fieldnotes#run-locally) · [Watch the demo](https://shabeeb.baydot.net/blog/swiftui-compose-adaptive-navigation/)

[SwiftUI project](https://github.com/shabeebhasan/native-ui-fieldnotes/tree/main/ios) · [Android project](https://github.com/shabeebhasan/native-ui-fieldnotes/tree/main/android)
