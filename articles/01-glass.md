# Liquid Glass in SwiftUI and a sharp mini player in Jetpack Compose

Try this experiment. Draw a bright yellow disc over a pink gradient, then put a small playback panel across the bottom. Tap Play. The icon changes to Pause, the artwork stays still, and you can see exactly where the disc meets the panel.

That edge is a useful diagnostic. If the edge softens and the letters stay sharp, you have separated artwork from controls. If the letters soften too, check which layer you are filtering.

[Open the SwiftUI source](../ios/Fieldnotes/FieldnotesApp.swift) · [Open the Compose source](../android/app/src/main/java/dev/fieldnotes/MainActivity.kt) · [Run both apps](../README.md)

## Start with the control boundary

There are three layers in this screen. The gradient and disc belong to the artwork. A rounded panel sits above them. The title, status and play button live inside that panel. Keep the same structure while testing different materials. Otherwise a change in padding can look like an improvement in contrast.

The sample simulates playback. There is no audio engine, network request or music file to set up.

## SwiftUI — apply the effect after padding

In the iOS project, the row ends with these two modifiers.

```swift
.padding(16)
.playerSurface(solid: solid || reduceTransparency)
```

Reverse them once and compare the two versions. With padding on the outside, the glass hugs the controls and the extra space sits beyond the panel. The original order gives the title and button breathing room inside the surface.

Here is the entire material decision.

```swift
@ViewBuilder
func playerSurface(solid: Bool) -> some View {
    let shape = RoundedRectangle(cornerRadius: 24)
    if solid {
        background(Color(white: 0.10), in: shape)
    } else if #available(iOS 26.0, *) {
        glassEffect(.regular.tint(.black.opacity(0.55)), in: shape)
    } else {
        background(.thickMaterial, in: shape)
    }
}
```

The order matters here too. When someone enables [Reduce Transparency](https://developer.apple.com/documentation/swiftui/environmentvalues/accessibilityreducetransparency), the solid branch wins even on a phone with Liquid Glass support. An older deployment target still needs an SDK that knows the glass API at compile time.

I used one [glass surface](https://developer.apple.com/documentation/swiftui/applying-liquid-glass-to-custom-views) for the row. The button changes the playback state. The rest of the panel has no tap action, so adding interactive glass to the whole row would suggest a larger hit area than the app provides.

## Compose — keep the foreground sharp

A tempting experiment is to add `Modifier.blur(16.dp)` to the row. On Android 12 and later the [blur modifier](https://developer.android.com/reference/kotlin/androidx/compose/ui/draw/blur.modifier) renders the composable into a separate layer and blurs that layer. Your text and button belong to it. On earlier versions the modifier is ignored, so this mistake can disappear on an older test phone.

For this study I chose a translucent Material 3 surface. Only the background color changes opacity.

```kotlin
Surface(
    modifier = Modifier.align(Alignment.BottomCenter),
    color = ink.copy(alpha = if (solid) 1f else 0.80f),
    contentColor = Color.White,
    shape = RoundedCornerShape(24.dp)
) {
    // The title, status and button stay fully opaque.
}
```

The disc edge should still be visible beneath the tint. That is a limitation of alpha blending. There is no backdrop sampling, optical distortion or live refraction here. If your design needs a frosted image, try blurring a separate copy of the artwork underneath the controls and align its crop with the original. Budget for another layer and test the corners as well as the center.

## Three checks before you ship

1. **Switch to solid while playing.** The title and controls should stay in place and playback state should survive. The material switch owns no playback state.
2. **Turn on Reduce Transparency on iOS.** Return to the app and disable the in-app switch. The panel should stay solid. On Android the demo offers an explicit switch.
3. **Increase text size and use a screen reader.** Verify the button announces the action available next. Look for clipped text on narrow screens and measure contrast over the brightest area of your own artwork.

These are manual checks to run on your target devices. A successful build cannot establish readability. The [next experiment](https://github.com/shabeebhasan/native-ui-fieldnotes/issues/2) splits the panel into adjacent glass controls and tests when they merge.
