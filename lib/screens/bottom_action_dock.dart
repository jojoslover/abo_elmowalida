// File name: lib/screens/bottom_action_dock.dart

import 'package:flutter/material.dart';

// Import your 5 menu overlays
import 'marketing_overlay.dart';
import 'fuel_market_overlay.dart';
import 'shop_overlay.dart';
import 'employee_overlay.dart';
import 'upgrades_overlay.dart';

class BottomActionDock extends StatelessWidget {
  const BottomActionDock({super.key});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      bottom: 24, // Sits nicely above the phone's bottom swipe bar
      left: 16,
      right: 16,
      child: SafeArea(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
          decoration: BoxDecoration(
              color: const Color(0xFF1F2124).withOpacity(0.95), // Sleek dark glass
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Colors.white12, width: 1),
              boxShadow: const [
                BoxShadow(color: Colors.black54, blurRadius: 15, offset: Offset(0, 5)),
              ]
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              // The 5 menu widgets render as tiny buttons here
              MarketingOverlay(),
              FuelMarketOverlay(),
              ShopOverlay(),
              EmployeeOverlay(),
              UpgradesOverlay(),
            ],
          ),
        ),
      ),
    );
  }
}

// --- The Reusable Small Dock Button ---
class DockButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const DockButton({
    super.key,
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        splashColor: color.withOpacity(0.2),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min, // Wrap content tightly
            children: [
              Icon(icon, color: color, size: 22), // Small icon
              const SizedBox(height: 4),
              Text(
                label,
                style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}