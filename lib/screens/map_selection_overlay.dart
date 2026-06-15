// File name: lib/screens/map_selection_overlay.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../state/game_economy_provider.dart';
import '../state/audio_provider.dart';

class MapSelectionOverlay extends ConsumerWidget {
  const MapSelectionOverlay({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(gameEconomyProvider).profile;

    return Scaffold(
      backgroundColor: const Color(0xFF1F2124),
      body: Stack(
        children: [
          // 1. The Map Background (For now, a blueprint grid pattern. You can replace this with an Image.asset later!)
          Positioned.fill(
            child: Opacity(
              opacity: 0.1,
              child: CustomPaint(painter: GridPainter()),
            ),
          ),

          // 2. Map Title
          const Positioned(
            top: 60,
            left: 0,
            right: 0,
            child: Center(
              child: Text(
                "BAGHDAD GRID",
                style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold, letterSpacing: 4),
              ),
            ),
          ),

          // 3. District Pins (Hardcoded positions to look like a geographic map)
          _buildMapPin(
            context: context,
            ref: ref,
            id: 'bayaa',
            name: "Al-Bayaa",
            reqLevel: 1,
            unlockCost: 0,
            top: 400,
            left: 50,
            profile: profile,
          ),
          _buildMapPin(
            context: context,
            ref: ref,
            id: 'karrada',
            name: "Karrada",
            reqLevel: 3,
            unlockCost: 250000,
            top: 300,
            left: 150,
            profile: profile,
          ),
          _buildMapPin(
            context: context,
            ref: ref,
            id: 'mansour',
            name: "Al-Mansour",
            reqLevel: 6,
            unlockCost: 1000000,
            top: 180,
            left: 80,
            profile: profile,
          ),
          _buildMapPin(
            context: context,
            ref: ref,
            id: 'sadr_city',
            name: "Sadr City",
            reqLevel: 10,
            unlockCost: 2500000,
            top: 250,
            left: 280,
            profile: profile,
          ),

          // 4. Close Map Button
          Positioned(
            bottom: 40,
            left: 0,
            right: 0,
            child: Center(
              child: FloatingActionButton.extended(
                backgroundColor: Colors.white24,
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close, color: Colors.white),
                label: const Text("RETURN TO NEIGHBORHOOD", style: TextStyle(color: Colors.white)),
              ),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildMapPin({
    required BuildContext context,
    required WidgetRef ref,
    required String id,
    required String name,
    required int reqLevel,
    required double unlockCost,
    required double top,
    required double left,
    required dynamic profile, // Pass profile down
  }) {
    final isUnlocked = profile.unlockedDistricts.contains(id);
    final isActive = profile.currentDistrict == id;
    final meetsLevel = profile.level >= reqLevel;

    Color pinColor = isActive ? Colors.greenAccent : (isUnlocked ? Colors.blueAccent : Colors.redAccent);
    IconData pinIcon = isActive ? Icons.bolt : (isUnlocked ? Icons.location_on : Icons.lock);

    return Positioned(
      top: top,
      left: left,
      child: GestureDetector(
        onTap: () {
          if (isActive) return; // Already here

          if (isUnlocked) {
            ref.read(audioProvider.notifier).playCash();
            ref.read(gameEconomyProvider.notifier).travelToDistrict(id);
            Navigator.pop(context); // Close map after traveling
          } else {
            // Show Unlock Dialog
            _showUnlockDialog(context, ref, id, name, reqLevel, unlockCost, meetsLevel, profile.balanceIqd);
          }
        },
        child: Column(
          children: [
            // The Pin Icon
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: pinColor.withOpacity(0.2),
                shape: BoxShape.circle,
                border: Border.all(color: pinColor, width: 2),
                boxShadow: isActive ? [BoxShadow(color: pinColor, blurRadius: 15, spreadRadius: 2)] : [],
              ),
              child: Icon(pinIcon, color: pinColor, size: 32),
            ),
            const SizedBox(height: 8),
            // The Label
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(color: Colors.black87, borderRadius: BorderRadius.circular(4)),
              child: Text(
                name,
                style: TextStyle(color: pinColor, fontWeight: FontWeight.bold, fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showUnlockDialog(BuildContext context, WidgetRef ref, String id, String name, int reqLevel, double cost, bool meetsLevel, double balance) {
    showDialog(
        context: context,
        builder: (context) {
          final canAfford = balance >= cost;
          return AlertDialog(
            backgroundColor: const Color(0xFF1F2124),
            title: Text("Expand to $name?", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Required Level: $reqLevel", style: TextStyle(color: meetsLevel ? Colors.green : Colors.redAccent)),
                const SizedBox(height: 8),
                Text("Permit Cost: ${cost.toInt()} IQD", style: TextStyle(color: canAfford ? Colors.white70 : Colors.redAccent)),
              ],
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text("CANCEL", style: TextStyle(color: Colors.white54))),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: (meetsLevel && canAfford) ? Colors.amber : Colors.grey[800]),
                onPressed: (meetsLevel && canAfford) ? () {
                  ref.read(audioProvider.notifier).playCash();
                  ref.read(gameEconomyProvider.notifier).unlockDistrict(id, cost);
                  Navigator.pop(context);
                  Navigator.pop(context); // Close map too
                } : null,
                child: const Text("BUY PERMIT", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
              )
            ],
          );
        }
    );
  }
}

// A simple blueprint grid painter for the background
class GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.blueAccent
      ..strokeWidth = 1.0;
    for (double i = 0; i < size.width; i += 40) {
      canvas.drawLine(Offset(i, 0), Offset(i, size.height), paint);
    }
    for (double i = 0; i < size.height; i += 40) {
      canvas.drawLine(Offset(0, i), Offset(size.width, i), paint);
    }
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}