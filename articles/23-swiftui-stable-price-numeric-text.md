# Keep a SwiftUI price steady when it gains a digit

Nine cinema tickets cost $99. Add one more and the total reads $110. If the price sits in the middle of a checkout card, its right edge suddenly moves. A customer comparing the two amounts has to find the units column again.

The orange line in this study gives your eye a reference. Watch the gap between the last digit and the line as the quantity changes. Both versions use the same typeface and the same column width. The difference is where the number sits inside that column.

## Give the total a predictable width

[monospacedDigit()](https://developer.apple.com/documentation/swiftui/view/monospaceddigit%28%29) gives the digits equal advances. That helps with changes such as $110 to $121. Crossing from two digits to three still adds one digit of width.

The ticket counter has a useful constraint. Each ticket costs eleven dollars and the stepper stops at twelve. The widest price needs a dollar sign and three digits. Let SwiftUI measure a representative string in the actual font, hide it and place the real value against its trailing edge.

```swift
struct TicketPrice: View {
    let total: Int

    var body: some View {
        Text("$132").hidden().accessibilityHidden(true)
            .overlay(alignment: .trailing) {
                Text("$\(total)")
            }
            .font(.system(size: 68, weight: .bold, design: .rounded))
            .monospacedDigit()
            .lineLimit(1)
            .minimumScaleFactor(0.6)
    }
}
```

The hidden text determines the space that the parent sees. Its accessibility modifier belongs before the overlay so the live price remains available to VoiceOver. Apply the font after the overlay so both texts inherit the same metrics.

## Animate the value separately

On iOS 17 or later, the reserved version adds these modifiers to the visible text when Reduce Motion is off.

```swift
.contentTransition(.numericText(value: Double(total)))
.animation(.easeInOut(duration: 0.35), value: total)
```

SwiftUI uses the change in the [numeric value](https://developer.apple.com/documentation/swiftui/contenttransition/numerictext%28value%3A%29) to choose the direction of the transition. The layout also works with an immediate update, which the demo uses on iOS 16 and when Reduce Motion is enabled.

## Test the boundary in both directions

Open [the interactive ticket study](https://github.com/shabeebhasan/native-ui-fieldnotes/blob/main/ios/Fieldnotes/FieldnotesApp.swift#L644). Start at nine tickets, tap plus, then minus. Repeat in Reserved mode. Compare the settled frames against the orange line. Check one and twelve tickets as well. The counter should stop at $11 and $132.

For a real store, generate the sample with the same currency formatter as the visible amount. Include taxes, fractions, grouping and the longest permitted discount. A fixed sample only works while the range stays bounded. On a narrow screen with large text, give the amount its own row before shrinking the type.
