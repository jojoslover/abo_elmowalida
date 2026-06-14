// File name: lib/screens/fuel_market_overlay.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart'; // NEW: The charting library
import '../state/game_economy_provider.dart';

class FuelMarketOverlay extends ConsumerWidget {
  const FuelMarketOverlay({super.key});

  void _openMarketMenu(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1F2124),
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return const SafeArea(
          child: FuelMarketSheet(),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Positioned(
      bottom: 30,
      left: 0,
      right: 0,
      child: Center(
        child: FloatingActionButton.extended(
          backgroundColor: Colors.redAccent,
          onPressed: () => _openMarketMenu(context, ref),
          icon: const Icon(Icons.show_chart, color: Colors.white),
          label: const Text("FUEL MARKET", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        ),
      ),
    );
  }
}

class FuelMarketSheet extends ConsumerWidget {
  const FuelMarketSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gameState = ref.watch(gameEconomyProvider);
    final profile = gameState.profile;

    final currentPrice = gameState.currentMarketFuelPrice;
    final isTrendingUp = gameState.priceTrend >= 0;
    final availableCapacity = profile.maxFuelCapacity - profile.fuelReservesLiters;

    // Determine the color of the graph based on the trend
    final chartColor = isTrendingUp ? Colors.redAccent : Colors.greenAccent;

    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("Diesel Market", style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
              Text("${currentPrice.toStringAsFixed(0)} IQD",
                  style: TextStyle(color: chartColor, fontSize: 22, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 20),

          // --- NEW: THE FL_CHART VISUALIZATION ---
          Container(
            height: 150, // Fixed height for the chart
            padding: const EdgeInsets.only(right: 16, left: 0, top: 16, bottom: 0),
            decoration: BoxDecoration(
              color: Colors.black26,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white12),
            ),
            child: LineChart(
              LineChartData(
                gridData: const FlGridData(show: false), // Hide background grid
                titlesData: const FlTitlesData(show: false), // Hide axis numbers for a cleaner look
                borderData: FlBorderData(show: false),
                minX: 0,
                maxX: 19, // We track exactly 20 points
                minY: 200, // Hardcoded bounds from our state logic
                maxY: 1200,
                lineBarsData: [
                  LineChartBarData(
                    // Map our List<double> into FlSpot coordinates
                    spots: gameState.priceHistory.asMap().entries.map((e) {
                      return FlSpot(e.key.toDouble(), e.value);
                    }).toList(),
                    isCurved: true,
                    color: chartColor,
                    barWidth: 3,
                    isStrokeCapRound: true,
                    dotData: const FlDotData(show: false), // Hide individual dots
                    belowBarData: BarAreaData(
                      show: true,
                      color: chartColor.withOpacity(0.2), // Glowing effect under the line
                    ),
                  ),
                ],
              ),
            ),
          ),
          // --- END CHART ---

          const SizedBox(height: 24),

          // Storage Info
          LinearProgressIndicator(
            value: profile.fuelReservesLiters / profile.maxFuelCapacity,
            backgroundColor: Colors.white10,
            color: Colors.orange,
            minHeight: 8,
          ),
          const SizedBox(height: 8),
          Text(
            "Available Storage: ${availableCapacity.toStringAsFixed(0)} Liters",
            style: const TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 24),

          // Fast Buying Buttons
          Row(
            children: [
              _buildBuyButton(context, ref, 100, currentPrice, availableCapacity, profile.balanceIqd),
              const SizedBox(width: 12),
              _buildBuyButton(context, ref, 500, currentPrice, availableCapacity, profile.balanceIqd),
              const SizedBox(width: 12),
              _buildMaxBuyButton(context, ref, availableCapacity, currentPrice, profile.balanceIqd),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildBuyButton(BuildContext context, WidgetRef ref, double liters, double price, double capacity, double balance) {
    final cost = liters * price;
    final canAfford = balance >= cost && capacity >= liters;

    return Expanded(
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: canAfford ? Colors.orangeAccent : Colors.grey[800],
          padding: const EdgeInsets.symmetric(vertical: 16),
        ),
        onPressed: canAfford ? () => ref.read(gameEconomyProvider.notifier).purchaseFuel(liters) : null,
        child: Column(
          children: [
            Text("+$liters L", style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 16)),
            Text("${cost.toStringAsFixed(0)} IQD", style: TextStyle(color: Colors.black.withOpacity(0.6), fontSize: 11)),
          ],
        ),
      ),
    );
  }

  Widget _buildMaxBuyButton(BuildContext context, WidgetRef ref, double capacity, double price, double balance) {
    double maxAffordableLiters = balance / price;
    double litersToBuy = maxAffordableLiters > capacity ? capacity : maxAffordableLiters;
    final cost = litersToBuy * price;
    final canBuyAny = litersToBuy > 1;

    return Expanded(
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: canBuyAny ? Colors.amber : Colors.grey[800],
          padding: const EdgeInsets.symmetric(vertical: 16),
        ),
        onPressed: canBuyAny ? () => ref.read(gameEconomyProvider.notifier).purchaseFuel(litersToBuy) : null,
        child: Column(
          children: [
            const Text("FILL TANK", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 16)),
            Text("${cost.toStringAsFixed(0)} IQD", style: TextStyle(color: Colors.black.withOpacity(0.6), fontSize: 11)),
          ],
        ),
      ),
    );
  }
}