# Build a looping delivery street with Jetpack Compose

The easiest place to spot a broken parallax loop is the right edge of the screen. One bakery slides off the left, a blank patch appears on the right, and suddenly the whole street snaps back. Saffron avoids that gap with two copies of a single street illustration.

## Lay out the strip before moving it

The scene is 390 units wide. The foreground illustration is twice that width. A child constrained to the viewport can shrink the artwork before it moves. That changes the distance between the bakeries and breaks the loop.

In the [Compose implementation](https://github.com/shabeebhasan/native-ui-fieldnotes/blob/main/android/app/src/main/java/dev/fieldnotes/Saffron.kt), an unbounded wrapper lets each image take its specified size. The outer box clips the part beyond the screen.

```kotlin
repeat(2) {
    sprite(R.drawable.street, 780, 420, 780 * it, speed = 1.0)
}
```

The sprite helper places each strip using the same displacement. Inside the [graphics layer](https://developer.android.com/develop/ui/compose/graphics/draw/modifiers), the calculation looks like this.

```kotlin
val d = elapsed.doubleValue * 155
translationX = ((x - d * speed % 780) * scale * density).toFloat()
```

At a distance of 779 units, the second copy starts one unit from the left edge. One unit later the first copy returns to zero. Because the two copies are identical, the viewer sees the next shop continue past the rider.

## Give distant buildings their own speed

The skyline moves at 24 percent of street speed. Multiply by that fraction before taking the remainder. Doing it afterwards would reset the skyline whenever the foreground wraps, even though it has only travelled a fraction of its width.

The tiny shop signs make a useful visual test. Follow one past the helmet and compare its motion with a rooftop behind it. Both layers move left. Only the nearer one should cover the width of the screen in about two and a half seconds.

## Pause without losing the street

The frame loop lives inside a LaunchedEffect keyed by the pause flag. On resume it takes the saved time and adds only the new interval. The Android recording shows the emulator running this loop. Try pausing just before a seam and resuming after several seconds. A jump suggests the paused interval leaked into the calculation.

Compare [the SwiftUI wheel calculation](https://shabeeb.baydot.net/blog/swiftui-delivery-rider-animation/) to see how the same road distance also drives rotation.
