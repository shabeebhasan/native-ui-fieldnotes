# Wrap filter chips in Jetpack Compose with FlowRow

Six music filters fit on a tablet. On a phone, a single horizontal row might leave “Field recordings” off the screen. If that happens to be the active filter, someone looking at a short list of albums may have no clue why half their library disappeared.

In study 14 I used an intentionally uneven set of labels. “Jazz” and “Field recordings” have very different widths. Giving each a third of the available space wastes room on one and squeezes the other.

## Let the label decide when to wrap

A [Compose FlowRow](https://developer.android.com/develop/ui/compose/layouts/flow) adds items to the current line until the next item needs more space. Then it begins a new line. In this example the selected genre sits above the layout in a single state variable. Moving a chip across a line break has no effect on the selection.

Here is the layout from [the Android project](https://github.com/shabeebhasan/native-ui-fieldnotes/blob/main/android/app/src/main/java/dev/fieldnotes/Studies.kt#L251-L267). The slider supplies the width in density-independent pixels.

```kotlin
FlowRow(
    modifier = Modifier.widthIn(max = width.dp).fillMaxWidth()
        .background(Color(0xFF19243A), RoundedCornerShape(20.dp)).padding(12.dp),
    horizontalArrangement = Arrangement.spacedBy(8.dp),
    verticalArrangement = Arrangement.spacedBy(4.dp)
) {
    genres.forEach { genre ->
        FilterChip(
            selected = genre == selected,
            onClick = { selected = genre },
            label = { Text(genre) },
            colors = FilterChipDefaults.filterChipColors(
                selectedContainerColor = mint, selectedLabelColor = navy
            )
        )
    }
}
```

## Why the slider can appear broken

The panel has a maximum width and fills the width available inside that limit. Try reversing widthIn and fillMaxWidth. On a parent that offers a fixed maximum, the fill modifier can pass a tight width constraint to the next modifier. The inner limit then has little room to change the size. The [modifier constraints guide](https://developer.android.com/develop/ui/compose/layouts/constraints-modifiers) is useful for following the values in order.

The background comes before the padding so that the inset stays inside the painted panel. At a 230 dp width limit, two 12 dp insets leave a maximum of 206 dp. Two adjacent chips also need an 8 dp gap. That gives their combined measured widths a budget of 198 dp, assuming the parent can supply the full 230 dp.

## Check one selection at four widths

1. Open Wrap the filters in the Android app. Select Jazz.
2. Move the slider from 340 to 230 dp, then down to 180 dp.
3. Follow the highlighted label across the line breaks. The text above the slider should still say Jazz.
4. Select Field recordings and move back to 270 dp. Repeat with larger system text.

The recording changes the width automatically. The normal launcher leaves the slider in your hands. The sample uses unique English labels as identifiers. In a translated app, store a stable genre ID instead. Otherwise changing language can invalidate the selection.

## Where a wrapping row stops helping

This pattern works well for a short, visible set of choices. With dozens of genres, the controls can push the first result below the fold. At that point I would keep a summary of active filters on screen and move the full list into a searchable sheet. The useful test is whether someone can still see what changed after selecting a filter.
