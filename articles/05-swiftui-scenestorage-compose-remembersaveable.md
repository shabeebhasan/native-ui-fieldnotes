# SceneStorage and rememberSaveable for an album picker

Pick Blue hour, save it, then browse to Low tide. After a rotation, which album should appear? Low tide belongs on screen. Blue hour should still be the favorite. Persisting a single currentAlbum value cannot represent both facts.

## Separate the two lifetimes

On iOS the current selection belongs to the scene. The favorite is a small preference shared across launches. A second window can have a different selection while both windows read the same favorite.

```swift
@SceneStorage("album") private var album = 0
@AppStorage("favorite") private var favorite = -1
```

[Open the source](https://github.com/shabeebhasan/native-ui-fieldnotes/blob/main/ios/Fieldnotes/FieldnotesApp.swift#L157-L158)

Android uses a saved UI value for the current selection. The favorite is read from preferences when the screen enters composition and written when the user explicitly saves.

```kotlin
val prefs=LocalContext.current.getSharedPreferences("library",Context.MODE_PRIVATE)
var current by rememberSaveable { mutableIntStateOf(0) }
var saved by remember { mutableIntStateOf(prefs.getInt("favorite",-1)) }
```

[Open the source](https://github.com/shabeebhasan/native-ui-fieldnotes/blob/main/android/app/src/main/java/dev/fieldnotes/Studies.kt#L108-L110)

For this fixed six-item fixture an integer index is enough. A real library might reorder overnight. Persist a stable album ID and handle the case where the album no longer exists. Keep cover images and long track lists out of saved UI state.

## Test what comes back

| Event | Selection | Favorite |
| --- | --- | --- |
| Redraw | Keep | Keep |
| Activity recreation with saved state | Restore | Read preference |
| Scene restoration with saved state | Restore if available | Read preference |
| Fresh launch without restoration | Default | Read preference |
| Clear application data | Default | Default |

Do not use a force-stop as a substitute for a saved-state restoration test. These paths exercise different guarantees. Try recreating the activity first, then launch without saved state. The second test tells you whether you accidentally treated a temporary selection as durable data.

## Further reading

[Apple · scenestorage](https://developer.apple.com/documentation/swiftui/scenestorage) · [Android · state-saving](https://developer.android.com/develop/ui/compose/state-saving)

[Run study 05](https://github.com/shabeebhasan/native-ui-fieldnotes#run-locally) · [Watch the demo](https://shabeeb.baydot.net/blog/swiftui-scenestorage-compose-remembersaveable/)

[SwiftUI project](https://github.com/shabeebhasan/native-ui-fieldnotes/tree/main/ios) · [Android project](https://github.com/shabeebhasan/native-ui-fieldnotes/tree/main/android)
