# Fix Select all in Jetpack Compose when some rows are disabled

Four seats are visible in row C. Seat C3 has already sold. You tap Select all, three seats light up, and the parent checkbox still shows a dash. What else can you select?

The bug is in the denominator. A check like `selected.size == seats.size` expects four selections from three controls. Worse, copying all four IDs into the order would make the check pass while quietly adding a sold seat.

## Start with the IDs the user can act on

In this demo the available set contains C1, C2 and C4. Intersect the requested selection with that set before computing the parent state. The same set defines the result of a bulk tap.

```kotlin
private class SeatSelection(val available: Set<String>, requested: Set<String>) {
    val selected = requested intersect available
    val state = when {
        selected.isEmpty() -> ToggleableState.Off
        selected == available -> ToggleableState.On
        else -> ToggleableState.Indeterminate
    }

    fun toggleAll(): Set<String> =
        if (state == ToggleableState.On) emptySet() else available
}
```

The first branch matters when the entire row sells out. Two empty sets compare equal. Checking equality first would show a tick on a disabled control. With one or two seats picked, the dash means a tap will complete the selection. A tap on a full selection clears it.

## Make the whole row one control

Keep the requested IDs in Compose state and rebuild the small selection model when the screen recomposes. The parent gets its value directly from the model. This leaves no separate Boolean to update after every child tap.

```kotlin
var picked by remember { mutableStateOf(emptySet<String>()) }
val selection = SeatSelection(available, picked)

Row(
    Modifier.triStateToggleable(
        state = selection.state,
        enabled = available.isNotEmpty(),
        role = Role.Checkbox,
        onClick = { picked = selection.toggleAll() }
    ).heightIn(min = 62.dp)
) {
    TriStateCheckbox(
        state = selection.state,
        onClick = null,
        enabled = available.isNotEmpty()
    )
    Text("Select all available")
}
```

The row handles the action and the checkbox draws the state. Each child uses the two-state equivalent, with a null change listener on the visual checkbox. See the [Material checkbox guide](https://developer.android.com/develop/ui/compose/components/checkbox) and [Compose accessibility defaults](https://developer.android.com/develop/ui/compose/accessibility/api-defaults) for the interaction pattern.

## Check the dash, the tick and the empty row

The emulator recording shows the count move from zero to one, then three, two and back to three. Watch C3 stay orange while the parent changes. I also tested the compiled selection model with all 16 availability patterns crossed with all 16 requested selections. All 256 combinations passed, including stale seat IDs and a fully sold row.

Open [the seat study](https://github.com/shabeebhasan/native-ui-fieldnotes/blob/main/android/app/src/main/java/dev/fieldnotes/Studies.kt#L321) and select C1. Tap the parent label to reach three. Clear C2 to bring back the dash. Tap the parent twice to clear everything. C3 should stay sold throughout. With TalkBack enabled, check for a single focus stop per selectable row and listen for the partial state.

The sample targets Android API 26 and up and keeps selection in memory. A checkout with live inventory needs a policy for seats that disappear and return. Reconcile stored IDs on each inventory update if an expired selection should stay gone. Revalidate the final order on the server before taking payment.
