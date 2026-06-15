// File name: lib/screens/dashboard_layout.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../state/game_economy_provider.dart';
import 'map_selection_overlay.dart';

class RealtimeDashboardHud extends ConsumerWidget {
  const RealtimeDashboardHud({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gameState = ref.watch(gameEconomyProvider);
    final profile = gameState.profile;

    double totalProduced = gameState.generators
        .where((g) => g.isRunning)
        .fold(0.0, (sum, g) => sum + g.capacityAmps);

    double totalDemanded = profile.totalCustomers * 5.0;
    Color gridColor = totalProduced >= totalDemanded ? Colors.greenAccent : Colors.redAccent;

    // --- BUG FIX 2: Fixed Progression Math for UI ---
    final int customersNeededForNext = ref.read(gameEconomyProvider.notifier).getCustomersNeededForNextLevel(profile.level);

    // Get the base customer requirement of the previous level to calculate true progress in THIS level
    final int baseCustomersForCurrentLevel = profile.level == 1 ? 0 : ref.read(gameEconomyProvider.notifier).getCustomersNeededForNextLevel(profile.level - 1);

    final int currentLevelProgress = profile.totalCustomers - baseCustomersForCurrentLevel;
    final int requiredForNextLevel = customersNeededForNext - baseCustomersForCurrentLevel;

    final double xpProgress = (currentLevelProgress / requiredForNextLevel).clamp(0.0, 1.0);

    // Dynamic warning flag if they meet the threshold but lack reputation
    final bool stuckOnReputation = profile.totalCustomers >= customersNeededForNext && profile.reputationStars < 3.0;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      decoration: BoxDecoration(
        color: const Color(0xFF1F2124).withOpacity(0.95),
        border: const Border(bottom: BorderSide(color: Colors.white12, width: 2)),
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // --- NEW: Map Button Row ---
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.amber, width: 2),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  ),
                  icon: const Icon(Icons.map, color: Colors.amber, size: 16),
                  label: const Text("WORLD MAP", style: TextStyle(color: Colors.amber, fontWeight: FontWeight.bold, fontSize: 12)),
                  onPressed: () {
                    // Open the map in full screen
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const MapSelectionOverlay()),
                    );
                  },
                ),
                Text(
                  "District: ${profile.currentDistrict.toUpperCase()}",
                  style: const TextStyle(color: Colors.white54, fontSize: 10, letterSpacing: 1),
                )
              ],
            ),
            const SizedBox(height: 12),
            // --- TOP ROW: Player Level & Progress Bar ---
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: Colors.amber,
                  radius: 14,
                  child: Text("${profile.level}", style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 14)),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // UI Warning if stuck on reputation!
                      Text(
                          stuckOnReputation
                              ? "Need 3.0+ Stars to Level Up!"
                              : "Next Level: ${profile.totalCustomers} / $customersNeededForNext Customers",
                          style: TextStyle(
                              color: stuckOnReputation ? Colors.redAccent : Colors.white70,
                              fontSize: 10,
                              fontWeight: stuckOnReputation ? FontWeight.bold : FontWeight.normal
                          )
                      ),
                      const SizedBox(height: 4),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: xpProgress,
                          backgroundColor: Colors.white10,
                          color: stuckOnReputation ? Colors.redAccent : Colors.blueAccent,
                          minHeight: 6,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                // Golden Dinars (Premium Currency)
                Row(
                  children: [
                    const Icon(Icons.monetization_on, color: Colors.yellow, size: 16),
                    const SizedBox(width: 4),
                    Text("${profile.goldenDinar}", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ],
                )
              ],
            ),
            const SizedBox(height: 12),
            const Divider(color: Colors.white12, height: 1),
            const SizedBox(height: 12),

            // --- MIDDLE ROW: Soft Currency & Resources ---
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildStat(Icons.account_balance_wallet, Colors.green, "${profile.balanceIqd.toStringAsFixed(0)} IQD"),
                _buildStat(Icons.local_gas_station, Colors.orange, "${profile.fuelReservesLiters.toStringAsFixed(0)} L"),
                _buildStat(Icons.star, Colors.amber, profile.reputationStars.toStringAsFixed(1)),
              ],
            ),
            const SizedBox(height: 12),

            // --- BOTTOM ROW: The Power Grid Status ---
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildStat(Icons.house, Colors.blueGrey, "${profile.totalCustomers} Houses"),

                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: gridColor.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: gridColor),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.bolt, color: gridColor, size: 18),
                      const SizedBox(width: 4),
                      Text(
                        "${totalProduced.toInt()} / ${totalDemanded.toInt()} Amps",
                        style: TextStyle(color: gridColor, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStat(IconData icon, Color color, String text) {
    return Row(
      children: [
        Icon(icon, color: color, size: 18),
        const SizedBox(width: 4),
        Text(text, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
      ],
    );
  }
}