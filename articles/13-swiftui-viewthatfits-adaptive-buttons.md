# Keep SwiftUI buttons visible when a title gets longer

The Save button fits beside “Afterglow” on my phone. Add “Live at the old observatory” to the title and I have a choice. I can hide the words that distinguish this recording from the studio version, or I can give the button its own line.

I want the listener to see both the full title and the action. In study 13, the screen stays the same size while a slider changes the space available to the album panel. That makes a layout bug reproducible without rotating a device or opening a second simulator.

## Start with two layouts and one decision

SwiftUI’s [ViewThatFits](https://developer.apple.com/documentation/swiftui/viewthatfits) tries its children in declaration order. With the horizontal axis selected, it checks whether the candidate’s ideal width fits the proposed width. If no candidate fits, the last one is the fallback. Put the version that tolerates the least space last.

Here is the panel from [the sample app](https://github.com/shabeebhasan/native-ui-fieldnotes/blob/main/ios/Fieldnotes/FieldnotesApp.swift#L345-L362).

```swift
private var panel: some View {
    ViewThatFits(in: .horizontal) {
        HStack(spacing: 16) {
            Text(title).lineLimit(1)
            bookmark
        }
        .fixedSize(horizontal: true, vertical: false)

        VStack(alignment: .leading, spacing: 12) {
            Text(title).fixedSize(horizontal: false, vertical: true)
            bookmark
        }
    }
    .font(.headline)
    .frame(maxWidth: .infinity, alignment: .leading)
    .padding(16)
    .background(Color.white.opacity(0.09), in: RoundedRectangle(cornerRadius: 20))
}
```

The first layout puts the title and action in a row. I use [fixedSize(horizontal:vertical:)](https://developer.apple.com/documentation/swiftui/view/fixedsize%28horizontal%3Avertical%3A%29) to keep that row at its ideal width when SwiftUI lays it out. The alternative stack lets the title use the available width and grow vertically.

The order of the modifiers is worth looking at. The expanding frame belongs **outside** the choice. It aligns the winning layout to the leading edge of the card. The surrounding padding also consumes space. At a 190-point limit, the two 16-point insets leave at most 158 points for the content.

## The button can change the layout too

Tap Save. The label becomes Saved and the bookmark fills in. At a width close to the boundary, those extra pixels can move the button below the title. That is an interesting test because neither the device nor the album changed.

Both layouts read the same saved flag from the enclosing view. If each candidate owned a separate flag, the user could see the bookmark appear to reset when a different candidate takes over. This study keeps the choice for the lifetime of the screen. For storage across launches, see [the saved selection experiment](https://shabeeb.baydot.net/blog/swiftui-scenestorage-compose-remembersaveable/).

## Reproduce it in under a minute

1. Open Room for words in the iOS project with the short title selected.
2. Save the album and drag the slider toward 190 points. Look for the filled bookmark below the title.
3. Return to 330 points. Enable Long album title and check that “observatory” remains readable.
4. Repeat with a larger Dynamic Type setting. Check the button label as well as the album name.

The recording uses scripted state changes on an iPhone simulator. For manual testing, leave the CAPTURE environment variable unset. On a narrow device the slider is an upper limit. A parent can still offer less space.

## When even the fallback is too wide

A translation of Saved can be longer than the English label. If the action alone cannot fit, adding a second row only moves the problem. Try a shorter localized verb or a recognizable bookmark icon with an explicit accessibility label. Test that option with a screen reader before removing the visible text.

The useful breakpoint is the width where this particular title and action stop fitting together. A universal phone-width constant cannot tell you that.
