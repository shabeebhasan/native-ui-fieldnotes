# Stop a SwiftUI image from overflowing its frame with clipped()

Your album grid has square cells, but the sunset from one cover spills onto the next. Set a border on the image after its frame. If the border is square and the sunset still reaches past it, the size you gave the cell is probably fine.

In **Cover crop**, a white outline marks the thumbnail. Watch the sun on the left and the sail on the right. They make it easy to tell what changed even when the mountain in the center looks exactly the same.

## Reproduce the overflow with one landscape image

The [SwiftUI demo](https://github.com/shabeebhasan/native-ui-fieldnotes/blob/main/ios/Fieldnotes/FieldnotesApp.swift#L823-L879) draws a 480 by 240 point landscape once. To try this in your own view, pass any wide image as the argument.

```swift
func leakingCover(_ image: Image) -> some View {
    image.resizable()
        .scaledToFill()
        .frame(width: 150, height: 150)
        .border(.white, width: 2)
}
```

With a 2:1 source, filling a 150 point square takes a 300 by 150 point image. The frame centers that image. You get 75 extra points on each side. SwiftUI can draw those points even though the frame reports a square to the parent.

## Clip after the frame

```swift
func croppedCover(_ image: Image) -> some View {
    image.resizable()
        .scaledToFill()
        .frame(width: 150, height: 150)
        .clipped()
        .border(.white, width: 2)
}
```

The order determines which rectangle [clipped](https://developer.apple.com/documentation/swiftui/view/clipped%28antialiased%3A%29) uses. Put it on the finished square. Clipping before the frame can leave you clipping the full, wide image. Put a shadow after the clip if you want the shadow to extend beyond the thumbnail.

The crop keeps the mountain at the same scale and cuts away both landmarks. That works for this cover. It would be a poor choice for a scan with text near the edges.

## Keep the entire image when the edges matter

Change the scaling line to `scaledToFit()`. The same artwork now occupies 150 by 75 points. The square has 37.5 points of spare height above and below the image. A background applied after the frame can fill those bands. Apple's [image fitting guide](https://developer.apple.com/documentation/swiftui/fitting-images-into-available-space) illustrates both sizing policies.

## Test the shape as well as the modifier

Open study 27 on the iOS 16 or later demo target. With the ratio switch off, compare Fill, Crop and Fit. The [frame and outline](https://github.com/shabeebhasan/native-ui-fieldnotes/blob/main/ios/Fieldnotes/FieldnotesApp.swift#L900-L908) stay fixed. The landmarks should move from outside the border to hidden to inside it.

Turn on **Match the artwork’s ratio**. Both landmarks now fit without bands. If the image still looks stretched at this point, check the source aspect ratio and any earlier resizing.

This test checks drawing. It doesn't measure memory use or touch targets. For large photo files, handle decoding separately as in the [photo picker thumbnail study](https://shabeeb.baydot.net/blog/swiftui-android-photo-picker-thumbnail/).
