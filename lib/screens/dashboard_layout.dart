// File name: lib/screens/dashboard_layout.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../state/game_economy_provider.dart';
import 'map_selection_overlay.dart';
import 'settings_overlay.dart';

class RealtimeDashboardHud extends ConsumerWidget {
  const RealtimeDashboardHud({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gameState = ref.watch(gameEconomyProvider);
    final profile = gameState.profile;

    double totalProduced = gameState.generators
        .where((g) => g.isRunning)
        .fold(0.0, (sum, g) => sum + g.capacityAmps);

    // Day vs Night calculation modifier for display output accuracy
    bool isNight = gameState.inGameHour >= 18 || gameState.inGameHour < 6;
    double demandPerCustomer = isNight ? 10.0 : 5.0;
    double totalDemanded = (profile.totalCustomers * demandPerCustomer) + (gameState.hasActiveWasta ? 25.0 : 0.0);

    Color gridColor = totalProduced >= totalDemanded ? Colors.greenAccent : Colors.redAccent;

    final int customersNeededForNext = ref.read(gameEconomyProvider.notifier).getCustomersNeededForNextLevel(profile.level);
    final int baseCustomersForCurrentLevel = profile.level == 1 ? 0 : ref.read(gameEconomyProvider.notifier).getCustomersNeededForNextLevel(profile.level - 1);

    final int currentLevelProgress = profile.totalCustomers - baseCustomersForCurrentLevel;
    final int requiredForNextLevel = customersNeededForNext - baseCustomersForCurrentLevel;

    final double xpProgress = (currentLevelProgress / requiredForNextLevel).clamp(0.0, 1.0);
    final bool stuckOnReputation = profile.totalCustomers >= customersNeededForNext && profile.reputationStars < 3.0;

    final String padHour = gameState.inGameHour.toString().padLeft(2, '0');
    final String padMin = gameState.inGameMinute.toString().padLeft(2, '0');

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
      decoration: BoxDecoration(
        color: const Color(0xFF1F2124).withOpacity(0.95),
        border: const Border(bottom: BorderSide(color: Colors.white12, width: 1)),
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // --- TOP NAVBAR ROW WITH CLOCK ---
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.amber, width: 1),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 0),
                    minimumSize: const Size(0, 26),
                  ),
                  icon: const Icon(Icons.map, color: Colors.amber, size: 14),
                  label: const Text("MAP", style: TextStyle(color: Colors.amber, fontWeight: FontWeight.bold, fontSize: 11)),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const MapSelectionOverlay()),
                    );
                  },
                ),

                // In-Game Time Tracker Badge Display
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: isNight ? Colors.indigo[900] : Colors.orange[800],
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Row(
                    children: [
                      Icon(isNight ? Icons.nightlight_round : Icons.wb_sunny, color: Colors.white, size: 12),
                      const SizedBox(width: 4),
                      Text(
                        "$padHour:$padMin ${isNight ? '(PEAK LOAD)' : '(DAY)'}",
                        style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),

                IconButton(
                  icon: const Icon(Icons.settings, color: Colors.white70, size: 20),
                  constraints: const BoxConstraints(),
                  padding: EdgeInsets.zero,
                  onPressed: () => showSettingsDialog(context, ref),
                )
              ],
            ),
            const SizedBox(height: 8),

            // --- WASTA VIP ALERT NOTIFICATION FLOATER ---
            if (gameState.hasActiveWasta) ...[
              Container(
                // FIX: Used EdgeInsets.only(bottom: 8) instead of the invalid bottom() constructor
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.red[900]!.withOpacity(0.9),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.redAccent, width: 1),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.warning_amber_rounded, color: Colors.yellow, size: 16),
                        SizedBox(width: 6),
                        Text(
                          "WASTA VIP CONNECTED (+25A Load / 0 IQD)",
                          style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black87,
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        minimumSize: const Size(0, 24),
                      ),
                      onPressed: () => ref.read(gameEconomyProvider.notifier).cutWastaCable(),
                      child: const Text("CUT CABLE (-1 Star)", style: TextStyle(color: Colors.redAccent, fontSize: 10, fontWeight: FontWeight.bold)),
                    )
                  ],
                ),
              ),
            ],

            // --- PRESTIGE CABLES MULTIPLIER SHOWCASE ---
            if (gameState.prestigeLevel > 0) ...[
              Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 6.0, left: 2.0),
                  child: Text(
                    "Golden Copper Cables: ${gameState.prestigeLevel} (+${gameState.prestigeLevel * 25}% Cash Multiplier)",
                    style: const TextStyle(color: Colors.tealAccent, fontSize: 10, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],

            // --- PROGRESS ROW ---
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: Colors.amber,
                  radius: 12,
                  child: Text("${profile.level}", style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 12)),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                          stuckOnReputation
                              ? "Need 3.0+ Stars to Level Up!"
                              : "Lvl ${profile.level + 1}: ${profile.totalCustomers} / $customersNeededForNext",
                          style: TextStyle(
                              color: stuckOnReputation ? Colors.redAccent : Colors.white70,
                              fontSize: 9,
                              fontWeight: FontWeight.bold
                          )
                      ),
                      const SizedBox(height: 4),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: xpProgress,
                          backgroundColor: Colors.white10,
                          color: stuckOnReputation ? Colors.redAccent : Colors.blueAccent,
                          minHeight: 4,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Row(
                  children: [
                    const Icon(Icons.monetization_on, color: Colors.yellow, size: 14),
                    const SizedBox(width: 4),
                    Text("${profile.goldenDinar}", style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                  ],
                )
              ],
            ),
            const SizedBox(height: 8),
            const Divider(color: Colors.white12, height: 1),
            const SizedBox(height: 8),

            // --- STATS ROW ---
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildStat(Icons.account_balance_wallet, Colors.green, "${profile.balanceIqd.toStringAsFixed(0)} IQD"),
                _buildStat(Icons.local_gas_station, Colors.orange, "${profile.fuelReservesLiters.toStringAsFixed(0)} L"),
                _buildStat(Icons.star, Colors.amber, profile.reputationStars.toStringAsFixed(1)),
              ],
            ),
            const SizedBox(height: 8),

            // --- POWER GRID CAPACITY HUD DISPLAY ---
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildStat(Icons.house, Colors.blueGrey, "${profile.totalCustomers} Houses"),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: gridColor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: gridColor, width: 0.5),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.bolt, color: gridColor, size: 14),
                      const SizedBox(width: 4),
                      Text(
                        "${totalProduced.toInt()} / ${totalDemanded.toInt()}A",
                        style: TextStyle(color: gridColor, fontSize: 11, fontWeight: FontWeight.bold),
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
        Icon(icon, color: color, size: 14),
        const SizedBox(width: 4),
        Text(text, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11)),
      ],
    );
  }
}