// File name: lib/game/game_engine.dart

import 'package:flame/game.dart';
import 'package:flame/components.dart';
import 'package:flame_riverpod/flame_riverpod.dart';
import '../state/game_economy_provider.dart';
import '../models/game_models.dart';

// Assuming your generator sprite is called GeneratorComponent
// import 'generator_component.dart';

// FIX: Changed HasComponentRef to RiverpodComponentMixin
class TycoonGame extends FlameGame with RiverpodComponentMixin {
  String _lastKnownDistrict = '';

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    // Pre-load your background images here if needed
  }

  @override
  void update(double dt) {
    super.update(dt);

    // FIX: 'ref' is now correctly provided by RiverpodComponentMixin
    final gameState = ref.read(gameEconomyProvider);
    final currentDistrict = gameState.profile.currentDistrict;
    final currentGenerators = gameState.generators;

    // 2. Detect if the player traveled to a new district
    if (_lastKnownDistrict != currentDistrict) {
      _transitionToNewDistrict(currentDistrict, currentGenerators);
    } else {
      // 3. Detect if the player bought a NEW generator in the current district
      _syncGenerators(currentGenerators);
    }
  }

  void _transitionToNewDistrict(String newDistrict, List<GeneratorState> newGenerators) {
    print("Flame Engine: Transitioning canvas to $newDistrict...");

    // Wipe the canvas clean of all existing generators
    // (Assuming your visual generators are of type 'GeneratorComponent')
    // children.whereType<GeneratorComponent>().forEach((comp) => comp.removeFromParent());

    // Update our tracker
    _lastKnownDistrict = newDistrict;

    // Change the background image here based on the district if you want!
    // e.g., if (newDistrict == 'mansour') load VIP background...

    // Spawn the generators for the new district
    for (var genState in newGenerators) {
      _spawnVisualGenerator(genState);
    }
  }

  void _syncGenerators(List<GeneratorState> stateGenerators) {
    // Count how many visual generators are currently on the screen
    // final visualCount = children.whereType<GeneratorComponent>().length;

    // If the state has more generators than the screen, spawn the missing ones
    // if (stateGenerators.length > visualCount) {
    //   final newGenState = stateGenerators.last;
    //   _spawnVisualGenerator(newGenState);
    // }
  }

  void _spawnVisualGenerator(GeneratorState genState) {
    // Instantiate your visual Flame component here and add it to the game
    // final genComponent = GeneratorComponent(genState: genState);
    // add(genComponent);
  }
}