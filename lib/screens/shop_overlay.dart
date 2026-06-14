// File name: lib/screens/shop_overlay.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../state/game_economy_provider.dart';
import '../state/audio_provider.dart';


class ShopOverlay extends ConsumerWidget {
  const ShopOverlay({super.key});

  void _openShopMenu(BuildContext context, WidgetRef ref) {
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
                child: Text(
                  "Generator Market",
                  style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ),
              _buildShopItem(
                context: context,
                ref: ref,
                modelName: "Used Tiger Mini",
                cost: 15000,
                amps: 30,
                fuelBurn: 4.0,
                iconColor: Colors.redAccent,
                requiredLevel: 1, // Unlocked instantly
              ),
              _buildShopItem(
                context: context,
                ref: ref,
                modelName: "Basic Kipor",
                cost: 120000,
                amps: 100,
                fuelBurn: 9.0,
                iconColor: Colors.orangeAccent,
                requiredLevel: 2, // Locked until Level 2
              ),
              _buildShopItem(
                context: context,
                ref: ref,
                modelName: "Local Assembled",
                cost: 350000,
                amps: 250,
                fuelBurn: 20.0,
                iconColor: Colors.greenAccent,
                requiredLevel: 4, // Locked until Level 4
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildShopItem({
    required BuildContext context,
    required WidgetRef ref,
    required String modelName,
    required double cost,
    required double amps,
    required double fuelBurn,
    required Color iconColor,
    required int requiredLevel,
  }) {
    final gameState = ref.watch(gameEconomyProvider);
    final balance = gameState.profile.balanceIqd;
    final currentLevel = gameState.profile.level;

    // Check if the player meets the level requirement
    final isUnlocked = currentLevel >= requiredLevel;
    final canAfford = balance >= cost;

    return ListTile(
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
            color: isUnlocked ? iconColor : Colors.grey[800],
            borderRadius: BorderRadius.circular(8)
        ),
        child: Icon(isUnlocked ? Icons.power : Icons.lock, color: Colors.white),
      ),
      title: Text(
          isUnlocked ? modelName : "Locked (Level $requiredLevel Required)",
          style: TextStyle(color: isUnlocked ? Colors.white : Colors.grey, fontWeight: FontWeight.bold)
      ),
      subtitle: isUnlocked ? Text(
        "Generates: ${amps.toInt()} Amps | Burns: $fuelBurn L/hr",
        style: TextStyle(color: Colors.grey[400], fontSize: 12),
      ) : const SizedBox.shrink(), // Hide stats if locked
        trailing: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: (isUnlocked && canAfford) ? Colors.blueAccent : Colors.grey[800],
          ),
          onPressed: () {
            if (!isUnlocked) return; // Do nothing if locked

            if (canAfford) {
              // SUCCESS: Play cash sound, buy item, close menu
              ref.read(audioProvider.notifier).playCash();
              ref.read(gameEconomyProvider.notifier).buyGenerator(modelName, cost, amps, fuelBurn);

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Purchased $modelName successfully!')),
              );
              Navigator.pop(context);
            } else {
              // ERROR: Play buzzer, player is broke
              ref.read(audioProvider.notifier).playError();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Not enough IQD!'), backgroundColor: Colors.red),
              );
            }
          },
          child: Text(
            isUnlocked ? "${cost.toInt()} IQD" : "LOCKED",
            style: TextStyle(color: (isUnlocked && canAfford) ? Colors.white : Colors.grey[500], fontWeight: FontWeight.bold),
          ),
        ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Positioned(
      bottom: 30,
      right: 20,
      child: FloatingActionButton.extended(
        backgroundColor: Colors.amber,
        onPressed: () => _openShopMenu(context, ref),
        icon: const Icon(Icons.shopping_cart, color: Colors.black87),
        label: const Text("SHOP", style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold)),
      ),
    );
  }
}