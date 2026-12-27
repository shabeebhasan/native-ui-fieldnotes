# Stop stale Jetpack Compose search results

Type a single letter, then replace it with “blue” a moment later. The earlier query deliberately takes longer to finish. If both requests are allowed to update the screen independently, Blue hour can appear and then disappear under stale matches.

Study 09 makes the race predictable. A one-letter search waits 2,200 milliseconds. A longer search waits 450. The source is a six-item list, so the test works offline.

## Make the query the effect key

Compose cancels the old effect when the key changes or the effect leaves composition. The delay in this example cooperates with cancellation. Clearing the input bypasses the delay and restores every album.

```kotlin
LaunchedEffect(query) {
    val key=query.trim()
    busy=key.isNotEmpty()
    if(busy) delay(if(key.length==1) 2200 else 450)
    ensureActive()
    results=albums.filter { it.contains(key,true) }
    busy=false
}
```

[Open the source](https://github.com/shabeebhasan/native-ui-fieldnotes/blob/main/android/app/src/main/java/dev/fieldnotes/Studies.kt#L183-L190)

## What cancellation cannot do

An HTTP callback registered outside the coroutine may still run after the UI stops waiting. Connect cancellation to the client, or compare a request identifier before committing the result. Checking the text alone can fail when the user searches A, then B, then A again.

Debouncing solves a separate problem. It reduces the number of requests started during rapid typing. You can still get an out-of-order response after two requests have already left the device.

## Break the implementation on purpose

Start independent jobs from a remembered scope without cancelling the previous job. Search for “a”, immediately type “blue” and wait three seconds. Compare that behavior with the keyed version. Also try clearing the input during loading, searching for a missing album and leaving the screen mid-request.

For a production feature, keep errors separate from empty results and preserve cancellation when catching exceptions. A cancelled request should never become an error banner.

## Further reading

[Android · side-effects](https://developer.android.com/develop/ui/compose/side-effects)

[Run study 09](https://github.com/shabeebhasan/native-ui-fieldnotes#run-locally) · [Watch the demo](https://shabeeb.baydot.net/blog/compose-search-cancellation-launchedeffect/)
