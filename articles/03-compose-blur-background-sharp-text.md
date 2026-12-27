# Jetpack Compose blur without fuzzy text

A timer that reads 01:24 should look just as crisp when the cover behind it changes. The quickest way to diagnose a fuzzy timer is to move a single modifier.

Study 03 has three chips. **Whole** deliberately produces the bug. **Cover** filters only the artwork. **Solid** gives you a reference with no blur. Use the fine white rings in the artwork to tell whether the effect is active.

## Which pixels enter the layer?

A blur on the outer box includes the children drawn into that layer. A blur on the cover sees only the cover. The controls draw later as a sibling. Here is the boundary in the sample.

```kotlin
val blur = if(Build.VERSION.SDK_INT >= 31) Modifier.blur(10.dp) else Modifier
Box(Modifier.fillMaxWidth().height(300.dp).clip(RoundedCornerShape(20.dp))
    .then(if(mode==0) blur else Modifier)) {
    Cover(0,Modifier.matchParentSize().then(if(mode==1) blur else Modifier))
    Column(Modifier.align(Alignment.BottomCenter).fillMaxWidth().padding(16.dp)
        .background(navy.copy(alpha=if(mode==2 || Build.VERSION.SDK_INT<31) 1f else .74f),
            RoundedCornerShape(18.dp)).padding(18.dp)) {
        Text("Afterglow",style=MaterialTheme.typography.titleLarge)
        Text("01:24    /    03:50",color=mint)
    }
}
```

[Open the source](https://github.com/shabeebhasan/native-ui-fieldnotes/blob/main/android/app/src/main/java/dev/fieldnotes/Studies.kt#L87-L97)

The rounded clip on the outer container keeps the effect inside the card. If you see a dark seam, temporarily remove the clip and inspect how far the filtered image extends. For a photo you can also experiment with a slightly oversized source behind the clipping boundary.

## A translucent panel has a different cost

The Cover mode blurs the entire image. It makes no attempt to sample just the pixels behind the timer. For a scrolling feed, start with the Solid option and compare the cost of adding a filtered layer for every visible row. Measure frame duration on the slowest device you support before choosing the effect.

Android versions below API 31 ignore the blur modifier. The example also makes the timer panel opaque there so the text does not depend on a filter that never runs.

## Check the failure deliberately

Set the timer text to a small font, toggle Whole, then switch to Cover. The text should recover its sharp edges while the background rings stay soft. If both recover together, the filter probably moved above the shared container again.

## Further reading

[Android · blur.modifier](https://developer.android.com/reference/kotlin/androidx/compose/ui/draw/blur.modifier)

[Run study 03](https://github.com/shabeebhasan/native-ui-fieldnotes#run-locally) · [Watch the demo](https://shabeeb.baydot.net/blog/compose-blur-background-sharp-text/)
