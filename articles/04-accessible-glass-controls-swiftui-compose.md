# Accessible glass controls in SwiftUI and Compose

Pause a player, close your eyes and ask a screen reader what the main button does. If it says “Paused”, you know the state but still have to guess the action. I want the button to say “Play”. The status can carry the state separately.

Study 04 puts that decision next to another one. A listener should be able to remove transparency without resetting playback.

## Give the system setting priority

The SwiftUI example reads Reduce Transparency from the environment. The solid switch adds an override. Turning the switch off cannot defeat the system setting.

```swift
if id == 4 {
    Button { open.toggle() } label: {
        Label(open ? "Pause" : "Play", systemImage: open ? "pause.fill" : "play.fill")
            .font(.title2.bold()).frame(maxWidth: .infinity,minHeight: 54)
    }.foregroundStyle(.white).playerSurface(solid: opaque || marked).padding()
}
```

[Open the source](https://github.com/shabeebhasan/native-ui-fieldnotes/blob/main/ios/Fieldnotes/FieldnotesApp.swift#L181-L186)

## One row, one switch

In the Android player the entire labeled row is toggleable. The switch itself receives a null callback. This avoids installing two independent click handlers for a single setting.

```kotlin
Row(Modifier.toggleable(value = solid, role = Role.Switch, onValueChange = { solid = it })
    .heightIn(min = 48.dp), verticalAlignment = Alignment.CenterVertically) {
    Text("Solid controls", Modifier.weight(1f))
    Switch(checked = solid, onCheckedChange = null)
}
```

[Open the source](https://github.com/shabeebhasan/native-ui-fieldnotes/blob/main/android/app/src/main/java/dev/fieldnotes/MainActivity.kt#L82-L86)

Try tapping the label as well as the switch. Then navigate one accessibility element at a time. If the row is announced twice, inspect the merged semantics tree before adding another content description.

## A repeatable manual check

1. Set the largest text size you support. Check that the playback action still fits.
2. Start playback and enable the solid option. Confirm that the next action remains Pause.
3. On iOS, enable Reduce Transparency, then turn off the local option.
4. Move focus with VoiceOver or TalkBack. Listen for a meaningful action and check the switch state.
5. Repeat over very light artwork and measure contrast against the actual rendered background.

These are verification steps. A recording with the default font size cannot certify screen-reader behavior or contrast across the rest of an app.

## Further reading

[Apple · accessibilityreducetransparency](https://developer.apple.com/documentation/swiftui/environmentvalues/accessibilityreducetransparency) · [Android · semantics](https://developer.android.com/develop/ui/compose/accessibility/semantics)

[Run study 04](https://github.com/shabeebhasan/native-ui-fieldnotes#run-locally) · [Watch the demo](https://shabeeb.baydot.net/blog/accessible-glass-controls-swiftui-compose/)

[SwiftUI project](https://github.com/shabeebhasan/native-ui-fieldnotes/tree/main/ios) · [Android project](https://github.com/shabeebhasan/native-ui-fieldnotes/tree/main/android)
