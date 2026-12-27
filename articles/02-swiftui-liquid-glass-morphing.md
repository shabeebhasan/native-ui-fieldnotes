# SwiftUI Liquid Glass buttons that merge and separate

The plus button has one job. Tap it and a bookmark appears beside it. Now try the same action with **Wide spacing** turned on. The symbols have the same size in both runs. Watch the strip of background between them.

That strip is why the example uses two different spacing values. A stack decides where to put the buttons. A glass container decides when nearby effects can blend. Changing both values at once makes it hard to see which one changed the result.

## Hold the container constant

Open study 02. Leave the container at 34 points. The narrow stack uses a 12-point gap. The wide version uses 50. These are deliberately far apart so that you can see the difference without measuring a screenshot. The visible glass boundary also depends on the control style.

```swift
GlassEffectContainer(spacing: 34) {
    HStack(spacing: markedSpacing ? 50 : 12) {
        if open {
            Button { marked.toggle() } label: {
                Image(systemName: marked ? "bookmark.fill" : "bookmark").frame(width:44,height:44)
            }.accessibilityLabel(marked ? "Remove bookmark" : "Bookmark")
                .glassEffectID("save", in: namespace)
        }
        Button { expand() } label: {
            Image(systemName: open ? "xmark" : "plus").frame(width:44,height:44)
        }.accessibilityLabel(open ? "Close" : "Expand")
            .glassEffectID("menu", in: namespace)
    }.buttonStyle(.glass).tint(.black)
}
```

[Open the source](https://github.com/shabeebhasan/native-ui-fieldnotes/blob/main/ios/Fieldnotes/FieldnotesApp.swift#L238-L251)

## Keep the menu alive

The menu stays in the hierarchy. Only the bookmark enters and leaves. Each control has a different effect ID inside one namespace. Giving both buttons the same ID would make their visual identities ambiguous during insertion.

A useful debugging step is to remove the spring for one run. If the final positions are wrong, fix layout first. If the final positions are right but the transition looks odd, inspect identity and the animation transaction.

## Try it with motion reduced

The expand function reads the system preference and passes a nil animation when Reduce Motion is enabled. Both actions still work. On older iOS versions the example offers a conventional Save button. The bookmark here is a local demonstration flag and resets when you leave the study.

For a real toolbar I would also test the narrowest supported width and switch VoiceOver on. An attractive merge can still be confusing if focus lands on a control that just disappeared.

## Further reading

[Apple · glasseffectcontainer](https://developer.apple.com/documentation/swiftui/glasseffectcontainer) · [Apple · accessibilityreducemotion](https://developer.apple.com/documentation/swiftui/environmentvalues/accessibilityreducemotion)

[Run study 02](https://github.com/shabeebhasan/native-ui-fieldnotes#run-locally) · [Watch the demo](https://shabeeb.baydot.net/blog/swiftui-liquid-glass-morphing/)
