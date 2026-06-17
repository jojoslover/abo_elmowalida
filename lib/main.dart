// File name: lib/main.dart

import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flame_riverpod/flame_riverpod.dart';

import 'firebase_options.dart';
import 'screens/dashboard_layout.dart';
import 'screens/bottom_action_dock.dart';
import 'screens/generator_detail_overlay.dart';
import 'screens/random_event_overlay.dart';
import 'screens/offline_report_overlay.dart';
import 'game/game_engine.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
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
  // FIX: Properly typed key tracking implemented to satisfy the named 'key' constraint safely
  final _gameWidgetKey = GlobalKey<RiverpodAwareGameWidgetState<TycoonGame>>();
  late final TycoonGame _game;

  @override
  void initState() {
    super.initState();
    _game = TycoonGame();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // LAYER 1: The Base Game Canvas (Bottom)
          RiverpodAwareGameWidget(
            key: _gameWidgetKey, // FIX: Provided the required parameter back to the component
            game: _game,
          ),

          // LAYER 2: Live Statistics HUD (Top Banner)
          const Positioned(
            top: 0, left: 0, right: 0,
            child: RealtimeDashboardHud(),
          ),

          // LAYER 3: The Unified Action Dock (Bottom)
          const BottomActionDock(),

          // LAYER 4: Interactive Gameplay Modals
          const GeneratorDetailOverlay(),

          // LAYER 5: Full-Screen Popups (Highest Z-Index)
          const RandomEventOverlay(),
          const OfflineReportOverlay(),
        ],
      ),
    );
  }
}