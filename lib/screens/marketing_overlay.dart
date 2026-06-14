// File name: lib/screens/marketing_overlay.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../state/game_economy_provider.dart';

class MarketingOverlay extends ConsumerWidget {
  const MarketingOverlay({super.key});

  void _openMarketingMenu(BuildContext context, WidgetRef ref) {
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
                  "Neighborhood Marketing",
                  style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ),
              _buildCampaignItem(
                context: context,
                ref: ref,
                campaignName: "Facebook Promo (بروكسي الفيس)",
                cost: 8000,
                duration: 30,
                chance: 0.15, // 15% chance to hook up a customer every single second
                description: "Post flyer deals in the local neighborhood group channels.",
                icon: Icons.phone_android,
              ),
              _buildCampaignItem(
                context: context,
                ref: ref,
                campaignName: "Loudspeaker Truck (مكبرة صوت بالمحلة)",
                cost: 25000,
                duration: 45,
                chance: 0.35, // 35% chance per second
                description: "Hire a small truck to drive around calling out stable Amp deals.",
                icon: Icons.volume_up,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCampaignItem({
    required BuildContext context,
    required WidgetRef ref,
    required String campaignName,
    required double cost,
    required int duration,
    required double chance,
    required String description,
    required IconData icon,
  }) {
    final gameState = ref.watch(gameEconomyProvider);
    final balance = gameState.profile.balanceIqd;
    final isCampaignActive = gameState.campaignTimeRemaining > 0;

    final canAfford = balance >= cost && !isCampaignActive;

    return ListTile(
      leading: Icon(icon, color: Colors.amber, size: 32),
      title: Text(campaignName, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      subtitle: Text("$description\nRuns for: $duration Secs",
          style: TextStyle(color: Colors.grey[400], fontSize: 12)),
      trailing: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: canAfford ? Colors.amber : Colors.grey[800],
        ),
        onPressed: canAfford
            ? () {
          ref.read(gameEconomyProvider.notifier).startMarketingCampaign(
            campaignName,
            cost,
            duration,
            chance,
          );
          Navigator.pop(context);
        }
            : null,
        child: Text("${cost.toInt()} IQD", style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gameState = ref.watch(gameEconomyProvider);
    final isRunning = gameState.campaignTimeRemaining > 0;

    return Positioned(
      bottom: 30,
      left: 20, // Placed on the bottom left to balance the Shop button on the bottom right
      child: FloatingActionButton.extended(
        backgroundColor: isRunning ? Colors.green : Colors.blueGrey,
        onPressed: () => _openMarketingMenu(context, ref),
        icon: Icon(isRunning ? Icons.campaign : Icons.add_alert, color: Colors.white),
        label: Text(
          isRunning ? "PROMO: ${gameState.campaignTimeRemaining}s" : "MARKETING",
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}