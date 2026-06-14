// File name: lib/screens/generator_detail_overlay.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/game_models.dart';
import '../state/game_economy_provider.dart';
import '../state/audio_provider.dart';


class GeneratorDetailOverlay extends ConsumerWidget {
  const GeneratorDetailOverlay({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedId = ref.watch(selectedGeneratorIdProvider);

    // If no asset is highlighted, render a completely empty widget box safely hidden
    if (selectedId == null) return const SizedBox.shrink();

    final economyState = ref.watch(gameEconomyProvider);

    // Locate the highlighted generator item from memory
    final generator = economyState.generators.firstWhere(
          (g) => g.id == selectedId,
      orElse: () => const GeneratorState(
          id: "", modelName: "Unknown", capacityAmps: 0, fuelConsumptionPerHour: 0,
          currentHealth: 0, gridX: 0, gridY: 0, isRunning: false
      ),
    );

    // Guard fallback if the ID reference disappears out of bounds
    if (generator.id.isEmpty) return const SizedBox.shrink();

    final healthPercent = generator.currentHealth;
    final repairPrice = 45000.0; // Standard flat mechanic repair price
    final canAffordRepair = economyState.profile.balanceIqd >= repairPrice;

    return Positioned(
      bottom: 110, // Sits comfortably right above our primary navigation action rows
      left: 20,
      right: 20,
      child: Card(
        color: const Color(0xFF1E2124),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Colors.white12, width: 1.5),
        ),
        elevation: 12,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header title block with Close icon trigger
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        generator.modelName,
                        style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        "ID: ${generator.id.substring(generator.id.length - 6)}",
                        style: const TextStyle(color: Colors.grey, fontSize: 11),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.grey),
                    onPressed: () {
                      ref.read(selectedGeneratorIdProvider.notifier).state = null;
                    },
                  )
                ],
              ),
              const Divider(color: Colors.white12),
              const SizedBox(height: 8),

              // Operational Specifications Metrics Info
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("Capacity: ${generator.capacityAmps.toInt()} Amps", style: const TextStyle(color: Colors.white70)),
                  Text("Burn Rate: ${generator.fuelConsumptionPerHour.toInt()} L/hr", style: const TextStyle(color: Colors.white70)),
                ],
              ),
              const SizedBox(height: 16),

              // Real-time Health bar degradation visual meter
              Row(
                children: [
                  const Icon(Icons.build, color: Colors.orangeAccent, size: 16),
                  const SizedBox(width: 8),
                  Text(
                    "Engine Health: ${(healthPercent * 100).toStringAsFixed(0)}%",
                    style: const TextStyle(color: Colors.white60, fontSize: 13, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: healthPercent,
                  minHeight: 10,
                  backgroundColor: Colors.white10,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    healthPercent > 0.5 ? Colors.green : (healthPercent > 0.2 ? Colors.orange : Colors.red),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Interaction Button Action Panel Lineup
              Row(
                children: [
                  // Action 1: On/Off Switch Toggle
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: generator.isRunning ? Colors.red[800] : Colors.green[800],
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      icon: Icon(generator.isRunning ? Icons.power_settings_new : Icons.play_arrow, color: Colors.white),
                      label: Text(
                        generator.isRunning ? "STOP ENGINE" : "START ENGINE",
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                      onPressed: generator.currentHealth <= 0.0
                          ? () => ref.read(audioProvider.notifier).playError() // Play error if broken
                          : () {
                        if (!generator.isRunning) {
                          // Play heavy engine revving sound when turning ON
                          ref.read(audioProvider.notifier).playEngineStart();
                        }
                        ref.read(gameEconomyProvider.notifier).toggleGenerator(generator.id);
                      },
                    ),
                  ),
                  const SizedBox(width: 12),

                  // Action 2: Mechanic Call Repair deployment
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: canAffordRepair ? Colors.amber : Colors.white12),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      icon: Icon(Icons.moped, color: canAffordRepair ? Colors.amber : Colors.grey),
                      label: Text(
                        "REPAIR (${repairPrice.toInt()} IQD)",
                        style: TextStyle(color: canAffordRepair ? Colors.amber : Colors.grey, fontWeight: FontWeight.bold, fontSize: 12),
                      ),
                      onPressed: (healthPercent < 1.0 && canAffordRepair)
                          ? () {
                        ref.read(gameEconomyProvider.notifier).repairGenerator(generator.id, repairPrice);
                      }
                          : null, // Lock button if fully tuned up or player is broke
                    ),
                  ),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }
}