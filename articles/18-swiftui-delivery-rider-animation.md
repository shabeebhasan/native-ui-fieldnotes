# Animate a delivery scooter in SwiftUI with TimelineView

A spinning wheel can make a delivery scooter look like it’s skating. Watch a spoke near the road. If the bottom of the tire moves backwards faster than the pavement, adding more frames will just make the slip easier to see.

For Saffron I kept the scooter near the middle of a 390-point street scene. The road travels left at 155 drawing units per second. The tires each have a radius of 30 units. Those two numbers determine the rotation for the whole ride.

## Use the road as a ruler

In the [SwiftUI study](https://github.com/shabeebhasan/native-ui-fieldnotes/blob/main/ios/Fieldnotes/FieldnotesApp.swift#L558), the scene receives elapsed seconds from a [TimelineView](https://developer.apple.com/documentation/SwiftUI/TimelineView). Here’s the calculation for one tire.

```swift
let d = t * 155
Image("wheel").resizable()
    .frame(width: 60, height: 60)
    .rotationEffect(.radians(d / 30))
    .offset(x: 93, y: 317)
```

After the road moves 60π units the wheel completes one revolution. The order of the modifiers matters. Rotate the square around its center first and then place it at the axle. Put the offset inside the rotation and the entire wheel can orbit a point in the sky.

## Keep the tires planted

Watch the courier’s helmet against a shop sign. The chassis moves up and down by about two units. The tire centers stay at the same height. I applied the vertical displacement to the rider and scarf together, then rotated the scarf around its trailing edge. Giving the shadow the same bounce made no physical sense, so it sits at road level.

The scene scales after these calculations. On a wider phone the radius and the road distance grow together, keeping the angle correct.

## Freeze the route too

Tap Pause ride. The app stores the elapsed time and pauses the animation schedule. Resume starts a fresh interval from that saved value. Leave it paused for five seconds and check that the shop sign and the orange progress bar continue from the same place.

The recording shows a simulated delivery in an iPhone simulator. The progress bar repeats every fourteen seconds. A live order tracker would need an independent source of route progress. For the Android implementation, see [the Compose version](https://shabeeb.baydot.net/blog/compose-delivery-rider-parallax/).
