# Pause a React Native delivery animation without a jump

Try pausing a delivery animation just as a shop sign reaches the rider’s helmet. Wait five seconds and resume. If the shop has vanished, the app probably stopped drawing frames while its clock kept advancing.

In Saffron, the same clock drives the road, two wheels, the rider’s scarf and a simulated order progress bar. Keeping a separate timer for each would give us five different places to get pause and resume wrong.

## Keep the last visible time

The [React Native example](https://github.com/shabeebhasan/native-ui-fieldnotes/blob/main/rider/react-native/App.js) stores the elapsed seconds of the last frame in a ref. A new run uses the first callback timestamp as its local origin.

```js
const base = bank.current;
function tick(ms) {
  start ??= ms;
  bank.current = base + (ms - start) / 1000;
  setTime(bank.current);
  id = requestAnimationFrame(tick);
}
```

The effect returns a cleanup function that cancels the outstanding frame request. During a pause it schedules nothing. On resume, the first callback contributes zero new seconds, so the sign stays beside the helmet.

## Turn a distance into a rotation

The wheel art is 60 drawing units across. Divide the road distance by 30 to get the angle in radians. React Native accepts the rotation as a string with a unit. Here the translations already include the screen scale.

```js
transform: [
  {translateX: x * s},
  {translateY: y * s},
  {rotate: angle + 'rad'}
]
```

The rotation stays the same across phone widths. Doubling both the distance and the radius cancels out in the division. Scaling just the distance would make the wheels turn twice as fast.

## Where this version costs time

This small example uses React state on each frame. That makes the arithmetic easy to inspect but gives the JavaScript thread work on every update. If you add a live order list, keep that list outside the animated component. Profile a release build during scrolling before choosing between this implementation and [React Native’s animation APIs](https://reactnative.dev/docs/animations).

Watch the storefront and wheels in the clip, then try the pause test in the app. The [Flutter version](https://shabeeb.baydot.net/blog/flutter-ticker-delivery-rider/) uses the same artwork with a different clock.
