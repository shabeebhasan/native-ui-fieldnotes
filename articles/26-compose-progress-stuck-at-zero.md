# Fix a Jetpack Compose progress bar stuck at zero until the last file

Three photos have finished importing. The counter says “3 of 5” and the progress bar still reads 0%. Then the last photo finishes and the bar jumps straight to 100%.

If the counter is already changing, check the number you pass to the bar before you change how the screen observes state. The emulator demo puts two Material 3 indicators under the same five files. The only difference in their values is where the conversion to `Float` happens.

## Inspect the division first

```kotlin
val done = 3
val total = 5

val late = (done / total).toFloat() // 0.0
val fraction = done.toFloat() / total // 0.6
```

With two integer operands, [Kotlin discards the fractional part](https://kotlinlang.org/docs/numbers.html#integer-division). By the time the first line calls `toFloat()`, the division has already produced zero. Converting either operand before dividing preserves the fraction.

The [Compose progress indicator](https://developer.android.com/develop/ui/compose/components/progress) takes a value from zero to one. Pass the fraction to the bar. Multiply by 100 only when building the percentage label.

## Decide what an empty batch means

Here an empty queue means there is no import to show. Check that case before division. The following is the working path from the [interactive import study](https://github.com/shabeebhasan/native-ui-fieldnotes/blob/main/android/app/src/main/java/dev/fieldnotes/Studies.kt#L413), reduced to a single indicator.

```kotlin
@Composable
fun ImportBar(done: Int, total: Int) {
    if (total <= 0) {
        Text("No files queued")
        return
    }
    val count = done.coerceIn(0, total)
    val fraction = count.toFloat() / total
    LinearProgressIndicator(progress = { fraction })
}
```

Clamping protects the display if a late callback arrives after the batch shrinks. Investigate repeated completions in the worker as well. A full bar alone cannot establish that every file was imported exactly once.

An active transfer with an unknown total needs a different treatment. Use the [indeterminate indicator](https://developer.android.com/develop/ui/compose/quick-guides/content/create-progress-indicator) while waiting for the total. If file sizes vary widely, decide whether the label should describe file count or bytes transferred.

## Test a middle step and the last step

The emulator recording simulates file completions. At three files, compare 0% with 60%. At five, both indicators read 100%. A test that checks only the final frame will pass with either calculation.

Try **Undo** after completion, then **Empty queue** and **Load five files**. The new batch should begin at zero. I checked the compiled calculation against 5,560 input pairs, including negative counts, empty queues and counts above the total.

The demo app supports Android API 26 and later and uses the Material 3 lambda overload. The file counter is local sample state. For a real import, read completed work from the process that owns it.
