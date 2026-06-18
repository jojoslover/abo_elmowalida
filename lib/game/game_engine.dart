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
import 'house_component.dart'; // NEW: Import the neighborhood component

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

  @override
  void onScaleStart(ScaleStartInfo info) {
    _startZoom = camera.viewfinder.zoom;
    _draggedGenerator = null;
    _dragStartPosition = null;

    final screenPoint = Vector2(info.raw.localFocalPoint.dx, info.raw.localFocalPoint.dy);
    final worldPoint = camera.globalToLocal(screenPoint);

    for (final comp in world.children.whereType<GeneratorComponent>()) {
      if (comp.containsPoint(worldPoint)) {
        _draggedGenerator = comp;
        _dragStartPosition = comp.position.clone();
        break;
      }
    }
  }

  @override
  void onScaleUpdate(ScaleUpdateInfo info) {
    final currentScale = info.scale.global;

    if (!currentScale.isIdentity()) {
      camera.viewfinder.zoom = (_startZoom * currentScale.y).clamp(0.3, 3.0);
      return;
    }

    final delta = info.delta.global;
    if (delta.isZero()) return;

    if (_draggedGenerator != null) {
      _draggedGenerator!.position += delta / camera.viewfinder.zoom;
      return;
    }

    camera.viewfinder.position -= delta / camera.viewfinder.zoom;
  }

  @override
  void onScaleEnd(ScaleEndInfo info) {
    if (_draggedGenerator != null && _dragStartPosition != null) {
      final distanceMoved = _draggedGenerator!.position.distanceTo(_dragStartPosition!);

      if (distanceMoved < 5.0) {
        ref.read(selectedGeneratorIdProvider.notifier).state = _draggedGenerator!.genState.id;
      } else {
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

    // 1. Calculate Day/Night Optics
    final hour = gameState.inGameHour;
    bool isNight = hour >= 18 || hour < 6;

    if (hour >= 18 && hour < 21) {
      _nightOverlay.currentOpacity = ((hour - 18) + (gameState.inGameMinute / 60.0)) * 0.15;
    } else if (hour >= 21 || hour < 4) {
      _nightOverlay.currentOpacity = 0.50;
    } else if (hour >= 4 && hour < 6) {
      _nightOverlay.currentOpacity = 0.50 - (((hour - 4) + (gameState.inGameMinute / 60.0)) * 0.25);
    } else {
      _nightOverlay.currentOpacity = 0.0;
    }

    // 2. Calculate Power Grid Health for the Houses
    double totalProduced = stateGenerators.where((g) => g.isRunning).fold(0.0, (sum, g) => sum + g.capacityAmps);
    double demandPerCustomer = isNight ? 10.0 : 5.0;
    double totalDemanded = (gameState.profile.totalCustomers * demandPerCustomer) + (gameState.hasActiveWasta ? 25.0 : 0.0);
    bool hasPower = totalProduced >= totalDemanded;

    if (_lastKnownDistrict != currentDistrict) {
      _transitionToNewDistrict(currentDistrict, stateGenerators);
    } else {
      _syncGenerators(stateGenerators);
      // Sync the visual neighborhood
      _syncHouses(gameState.profile.totalCustomers, isNight, hasPower);
    }
  }

  // --- NEW: THE NEIGHBORHOOD BUILDER ---
  void _syncHouses(int totalCustomers, bool isNight, bool hasPower) {
    final visualHouses = world.children.whereType<HouseComponent>().toList();

    // If the state has more customers than visual houses, build new ones!
    while (visualHouses.length < totalCustomers) {
      int index = visualHouses.length;

      // Neighborhood Math: Spawn them in neat rows far above the starting generators
      double houseX = (index % 10) * 100.0; // 10 houses per row
      double houseY = -150.0 - (index ~/ 10) * 120.0; // Stack rows upwards

      final newHouse = HouseComponent(
        position: Vector2(houseX, houseY),
        isNight: isNight,
        hasPower: hasPower,
      );

      world.add(newHouse);
      visualHouses.add(newHouse);
    }

    // Instantly push the Day/Night and Power states to all existing houses
    for (var house in visualHouses) {
      house.updateState(newIsNight: isNight, newHasPower: hasPower);
    }
  }

  // -------------------------------------

  void _transitionToNewDistrict(String newDistrict, List<GeneratorState> newGenerators) {
    // Wipe everything (Generators AND Houses) when moving to a new district
    world.children.whereType<GeneratorComponent>().forEach((comp) => comp.removeFromParent());
    world.children.whereType<HouseComponent>().forEach((comp) => comp.removeFromParent());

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