# Keep the last SwiftUI row visible with safeAreaInset

A music queue has twelve tracks. Scroll all the way down and the last one you can read is number eleven. The missing track is still in the view hierarchy, directly underneath the Save queue button.

You can catch this even with repeated album names. In the [SwiftUI queue demo](https://github.com/shabeebhasan/native-ui-fieldnotes/blob/main/ios/Fieldnotes/FieldnotesApp.swift#L478-L556), look for the mint END label beside track 12. The other copy of Sundial, at position six, has no label.

## Give the scroll view room for the bar

Here’s the comparison from the demo. The tracks property returns a ScrollView. The bar contains a button and, in its taller configuration, two lines describing the queue.

```swift
Group {
    if mode == .overlay {
        tracks.overlay(alignment: .bottom) { bar }
    } else {
        tracks.safeAreaInset(edge: .bottom, spacing: 0) { bar }
    }
}
```

The overlay draws a second layer at the bottom. The list can still use that area for its final row. With [SwiftUI’s vertical safeAreaInset](https://developer.apple.com/documentation/swiftui/view/safeareainset%28edge%3Aalignment%3Aspacing%3Acontent%3A%29-4s51l), the bar takes its share of the available space first. The scroll view receives a safe area adjusted for the bar’s height.

That zero controls the gap between the two views. The button keeps its own padding. If you already added a transparent spacer after the last item to compensate for the overlay, remove it when switching to the inset. Otherwise you can end up with a blank strip above the button.

## Make the bar grow

A fixed bottom padding can look convincing until the button gains a subtitle or someone increases their text size. The Tall inset option adds the side name and track range. There’s no second padding constant to maintain.

The recording cycles through Overlay, Inset and Tall inset. Watch track 12 disappear under the overlay and return above both inset heights. The first visible track can change as the available space shrinks.

## Check the end of the list by hand

Open study 17, pick each mode and drag to the bottom. Release your finger before judging the result. The bounce at the end of a drag can briefly reveal content that slips back under the bar.

The demo uses ScrollViewReader to return to the last row when the mode changes. That makes each comparison start at the same destination. In a real player, changing the footer while someone is browsing earlier tracks shouldn’t pull them to the end. Leave out that automatic scroll unless the user asks to jump there.

This project targets iOS 16 and later. The recording covers a portrait simulator. Repeat the check with larger text and in landscape before adopting the layout in your app.
