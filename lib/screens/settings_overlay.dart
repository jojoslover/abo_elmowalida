// File name: lib/screens/settings_overlay.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../state/game_economy_provider.dart';
import '../state/audio_provider.dart';

void showSettingsDialog(BuildContext parentContext, WidgetRef ref) {
  showDialog(
    context: parentContext,
    builder: (context) {
      final stateData = ref.watch(gameEconomyProvider);
      final isPrestigeAvailable = stateData.profile.level >= 5;

      return Dialog(
        backgroundColor: const Color(0xFF1F2124),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Colors.white12, width: 2),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.settings, color: Colors.white, size: 24),
                  SizedBox(width: 8),
                  Text("GAME SETTINGS", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(height: 20),

              // Audio Toggle Mute
              Consumer(builder: (context, ref, child) {
                final isMuted = ref.watch(audioProvider).isMuted;
                return ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                  tileColor: Colors.black26,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  leading: Icon(isMuted ? Icons.volume_off : Icons.volume_up, color: isMuted ? Colors.redAccent : Colors.greenAccent, size: 20),
                  title: const Text("Game Audio", style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
                  trailing: Switch(
                    value: !isMuted,
                    activeColor: Colors.greenAccent,
                    onChanged: (val) {
                      ref.read(audioProvider.notifier).toggleMute();
                    },
                  ),
                );
              }),
              const SizedBox(height: 10),

              // Manual Cloud Save
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                tileColor: Colors.black26,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                leading: const Icon(Icons.cloud_upload, color: Colors.blueAccent, size: 20),
                title: const Text("Force Cloud Sync", style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
                trailing: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blueAccent,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    minimumSize: const Size(0, 32),
                  ),
                  onPressed: () {
                    ref.read(audioProvider.notifier).playCash();
                    ref.read(gameEconomyProvider.notifier).manualSave();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Empire saved successfully to Firebase!'), backgroundColor: Colors.green),
                    );
                    Navigator.pop(context);
                  },
                  child: const Text("SAVE", style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(height: 10),

              // PRESTIGE SYSTEM OVERLAY TRIGGER PANEL
              if (isPrestigeAvailable) ...[
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                  tileColor: Colors.tealAccent.withOpacity(0.1),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: const BorderSide(color: Colors.tealAccent, width: 1),
                  ),
                  leading: const Icon(Icons.cable_outlined, color: Colors.tealAccent, size: 20),
                  title: const Text("Prestige Empire", style: TextStyle(color: Colors.tealAccent, fontSize: 13, fontWeight: FontWeight.bold)),
                  subtitle: const Text("Gain Golden Copper Cable (+25% Earnings)", style: TextStyle(color: Colors.white60, fontSize: 9)),
                  trailing: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.teal,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      minimumSize: const Size(0, 32),
                    ),
                    onPressed: () {
                      ref.read(gameEconomyProvider.notifier).prestigeReset();
                      Navigator.pop(context);
                      ScaffoldMessenger.of(parentContext).showSnackBar(
                        const SnackBar(content: Text('Empire sold! Golden Copper Cable unlocked.'), backgroundColor: Colors.teal),
                      );
                    },
                    child: const Text("REBIRTH", style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(height: 10),
              ],

              // Hard Reset / Wipe Data
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                tileColor: Colors.redAccent.withOpacity(0.1),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: const BorderSide(color: Colors.redAccent, width: 1),
                ),
                leading: const Icon(Icons.delete_forever, color: Colors.redAccent, size: 20),
                title: const Text("Wipe Empire", style: TextStyle(color: Colors.redAccent, fontSize: 14, fontWeight: FontWeight.bold)),
                trailing: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.redAccent,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    minimumSize: const Size(0, 32),
                  ),
                  onPressed: () => _showResetConfirmation(context, ref),
                  child: const Text("RESET", style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(height: 24),

              // Close Button
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.white54),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                  onPressed: () => Navigator.pop(context),
                  child: const Text("CLOSE", style: TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.bold)),
                ),
              )
            ],
          ),
        ),
      );
    },
  );
}

void _showResetConfirmation(BuildContext parentContext, WidgetRef ref) {
  showDialog(
    context: parentContext,
    builder: (context) {
      return AlertDialog(
        backgroundColor: const Color(0xFF2A1010),
        title: const Text("WARNING", style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
        content: const Text(
          "Are you absolutely sure you want to fire your staff, scrap your generators, and wipe your bank account? This action cannot be undone.",
          style: TextStyle(color: Colors.white70, fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("CANCEL", style: TextStyle(color: Colors.white)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () {
              ref.read(gameEconomyProvider.notifier).hardReset();
              ref.read(audioProvider.notifier).playError();
              Navigator.pop(context);
              Navigator.pop(parentContext);

              ScaffoldMessenger.of(parentContext).showSnackBar(
                const SnackBar(content: Text('Empire wiped. Starting fresh.'), backgroundColor: Colors.redAccent),
              );
            },
            child: const Text("WIPE EVERYTHING", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      );
    },
  );
}