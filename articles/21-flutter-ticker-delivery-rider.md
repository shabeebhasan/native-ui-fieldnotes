# Drive a Flutter delivery rider with one Ticker

In the Saffron delivery screen the scooter hardly moves across the phone. Yet it looks like it’s travelling through town. The street moves past the wheels, the skyline drifts more slowly and the scarf flutters behind the helmet.

The useful part of this trick is that you can stop every moving piece with one tap. Open the [Flutter source](https://github.com/shabeebhasan/native-ui-fieldnotes/blob/main/rider/flutter/lib/main.dart) and follow the seconds value from the ticker to the drawing code.

## Count elapsed time instead of frames

Flutter’s [Ticker](https://api.flutter.dev/flutter/scheduler/Ticker-class.html) supplies elapsed time while it runs. This example uses SingleTickerProviderStateMixin and creates the ticker once in initState.

```dart
clock = createTicker((elapsed) {
  setState(() => seconds = bank + elapsed.inMicroseconds / 1e6);
})..start();
```

When the rider stops, save the current seconds in bank and call stop. The next start begins a fresh interval. The stored value keeps the wheels from snapping to their initial angle. Dispose of the ticker before calling the parent state’s dispose method.

## Choose where each part pivots

The scarf and tires share a small layer helper. A tire rotates around its center. The scarf needs to turn around its attachment point at the rider’s neck. Its drawing extends to the left, so the pivot belongs on the right.

```dart
alignment: name == 'scarf'
    ? Alignment.centerRight
    : Alignment.center,
```

Look at the trailing tip of the red scarf in the clip. It moves farther than the end tucked into the jacket. Switching the pivot to the center makes both ends wave, and the collar can appear to come loose.

## Test a different width

The entire street sits in a fixed 390 by 420 drawing area inside a FittedBox. The order details below it are regular Flutter widgets. Compare two phone widths and check that both wheels still meet the road while the order label remains readable.

The progress bar loops for demonstration purposes. In a real delivery app, arrival estimates should come from order updates. The [React Native example](https://shabeeb.baydot.net/blog/react-native-rider-animation/) shows the equivalent timing calculation with frame callbacks.
