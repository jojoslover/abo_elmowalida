// File name: lib/screens/upgrades_overlay.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../state/game_economy_provider.dart';
import '../state/audio_provider.dart';
import 'bottom_action_dock.dart';



class UpgradesOverlay extends ConsumerWidget {
  const UpgradesOverlay({super.key});

  void _openUpgradesMenu(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1F2124),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Padding(
                padding: EdgeInsets.all(16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.diamond, color: Colors.amber, size: 28),
                    SizedBox(width: 8),
                    Text(
                      "Ministry Connections",
                      style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.0),
                child: Text(
                  "Spend Golden Dinars to permanently upgrade your empire.",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white54, fontSize: 12),
                ),
              ),
              const SizedBox(height: 16),

              // Fuel Efficiency Upgrade Tile
              Consumer(builder: (context, ref, child) {
                final profile = ref.watch(gameEconomyProvider).profile;
                int currentLevel = profile.globalFuelEfficiencyLevel;
                int maxLevel = 10;
                int costGD = (currentLevel + 1) * 3;
                bool isMaxed = currentLevel >= maxLevel;
                bool canAfford = profile.goldenDinar >= costGD;

                return ListTile(
                  leading: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: isMaxed ? Colors.amber : Colors.blueGrey[800],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(Icons.water_drop, color: isMaxed ? Colors.black : Colors.amberAccent),
                  ),
                  title: Text(
                    "Fuel Optimizer (Lv. $currentLevel/$maxLevel)",
                    style: TextStyle(color: isMaxed ? Colors.amber : Colors.white, fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                      "Reduces fuel burn rate globally by ${currentLevel * 5}%.",
                      style: const TextStyle(color: Colors.white70, fontSize: 12)
                  ),
                  trailing: isMaxed
                      ? const Chip(
                    label: Text("MAXED", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 10)),
                    backgroundColor: Colors.amber,
                  )
                      : ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: canAfford ? Colors.amber : Colors.grey[800],
                    ),
                    onPressed: canAfford
                        ? () {
                      ref.read(audioProvider.notifier).playCash();
                      ref.read(gameEconomyProvider.notifier).upgradeFuelEfficiency();
                    }
                        : () => ref.read(audioProvider.notifier).playError(),
                    icon: Icon(Icons.monetization_on, size: 16, color: canAfford ? Colors.black : Colors.grey),
                    label: Text("$costGD GD", style: TextStyle(color: canAfford ? Colors.black : Colors.grey, fontWeight: FontWeight.bold)),
                  ),
                );
              }),
              const SizedBox(height: 24),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Floating button positioned on the left side of the screen
    return Positioned(
      bottom: 100,
      left: 20,
      child: FloatingActionButton.extended(
        heroTag: "upgrades_btn",
        backgroundColor: Colors.indigo,
        onPressed: () => _openUpgradesMenu(context, ref),
        icon: const Icon(Icons.diamond, color: Colors.amber),
        label: const Text("PERKS", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }
}