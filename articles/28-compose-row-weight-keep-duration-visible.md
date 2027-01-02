# Keep the last Text visible in a Jetpack Compose Row with weight

A four-minute song looks fine in the queue until someone gives it a longer name. The title ends with an ellipsis as expected. The duration disappears.

Try changing the title back to **Dawn**. If `4:08` reappears beside it, check how much space the title can take before you start debugging the timestamp formatter.

## Reproduce it with two Text calls

Put this composable in a phone-width preview. Use a title long enough to fill the row, then try the short title. The duration argument can stay exactly the same.

```kotlin
@Composable
fun TrackLine(title: String, duration: String) {
    Row(
        Modifier.fillMaxWidth(),
        horizontalArrangement = Arrangement.spacedBy(10.dp)
    ) {
        Text(title, maxLines = 1, overflow = TextOverflow.Ellipsis)
        Text(duration, maxLines = 1)
    }
}
```

The first child can use the available width before the second child gets a turn. The [text overflow policy](https://developer.android.com/develop/ui/compose/text/configure-layout) decides what to show inside the space allocated to the title. It has no information about the length of the timestamp.

## Give the title the remaining width

Replace just the first `Text` inside the row.

```kotlin
Text(
    text = title,
    modifier = Modifier.weight(1f),
    maxLines = 1,
    overflow = TextOverflow.Ellipsis
)
```

Now the duration gets measured first. In the [compiled comparison](https://github.com/shabeebhasan/native-ui-fieldnotes/blob/main/android/app/src/main/java/dev/fieldnotes/Studies.kt#L535-L555), the 48 dp cover is also unweighted. The title gets the width left after the cover, the duration and the two gaps. With just one weighted child, `1f` gives that child the entire remainder.

Notice where the time lands with a short title. By default, [RowScope.weight](https://developer.android.com/reference/kotlin/androidx/compose/foundation/layout/RowScope) fills the allocated space, so the duration sits at the trailing edge even for Dawn. If you want the time tucked next to a short title, try `weight(1f, fill = false)` instead.

## Test with a filename and an hour-long track

Open study 28. The [three sample tracks](https://github.com/shabeebhasan/native-ui-fieldnotes/blob/main/android/app/src/main/java/dev/fieldnotes/Studies.kt#L493-L519) drive both cards together.

- **Short** checks that both cards can display `4:08`.
- **Long** keeps the same duration. Look for the ellipsis in both titles and the missing time in the upper card.
- **File** tries a filename without spaces and a wider `1:12:36` timestamp. You can see exactly how much title text the lower row gives up to keep the time.

## Check the parent before shipping

This example uses a bounded width. The [Row documentation](https://developer.android.com/reference/kotlin/androidx/compose/foundation/layout/Row.composable) explains why horizontal scrolling changes that assumption. Give a horizontally scrolling item a finite width before relying on weights.

The demo targets Android 8.0 and later and uses the May 2025 Compose BOM. Test your narrowest window and largest supported font setting. If the cover and duration alone take up the row, move the time below the title. There is no spare width left to distribute.

For queues that also let people move tracks around, [stable keys](https://shabeeb.baydot.net/blog/compose-lazycolumn-stable-keys/) keep local state attached to the right track.
