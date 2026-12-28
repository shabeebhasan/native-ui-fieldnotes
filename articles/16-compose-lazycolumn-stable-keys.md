# Keep expanded rows with their albums in a Compose LazyColumn

Open the second album in a queue. Move the first album to the end. If the new second album suddenly shows its track count, you’ve just transferred a tap from one record to another.

Study 16 makes this easy to spot. The number beside each cover is its place in the queue. The number underneath the open album is its permanent ID. Watch what happens to album #52 when the queue rotates.

## Separate the row number from the album ID

The [Android guide to item keys](https://developer.android.com/develop/ui/compose/lists#item-keys) explains why a list can show the correct titles while the wrong detail panel stays open. By default, Compose uses each item’s position to identify its remembered state. The title comes from the new data at that position. The expanded flag can still belong to whoever occupied the slot before.

Here’s a compact version of the [interactive queue](https://github.com/shabeebhasan/native-ui-fieldnotes/blob/main/android/app/src/main/java/dev/fieldnotes/Studies.kt#L274-L314). Each album has a unique Long ID, a name and a track count.

```kotlin
LazyColumn {
    itemsIndexed(queue, key = { _, album -> album.id }) { index, album ->
        var open by rememberSaveable { mutableStateOf(index == 1) }
        Column(Modifier.clickable { open = !open }) {
            Text("${index + 1}. ${album.name}")
            if (open) Text("${album.tracks} tracks")
        }
    }
}
```

There’s a deliberate trap in that initializer. The second album starts open so the first move has a visible effect. Once the row has state, moving another album into second place shouldn’t open it. Passing the changing index as an input to rememberSaveable would reset the flag when the position changes.

## Try a three-tap regression test

In the Android app, choose study 16. Blue hour starts in second place. Tap Move first to end three times. Its position should go from second to first, then third, then second again. Each time, look for the same twelve tracks beneath Blue hour.

Now close Blue hour and open Low tide. Repeat the rotation. This catches an implementation that always opens album #52. As a separate experiment, remove the key argument and relaunch the study to see which row keeps the expanded state.

## What if the same album appears twice?

A playlist can contain two copies of Blue hour. Give each playlist entry its own persistent ID when you add it. Using the album ID for both entries would create duplicate keys. A Long also fits the Android Bundle requirement for saving item state.

The sample targets API 26 and up. The recording covers an in-memory reorder on an Android emulator. If your app needs to remember a queue after a fresh launch, persist the queue separately. The saved Boolean only describes a detail panel.
