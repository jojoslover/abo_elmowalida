// File name: lib/game/house_component.dart

import 'package:flutter/material.dart';
import 'package:flame/components.dart';

class HouseComponent extends PositionComponent {
  bool isNight;
  bool hasPower;

  HouseComponent({
    required Vector2 position,
    required this.isNight,
    required this.hasPower,
  }) : super(position: position, size: Vector2(80, 80));

  // Called by the engine every frame to sync the lighting
  void updateState({required bool newIsNight, required bool newHasPower}) {
    isNight = newIsNight;
    hasPower = newHasPower;
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    // 1. Draw the rooftop Water Tank (Classic Iraqi Skyline)
    final tankPaint = Paint()..color = Colors.grey[400]!;
    canvas.drawRRect(
        RRect.fromRectAndRadius(const Rect.fromLTWH(45, 15, 20, 15), const Radius.circular(4)),
        tankPaint
    );

    // 2. Draw the House Base (Brownish Brick)
    final basePaint = Paint()..color = const Color(0xFF8B5A2B);
    canvas.drawRect(const Rect.fromLTWH(10, 30, 60, 50), basePaint);

    // 3. Draw the Flat Roof Line
    final roofPaint = Paint()..color = const Color(0xFF4A3018);
    canvas.drawRect(const Rect.fromLTWH(5, 25, 70, 5), roofPaint);

    // 4. Draw the Door
    final doorPaint = Paint()..color = const Color(0xFF3E2723);
    canvas.drawRect(const Rect.fromLTWH(30, 50, 20, 30), doorPaint);

    // 5. WINDOW LIGHTING LOGIC (The core visual feedback!)
    final windowPaint = Paint();
    if (isNight) {
      if (hasPower) {
        windowPaint.color = Colors.yellowAccent; // Glowing bright!
      } else {
        windowPaint.color = const Color(0xFF111111); // Blackout!
      }
    } else {
      // Daytime glass reflection
      windowPaint.color = Colors.lightBlueAccent.withOpacity(0.5);
    }

    // Left Window
    canvas.drawRect(const Rect.fromLTWH(15, 40, 10, 15), windowPaint);
    // Right Window
    canvas.drawRect(const Rect.fromLTWH(55, 40, 10, 15), windowPaint);
  }
}