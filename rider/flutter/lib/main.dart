import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

const plum = Color(0xff242032);
void main() => runApp(
  MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      colorSchemeSeed: plum,
      scaffoldBackgroundColor: const Color(0xfffff9eb),
    ),
    home: const Ride(),
  ),
);

class Ride extends StatefulWidget {
  const Ride({super.key});
  @override
  State<Ride> createState() => _RideState();
}

class _RideState extends State<Ride> with SingleTickerProviderStateMixin {
  double seconds = 0, bank = 0;
  late final Ticker clock;

  @override
  void initState() {
    super.initState();
    clock = createTicker((elapsed) {
      setState(() => seconds = bank + elapsed.inMicroseconds / 1e6);
    })..start();
  }

  void toggle() {
    setState(() {
      if (clock.isActive) {
        bank = seconds;
        clock.stop();
      } else {
        clock.start();
      }
    });
  }

  @override
  void dispose() {
    clock.dispose();
    super.dispose();
  }

  Widget layer(
    String name,
    double x,
    double y,
    double w,
    double h, [
    double angle = 0,
  ]) => Positioned(
    left: x,
    top: y,
    width: w,
    height: h,
    child: Transform.rotate(
      angle: angle,
      alignment: name == 'scarf' ? Alignment.centerRight : Alignment.center,
      child: Image.asset(
        'art/$name.png',
        fit: BoxFit.fill,
        excludeFromSemantics: true,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final d = seconds * 155;
    final bounce = 1.65 * math.sin(d / 12);
    const small = TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.bold,
      color: plum,
    );
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            SizedBox(
              width: double.infinity,
              child: FittedBox(
                child: SizedBox(
                  width: 390,
                  height: 420,
                  child: ClipRect(
                    child: Stack(
                      children: [
                        layer('sky', 0, 0, 390, 420),
                        for (final x in [0.0, 780.0])
                          layer('town', x - (d * 0.24) % 780, 0, 780, 420),
                        for (final x in [0.0, 780.0])
                          layer('street', x - d % 780, 0, 780, 420),
                        layer('shadow', 58, 368, 270, 20),
                        for (final x in [93.0, 236.0])
                          layer('wheel', x, 317, 60, 60, d / 30),
                        layer(
                          'scarf',
                          88,
                          184 + bounce,
                          76,
                          28,
                          math.sin(seconds * 10) * 7 * math.pi / 180,
                        ),
                        layer('rider', 0, bounce, 390, 420),
                        const Positioned(
                          top: 60,
                          left: 24,
                          child: Text(
                            'Saffron.',
                            style: TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 30,
                              color: plum,
                            ),
                          ),
                        ),
                        const Positioned(
                          top: 74,
                          right: 24,
                          child: Text('FLUTTER   /   04', style: small),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(25),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('ORDER  #0812', style: small),
                      Text(
                        clock.isActive ? '●  ON THE WAY' : 'PAUSED',
                        style: small.copyWith(color: const Color(0xff116951)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Dinner’s rolling.',
                    style: TextStyle(
                      fontSize: 35,
                      fontWeight: FontWeight.w900,
                      color: plum,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Margherita  ×  1     /     Basil soda  ×  2',
                    style: TextStyle(fontSize: 16, color: plum),
                  ),
                  const SizedBox(height: 20),
                  LinearProgressIndicator(
                    value: seconds % 14 / 14,
                    minHeight: 7,
                    color: Colors.orange,
                    backgroundColor: const Color(0xffe7ddd1),
                  ),
                  const SizedBox(height: 14),
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Forno', style: small),
                      Text('Olive Street', style: small),
                    ],
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: FilledButton(
                      onPressed: toggle,
                      style: FilledButton.styleFrom(backgroundColor: plum),
                      child: Text(
                        clock.isActive ? 'Pause ride  Ⅱ' : 'Resume ride  ▶',
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
