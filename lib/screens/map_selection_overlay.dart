// File name: lib/screens/map_selection_overlay.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../state/game_economy_provider.dart';

// --- GEOGRAPHICALLY ACCURATE TIGRIS RIVER PAINTER ---
class TigrisRiverPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF1E426D).withOpacity(0.7) // Authentic deep river blue
      ..style = PaintingStyle.stroke
      ..strokeWidth = 35.0
      ..strokeCap = StrokeCap.round;

    final path = Path();

    // Mimicking the real snake-like path of the Tigris through Baghdad
    path.moveTo(size.width * 0.4, 0); // Enters from North (Kadhimiya/Adhamiya area)
    path.quadraticBezierTo(size.width * 0.35, size.height * 0.2, size.width * 0.5, size.height * 0.35);

    // The famous sharp Karrada horseshoe loop curving deep east and wrapping back west
    path.cubicTo(
        size.width * 0.85, size.height * 0.45, // Curves deep into Rusafa
        size.width * 0.25, size.height * 0.65, // Loops tightly back west near Jadriya
        size.width * 0.6, size.height * 0.75   // Headed down towards Dora
    );

    path.quadraticBezierTo(size.width * 0.7, size.height * 0.9, size.width * 0.55, size.height);

    canvas.drawPath(path, paint);

    // Tactical Radar Grid lines
    final gridPaint = Paint()
      ..color = Colors.white.withOpacity(0.04)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    for (double i = 0; i < size.width; i += 80) {
      canvas.drawLine(Offset(i, 0), Offset(i, size.height), gridPaint);
    }
    for (double i = 0; i < size.height; i += 80) {
      canvas.drawLine(Offset(0, i), Offset(size.width, i), gridPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// --- THE VISUAL MAP OVERLAY ---
class MapSelectionOverlay extends ConsumerStatefulWidget {
  const MapSelectionOverlay({super.key});

  @override
  ConsumerState<MapSelectionOverlay> createState() => _MapSelectionOverlayState();
}

class _MapSelectionOverlayState extends ConsumerState<MapSelectionOverlay> {
  String? _selectedDistrictId;

  // Real-world coordinates relative to our 1000x1000 map field
  final List<Map<String, dynamic>> _districts = [
    {
      "id": "bayaa",
      "name": "Al-Bayaa",
      "description": "A bustling working-class neighborhood. Standard income, standard rules.",
      "cost": 0.0,
      "multiplier": "1x IQD",
      "demand": "Normal Load",
      "icon": Icons.home_work,
      "dx": 210.0, // Geographically south-west in Karkh
      "dy": 680.0,
    },
    {
      "id": "mansour",
      "name": "Al-Mansour",
      "description": "The elite VIP district. Massive payouts, but zero tolerance. Customers leave instantly if power drops!",
      "cost": 25000000.0,
      "multiplier": "3x IQD",
      "demand": "+50% Load",
      "icon": Icons.account_balance,
      "dx": 180.0, // Geographically upper-west in Karkh
      "dy": 320.0,
    },
    {
      "id": "karrada",
      "name": "Karrada",
      "description": "A wealthy commercial hub. High income, nestled tightly inside the famous Tigris river loop.",
      "cost": 5000000.0,
      "multiplier": "2x IQD",
      "demand": "+20% Load",
      "icon": Icons.store,
      "dx": 560.0, // Perfectly placed inside the Rusafa peninsula curve
      "dy": 510.0,
    }
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final profile = ref.read(gameEconomyProvider).profile;
      setState(() {
        _selectedDistrictId = profile.currentDistrict;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final gameState = ref.watch(gameEconomyProvider);
    final profile = gameState.profile;

    final selectedDistrict = _selectedDistrictId != null
        ? _districts.firstWhere((d) => d["id"] == _selectedDistrictId)
        : null;

    return Scaffold(
      backgroundColor: const Color(0xFF111315),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1F2124),
        title: const Text("BAGHDAD EMPIRE MAP", style: TextStyle(color: Colors.amber, fontWeight: FontWeight.bold, fontSize: 16)),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1.0),
          child: Container(color: Colors.white12, height: 1.0),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: Center(
              child: Text(
                "${profile.balanceIqd.toStringAsFixed(0)} IQD",
                style: const TextStyle(color: Colors.greenAccent, fontSize: 14, fontWeight: FontWeight.bold),
              ),
            ),
          )
        ],
      ),
      body: SafeArea(
        child: Stack(
          children: [
            InteractiveViewer(
              constrained: false,
              boundaryMargin: const EdgeInsets.all(150),
              minScale: 0.6,
              maxScale: 1.8,
              child: SizedBox(
                width: 1000,
                height: 1000,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: CustomPaint(
                        painter: TigrisRiverPainter(),
                      ),
                    ),
                    ..._districts.map((d) {
                      final String id = d["id"];
                      final bool isUnlocked = profile.unlockedDistricts.contains(id);
                      final bool isCurrent = profile.currentDistrict == id;
                      final bool isSelected = _selectedDistrictId == id;

                      Color pinColor = Colors.grey;
                      if (isCurrent) {
                        pinColor = Colors.amber;
                      } else if (isUnlocked) {
                        pinColor = Colors.greenAccent;
                      } else {
                        pinColor = Colors.redAccent;
                      }

                      return Positioned(
                        left: d["dx"],
                        top: d["dy"],
                        child: GestureDetector(
                          onTap: () {
                            setState(() {
                              _selectedDistrictId = id;
                            });
                          },
                          child: AnimatedScale(
                            scale: isSelected ? 1.25 : 1.0,
                            duration: const Duration(milliseconds: 150),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  isCurrent ? Icons.star : Icons.location_on,
                                  color: pinColor,
                                  size: 44,
                                  shadows: const [
                                    Shadow(color: Colors.black87, blurRadius: 8, offset: Offset(0, 4))
                                  ],
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF1A1C1E),
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(color: isSelected ? pinColor : Colors.white12, width: 1),
                                  ),
                                  child: Text(
                                    d["name"],
                                    style: TextStyle(
                                      color: isUnlocked ? Colors.white : Colors.white60,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 11,
                                    ),
                                  ),
                                )
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),
            if (selectedDistrict != null)
              Align(
                alignment: Alignment.bottomCenter,
                child: Container(
                  margin: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                      color: const Color(0xFF1F2124),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.white12, width: 1),
                      boxShadow: const [
                        BoxShadow(color: Colors.black87, blurRadius: 15, offset: Offset(0, 8))
                      ]
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(18.0),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(selectedDistrict["icon"], color: Colors.amber, size: 28),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    selectedDistrict["name"],
                                    style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                                  ),
                                  Text(
                                    "Multiplier: ${selectedDistrict['multiplier']} | Demand: ${selectedDistrict['demand']}",
                                    style: const TextStyle(color: Colors.greenAccent, fontSize: 11, fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          selectedDistrict["description"],
                          style: const TextStyle(color: Colors.white70, fontSize: 12, height: 1.3),
                        ),
                        const SizedBox(height: 16),
                        _buildBottomAction(
                          ref: ref,
                          id: selectedDistrict["id"],
                          isUnlocked: profile.unlockedDistricts.contains(selectedDistrict["id"]),
                          isCurrent: profile.currentDistrict == selectedDistrict["id"],
                          cost: (selectedDistrict["cost"] as num).toDouble(),
                          balance: profile.balanceIqd,
                        )
                      ],
                    ),
                  ),
                ),
              )
          ],
        ),
      ),
    );
  }

  Widget _buildBottomAction({
    required WidgetRef ref,
    required String id,
    required bool isUnlocked,
    required bool isCurrent,
    required double cost,
    required double balance,
  }) {
    if (isCurrent) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: Colors.amber.withOpacity(0.15),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.amber, width: 1),
        ),
        child: const Center(
          child: Text("CURRENTLY MANAGING", style: TextStyle(color: Colors.amber, fontWeight: FontWeight.bold, fontSize: 13)),
        ),
      );
    }

    if (isUnlocked) {
      return SizedBox(
        width: double.infinity,
        child: ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blueAccent,
            padding: const EdgeInsets.symmetric(vertical: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          onPressed: () {
            ref.read(gameEconomyProvider.notifier).travelToDistrict(id);
            Navigator.pop(context);
          },
          icon: const Icon(Icons.flight_takeoff, color: Colors.white, size: 18),
          label: const Text("TRAVEL TO DISTRICT", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
        ),
      );
    }

    final bool canAfford = balance >= cost;

    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: canAfford ? Colors.green : Colors.redAccent.withOpacity(0.4),
          padding: const EdgeInsets.symmetric(vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        onPressed: canAfford
            ? () {
          ref.read(gameEconomyProvider.notifier).unlockDistrict(id, cost);
          setState(() {});
        }
            : null,
        icon: Icon(canAfford ? Icons.lock_open : Icons.lock, color: Colors.white, size: 18),
        label: Text(
          canAfford ? "UNLOCK FOR ${(cost / 1000000).toStringAsFixed(1)}M IQD" : "NOT ENOUGH FUNDS (${(cost / 1000000).toStringAsFixed(1)}M)",
          style: TextStyle(color: canAfford ? Colors.white : Colors.white54, fontWeight: FontWeight.bold, fontSize: 13),
        ),
      ),
    );
  }
}