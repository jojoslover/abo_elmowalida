// File name: lib/main.dart

import 'package:firebase_core/firebase_core.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flame/game.dart';
import 'package:flame/events.dart'; // NEW: Required for processing TapCallbacks input interactions
import 'package:flame_riverpod/flame_riverpod.dart';
import 'screens/fuel_market_overlay.dart';
import 'state/game_economy_provider.dart';
import 'models/game_models.dart';
import 'screens/shop_overlay.dart';
import 'screens/marketing_overlay.dart';
import 'screens/dashboard_layout.dart';
import 'screens/generator_detail_overlay.dart'; // NEW: Detail interface layer import
import 'screens/random_event_overlay.dart';
import 'firebase_options.dart';
// Firebase Imports
import 'package:firebase_core/firebase_core.dart';
import 'screens/offline_report_overlay.dart';

import 'screens/employee_overlay.dart';
import 'screens/settings_overlay.dart';

import 'screens/upgrades_overlay.dart';

void main() async {
  // 1. Ensure Flutter bindings are initialized before Firebase
  WidgetsFlutterBinding.ensureInitialized();

  // 2. Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(
    const ProviderScope(
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Abo El-mowalida Tycoon',
        home: GameScreen(),
      ),
    ),
  );
}

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  final _gameWidgetKey = GlobalKey<RiverpodAwareGameWidgetState<GeneratorTycoonGame>>();
  late final GeneratorTycoonGame _game;

  @override
  void initState() {
    super.initState();
    _game = GeneratorTycoonGame();
  }

  // 2. Update the Stack in _GameScreenState's build method:
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // LAYER 1: The Base Game Canvas (Bottom)
          RiverpodAwareGameWidget(
            key: _gameWidgetKey,
            game: _game,
          ),

          // LAYER 2: Live Statistics HUD (Top Banner)
          const Positioned(
            top: 0, left: 0, right: 0,
            child: RealtimeDashboardHud(),
          ),

          // LAYER 3: The UI Navigation Buttons
          const MarketingOverlay(),  // Bottom Left
          const FuelMarketOverlay(), // Bottom Center
          const ShopOverlay(),       // Bottom Right
          const EmployeeOverlay(),   // Bottom Right (Above Shop)
          const UpgradesOverlay(),   // NEW - Bottom Left (Above Marketing)
          const SettingsOverlay(),   // Top Right (Below HUD)

          // LAYER 4: Interactive Gameplay Modals
          const GeneratorDetailOverlay(),

          // LAYER 5: Full-Screen Popups (Highest Z-Index, draws over everything)
          const RandomEventOverlay(),
          const OfflineReportOverlay(),
        ],

      ),
    );
  }


}

class GeneratorTycoonGame extends FlameGame with RiverpodGameMixin {
  @override
  Color backgroundColor() => const Color(0xFF2E3136);

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    add(GeneratorManagerComponent());
  }
}

class GeneratorManagerComponent extends Component with RiverpodComponentMixin {
  @override
  void onMount() {
    addToGameWidgetBuild(() {
      final initialState = ref.read(gameEconomyProvider);
      for (var genData in initialState.generators) {
        parent?.add(GeneratorEntity(
          generatorId: genData.id,
          position: Vector2(genData.gridX, genData.gridY),
        ));
      }

      ref.listen(gameEconomyProvider, (previous, current) {
        final previousCount = previous?.generators.length ?? 0;
        final currentCount = current.generators.length;

        if (currentCount > previousCount) {
          final newGenData = current.generators.last;

          parent?.add(GeneratorEntity(
            generatorId: newGenData.id,
            position: Vector2(newGenData.gridX, newGenData.gridY),
          ));
        }
      });
    });

    super.onMount();
  }
}

// NEW: Mixed in TapCallbacks to receive raw engine user tap down selections cleanly
class GeneratorEntity extends PositionComponent with RiverpodComponentMixin, TapCallbacks {
  final String generatorId;

  late RectangleComponent baseBox;
  late CircleComponent smokeIndicator;

  bool _wasRunning = true;

  GeneratorEntity({
    required this.generatorId,
    required super.position,
  }) : super(size: Vector2(64, 64), anchor: Anchor.center);

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    baseBox = RectangleComponent(
      size: Vector2(64, 64),
      paint: Paint()..color = Colors.blueAccent,
    );
    add(baseBox);

    smokeIndicator = CircleComponent(
      radius: 12,
      position: Vector2(32, -10),
      anchor: Anchor.center,
      paint: Paint()..color = Colors.grey,
    );
    add(smokeIndicator);
  }

  // NEW: Capture touch input events mapside straight back up streams to Riverpod
  @override
  void onTapDown(TapDownEvent event) {
    // Write selected entity mapping down to global consumer state
    ref.read(selectedGeneratorIdProvider.notifier).state = generatorId;
    event.handled = true; // Block event propagation down back-layer canvas
  }

  @override
  void onMount() {
    addToGameWidgetBuild(() {
      ref.listen(gameEconomyProvider, (previousState, currentState) {
        // Handle case where generator data might no longer exist
        final myData = currentState.generators.firstWhere(
              (gen) => gen.id == generatorId,
          orElse: () => const GeneratorState(
              id: "", modelName: "", capacityAmps: 0, fuelConsumptionPerHour: 0,
              currentHealth: 0, gridX: 0, gridY: 0, isRunning: false
          ),
        );

        if (myData.id.isEmpty) return;

        if (myData.isRunning != _wasRunning) {
          _wasRunning = myData.isRunning;

          if (_wasRunning) {
            baseBox.paint.color = Colors.blueAccent;
            smokeIndicator.paint.color = Colors.grey;
          } else {
            baseBox.paint.color = Colors.red.withOpacity(0.5);
            smokeIndicator.paint.color = Colors.transparent;
          }
        }

        if (_wasRunning && myData.currentHealth < 0.5) {
          smokeIndicator.paint.color = Colors.black87;
        }
      });
    });

    super.onMount();
  }
}