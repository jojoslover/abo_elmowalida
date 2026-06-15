// File name: lib/screens/employee_overlay.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../state/game_economy_provider.dart';
import '../state/audio_provider.dart';

class EmployeeOverlay extends ConsumerWidget {
  const EmployeeOverlay({super.key});

  void _openEmployeeMenu(BuildContext context, WidgetRef ref) {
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
                  "Staff & Automation",
                  style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ),
              _buildStaffItem(
                context: context,
                ref: ref,
                title: "Master Technician",
                description: "Auto-repairs broken generators instantly.\nSalary: 50 IQD/sec",
                icon: Icons.engineering,
                hiringCost: 150000,
                isHired: ref.watch(gameEconomyProvider).profile.hasTechnician,
                onHire: () => ref.read(gameEconomyProvider.notifier).hireTechnician(),
              ),
              _buildStaffItem(
                context: context,
                ref: ref,
                title: "Fuel Delivery Driver",
                description: "Auto-fills tank if low & price < 600 IQD.\nSalary: 50 IQD/sec",
                icon: Icons.local_shipping,
                hiringCost: 200000,
                isHired: ref.watch(gameEconomyProvider).profile.hasFuelDriver,
                onHire: () => ref.read(gameEconomyProvider.notifier).hireFuelDriver(),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStaffItem({
    required BuildContext context,
    required WidgetRef ref,
    required String title,
    required String description,
    required IconData icon,
    required double hiringCost,
    required bool isHired,
    required VoidCallback onHire,
  }) {
    final canAfford = ref.watch(gameEconomyProvider).profile.balanceIqd >= hiringCost;

    return ListTile(
      leading: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: isHired ? Colors.green : Colors.blueGrey,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: Colors.white),
      ),
      title: Text(
        title,
        style: TextStyle(color: isHired ? Colors.greenAccent : Colors.white, fontWeight: FontWeight.bold),
      ),
      subtitle: Text(description, style: const TextStyle(color: Colors.white70, fontSize: 12)),
      trailing: isHired
          ? const Chip(
        label: Text("HIRED", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 10)),
        backgroundColor: Colors.green,
      )
          : ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: canAfford ? Colors.amber : Colors.grey[800],
        ),
        onPressed: canAfford
            ? () {
          ref.read(audioProvider.notifier).playCash();
          onHire();
          Navigator.pop(context);
        }
            : () => ref.read(audioProvider.notifier).playError(),
        child: Text("${hiringCost.toInt()} IQD", style: TextStyle(color: canAfford ? Colors.black : Colors.grey, fontWeight: FontWeight.bold)),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Floating button positioned above the Shop button
    return Positioned(
      bottom: 100,
      right: 20,
      child: FloatingActionButton.extended(
        heroTag: "employee_btn",
        backgroundColor: Colors.teal,
        onPressed: () => _openEmployeeMenu(context, ref),
        icon: const Icon(Icons.people, color: Colors.white),
        label: const Text("STAFF", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }
}