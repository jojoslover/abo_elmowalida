// File name: lib/screens/random_event_overlay.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../state/game_economy_provider.dart';
import '../state/audio_provider.dart';

class RandomEventOverlay extends ConsumerWidget {
  const RandomEventOverlay({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {

    // Listen for new events to trigger the alarm sound
    ref.listen<GameStateContainer>(gameEconomyProvider, (previous, current) {
      if (previous?.activeEventDialog == null && current.activeEventDialog != null) {
        ref.read(audioProvider.notifier).playAlert();
      }
    });

    // 1. Fetch all required variables from the Riverpod state
    final activeEvent = ref.watch(gameEconomyProvider).activeEventDialog;
    final isHeatwave = ref.watch(gameEconomyProvider).isHeatwaveActive;

    // THE MISSING VARIABLE IS RIGHT HERE:
    final heatwaveTimer = ref.watch(gameEconomyProvider).heatwaveTimeRemaining;

    return Stack(
      children: [
        // Heatwave Screen Tint & Warning
        if (isHeatwave)
          Positioned.fill(
            child: IgnorePointer(
              child: Container(
                color: Colors.redAccent.withOpacity(0.15),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.local_fire_department, color: Colors.redAccent, size: 100),
                    Text(
                      "EXTREME HEAT: $heatwaveTimer s",
                      style: const TextStyle(color: Colors.redAccent, fontSize: 32, fontWeight: FontWeight.bold, letterSpacing: 2),
                    ),
                  ],
                ),
              ),
            ),
          ),

        // Dramatic Pop-Up Dialog
        if (activeEvent != null)
          Positioned.fill(
            child: Container(
              color: Colors.black.withOpacity(0.7),
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 30),
                  child: Card(
                    color: const Color(0xFF1F2124),
                    elevation: 20,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(color: activeEvent.color, width: 2),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(activeEvent.icon, color: activeEvent.color, size: 64),
                          const SizedBox(height: 16),
                          Text(
                            activeEvent.title,
                            textAlign: TextAlign.center,
                            style: TextStyle(color: activeEvent.color, fontSize: 24, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            activeEvent.description,
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.white70, fontSize: 16, height: 1.5),
                          ),
                          const SizedBox(height: 24),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: activeEvent.color,
                                padding: const EdgeInsets.symmetric(vertical: 16),
                              ),
                              onPressed: () {
                                ref.read(gameEconomyProvider.notifier).clearActiveEvent();
                              },
                              child: const Text("ACKNOWLEDGE", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
                            ),
                          )
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}