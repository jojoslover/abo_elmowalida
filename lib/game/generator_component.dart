// File name: lib/game/generator_component.dart

import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flame/components.dart';
import '../models/game_models.dart';

class SmokeParticle {
  Vector2 position;
  Vector2 velocity;
  double life;
  double maxLife;
  double size;

  SmokeParticle({
    required this.position,
    required this.velocity,
    required this.life,
    required this.maxLife,
    required this.size,
  });
}

// FIX: Removed DragCallbacks and TapCallbacks to prevent gesture hijacking!
class GeneratorComponent extends PositionComponent {
  GeneratorState genState;

  final Random _rnd = Random();
  double _smokeTimer = 0;
  double _lightBlinkTimer = 0;
  bool _isLightOn = false;

  final List<SmokeParticle> _smokeParticles = [];

  GeneratorComponent({required this.genState})
      : super(
    position: Vector2(genState.gridX, genState.gridY),
    size: Vector2(140, 90),
  );

  void updateState(GeneratorState newState) {
    genState = newState;
  }

  @override
  void update(double dt) {
    super.update(dt);

    if (genState.isRunning && genState.currentHealth > 0.0) {
      _lightBlinkTimer += dt;
      if (_lightBlinkTimer >= 0.5) {
        _isLightOn = !_isLightOn;
        _lightBlinkTimer = 0;
      }

      _smokeTimer += dt;
      if (_smokeTimer >= 0.1) {
        _spawnSmoke();
        _smokeTimer = 0;
      }
    } else {
      _isLightOn = true;
    }

    for (int i = _smokeParticles.length - 1; i >= 0; i--) {
      var p = _smokeParticles[i];
      p.life += dt;
      if (p.life >= p.maxLife) {
        _smokeParticles.removeAt(i);
      } else {
        p.position += p.velocity * dt;
        p.size += dt * 20;
      }
    }
  }

  void _spawnSmoke() {
    int amount = 2 + _rnd.nextInt(2);
    for (int i = 0; i < amount; i++) {
      _smokeParticles.add(SmokeParticle(
        position: Vector2(35, -15),
        velocity: Vector2((_rnd.nextDouble() - 0.5) * 40, -50 - _rnd.nextDouble() * 50),
        life: 0,
        maxLife: 1.5 + _rnd.nextDouble(),
        size: 6 + _rnd.nextDouble() * 5,
      ));
    }
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    // Render smoke behind
    for (var p in _smokeParticles) {
      final progress = p.life / p.maxLife;
      final opacity = (1.0 - progress).clamp(0.0, 1.0);
      final paint = Paint()..color = Colors.black.withOpacity(opacity * 0.8);
      canvas.drawCircle(p.position.toOffset(), p.size, paint);
    }

    canvas.save();
    // Vibrating shake effect
    if (genState.isRunning && genState.currentHealth > 0.0) {
      double shakeX = (_rnd.nextDouble() - 0.5) * 3;
      double shakeY = (_rnd.nextDouble() - 0.5) * 3;
      canvas.translate(shakeX, shakeY);
    }

    // Main steel body
    final bodyPaint = Paint()..color = const Color(0xFF2C303A);
    canvas.drawRRect(
      RRect.fromRectAndRadius(size.toRect(), const Radius.circular(8)),
      bodyPaint,
    );

    // Exhaust pipe
    final pipePaint = Paint()..color = const Color(0xFF1A1A1A);
    canvas.drawRect(const Rect.fromLTWH(25, -20, 20, 20), pipePaint);

    // Blinking status light
    final lightPaint = Paint();
    if (genState.currentHealth <= 0.0) {
      lightPaint.color = Colors.redAccent;
    } else if (genState.isRunning) {
      lightPaint.color = _isLightOn ? Colors.greenAccent : Colors.green[900]!;
    } else {
      lightPaint.color = Colors.orangeAccent;
    }

    canvas.drawCircle(Offset(size.x - 15, 20), 6, lightPaint);
    _drawHealthBar(canvas);
    canvas.restore();
  }

  void _drawHealthBar(Canvas canvas) {
    final double barWidth = size.x;
    const double barHeight = 8.0;
    const double yOffset = -35.0;

    canvas.drawRect(
      Rect.fromLTWH(0, yOffset, barWidth, barHeight),
      Paint()..color = Colors.red[900]!,
    );

    canvas.drawRect(
      Rect.fromLTWH(0, yOffset, barWidth * genState.currentHealth, barHeight),
      Paint()..color = Colors.greenAccent,
    );
  }
}