// File name: lib/game/game_engine.dart

import 'package:flame/events.dart';
import 'package:flutter/material.dart';
import 'package:flame/game.dart';
import 'package:flame/components.dart';
import 'package:flame/input.dart';
import 'package:flame_riverpod/flame_riverpod.dart';
import '../state/game_economy_provider.dart';
import '../models/game_models.dart';
import 'generator_component.dart';

class GridBackground extends PositionComponent {
  GridBackground() : super(size: Vector2(10000, 10000), position: Vector2(-5000, -5000));

  @override
  void render(Canvas canvas) {
    canvas.drawRect(size.toRect(), Paint()..color = const Color(0xFF388E3C));

    final gridPaint = Paint()
      ..color = Colors.black.withOpacity(0.15)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    for (double i = 0; i < size.x; i += 200) {
      canvas.drawLine(Offset(i, 0), Offset(i, size.y), gridPaint);
    }
    for (double i = 0; i < size.y; i += 200) {
      canvas.drawLine(Offset(0, i), Offset(size.x, i), gridPaint);
    }
  }
}

class NightFilterOverlay extends PositionComponent {
  double currentOpacity = 0.0;

  NightFilterOverlay() : super(size: Vector2(10000, 10000), position: Vector2(-5000, -5000));

  @override
  void render(Canvas canvas) {
    if (currentOpacity > 0.0) {
      canvas.drawRect(
        size.toRect(),
        Paint()..color = Colors.indigo[900]!.withOpacity(currentOpacity),
      );
    }
  }
}

class TycoonGame extends FlameGame with RiverpodGameMixin, ScaleDetector, ScrollDetector {
  String _lastKnownDistrict = '';
  late double _startZoom;
  late NightFilterOverlay _nightOverlay;

  // FIX: The Engine now controls generator dragging to prevent gesture conflicts
  GeneratorComponent? _draggedGenerator;
  Vector2? _dragStartPosition;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    world.add(GridBackground());

    _nightOverlay = NightFilterOverlay();
    world.add(_nightOverlay);

    camera.viewfinder.position = Vector2(250, 300);
    camera.viewfinder.zoom = 1.0;
  }

  // --- THE UNIFIED MASTER GESTURE CONTROLLER ---
  @override
  void onScaleStart(ScaleStartInfo info) {
    _startZoom = camera.viewfinder.zoom;
    _draggedGenerator = null;
    _dragStartPosition = null;

    // Convert the screen touch location to exact World coordinates
    final screenPoint = Vector2(info.raw.localFocalPoint.dx, info.raw.localFocalPoint.dy);
    final worldPoint = camera.globalToLocal(screenPoint);

    // Check if the user's finger landed directly on a Generator
    for (final comp in world.children.whereType<GeneratorComponent>()) {
      if (comp.containsPoint(worldPoint)) {
        _draggedGenerator = comp;
        _dragStartPosition = comp.position.clone();
        break; // Stop looking once we find the touched generator
      }
    }
  }

  @override
  void onScaleUpdate(ScaleUpdateInfo info) {
    final currentScale = info.scale.global;

    // 1. ZOOMING: If the scale changes, pinch the camera (ignore dragging)
    if (!currentScale.isIdentity()) {
      camera.viewfinder.zoom = (_startZoom * currentScale.y).clamp(0.3, 3.0);
      return;
    }

    final delta = info.delta.global;
    if (delta.isZero()) return;

    // 2. DRAGGING GENERATOR: If we grabbed a machine, move it across the grass
    if (_draggedGenerator != null) {
      _draggedGenerator!.position += delta / camera.viewfinder.zoom;
      return;
    }

    // 3. PANNING CAMERA: If we touched empty grass, pan the world
    camera.viewfinder.position -= delta / camera.viewfinder.zoom;
  }

  @override
  void onScaleEnd(ScaleEndInfo info) {
    if (_draggedGenerator != null && _dragStartPosition != null) {
      // Calculate how far the user actually dragged the machine
      final distanceMoved = _draggedGenerator!.position.distanceTo(_dragStartPosition!);

      if (distanceMoved < 5.0) {
        // TAP DETECTED: They didn't really move it. Open the detail menu!
        ref.read(selectedGeneratorIdProvider.notifier).state = _draggedGenerator!.genState.id;
      } else {
        // DRAG DETECTED: They dragged it! Save the new permanent location to Riverpod!
        ref.read(gameEconomyProvider.notifier).updateGeneratorPosition(
          _draggedGenerator!.genState.id,
          _draggedGenerator!.position.x,
          _draggedGenerator!.position.y,
        );
      }

      _draggedGenerator = null;
      _dragStartPosition = null;
    }
  }
  // ---------------------------------------------

  @override
  void onScroll(PointerScrollInfo info) {
    final zoomDelta = info.scrollDelta.global.y > 0 ? -0.1 : 0.1;
    camera.viewfinder.zoom = (camera.viewfinder.zoom + zoomDelta).clamp(0.3, 3.0);
  }

  @override
  void update(double dt) {
    super.update(dt);
    final gameState = ref.read(gameEconomyProvider);
    final currentDistrict = gameState.profile.currentDistrict;
    final stateGenerators = gameState.generators;

    final hour = gameState.inGameHour;
    if (hour >= 18 && hour < 21) {
      _nightOverlay.currentOpacity = ((hour - 18) + (gameState.inGameMinute / 60.0)) * 0.15;
    } else if (hour >= 21 || hour < 4) {
      _nightOverlay.currentOpacity = 0.50;
    } else if (hour >= 4 && hour < 6) {
      _nightOverlay.currentOpacity = 0.50 - (((hour - 4) + (gameState.inGameMinute / 60.0)) * 0.25);
    } else {
      _nightOverlay.currentOpacity = 0.0;
    }

    if (_lastKnownDistrict != currentDistrict) {
      _transitionToNewDistrict(currentDistrict, stateGenerators);
    } else {
      _syncGenerators(stateGenerators);
    }
  }

  void _transitionToNewDistrict(String newDistrict, List<GeneratorState> newGenerators) {
    world.children.whereType<GeneratorComponent>().forEach((comp) => comp.removeFromParent());
    _lastKnownDistrict = newDistrict;

    for (var genState in newGenerators) {
      world.add(GeneratorComponent(genState: genState));
    }
  }

  void _syncGenerators(List<GeneratorState> stateGenerators) {
    final visualGenerators = world.children.whereType<GeneratorComponent>().toList();

    for (var stateGen in stateGenerators) {
      try {
        final matchingVisual = visualGenerators.firstWhere((visual) => visual.genState.id == stateGen.id);
        matchingVisual.updateState(stateGen);
      } catch (e) {
        world.add(GeneratorComponent(genState: stateGen));
      }
    }
  }
}