// File name: lib/screens/settings_overlay.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../state/game_economy_provider.dart';
import '../state/audio_provider.dart';

class SettingsOverlay extends ConsumerWidget {
  const SettingsOverlay({super.key});

  void _openSettingsDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          backgroundColor: const Color(0xFF1F2124),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: Colors.white12, width: 2),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.settings, color: Colors.white, size: 28),
                    SizedBox(width: 10),
                    Text("GAME SETTINGS", style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 24),

                // Audio Toggle Mute
                Consumer(builder: (context, ref, child) {
                  final isMuted = ref.watch(audioProvider).isMuted;
                  return ListTile(
                    tileColor: Colors.black26,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    leading: Icon(isMuted ? Icons.volume_off : Icons.volume_up, color: isMuted ? Colors.redAccent : Colors.greenAccent),
                    title: const Text("Game Audio", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    trailing: Switch(
                      value: !isMuted,
                      activeColor: Colors.greenAccent,
                      onChanged: (val) {
                        ref.read(audioProvider.notifier).toggleMute();
                      },
                    ),
                  );
                }),
                const SizedBox(height: 12),

                // Manual Cloud Save
                ListTile(
                  tileColor: Colors.black26,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  leading: const Icon(Icons.cloud_upload, color: Colors.blueAccent),
                  title: const Text("Force Cloud Sync", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  trailing: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.blueAccent),
                    onPressed: () {
                      ref.read(audioProvider.notifier).playCash();
                      ref.read(gameEconomyProvider.notifier).manualSave();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Empire saved successfully to Firebase!'), backgroundColor: Colors.green),
                      );
                      Navigator.pop(context);
                    },
                    child: const Text("SAVE", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(height: 12),

                // Hard Reset / Wipe Data
                ListTile(
                  tileColor: Colors.redAccent.withOpacity(0.1),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: const BorderSide(color: Colors.redAccent, width: 1),
                  ),
                  leading: const Icon(Icons.delete_forever, color: Colors.redAccent),
                  title: const Text("Wipe Empire", style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
                  trailing: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
                    onPressed: () => _showResetConfirmation(context, ref),
                    child: const Text("RESET", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(height: 24),

                // Close Button
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Colors.white54),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    onPressed: () => Navigator.pop(context),
                    child: const Text("CLOSE", style: TextStyle(color: Colors.white70, fontWeight: FontWeight.bold)),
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
          backgroundColor: const Color(0xFF2A1010), // Dark red tint
          title: const Text("WARNING", style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
          content: const Text(
            "Are you absolutely sure you want to fire your staff, scrap your generators, and wipe your bank account? This action cannot be undone.",
            style: TextStyle(color: Colors.white70),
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
                ref.read(audioProvider.notifier).playError(); // Dramatic sound for wiping

                // Close both the confirmation dialog and the settings dialog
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

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Positioned floating gear icon at the top right, just beneath the HUD
    return Positioned(
      top: 130, // Safely below the dashboard HUD
      right: 16,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(30),
          onTap: () => _openSettingsDialog(context, ref),
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFF1F2124).withOpacity(0.9),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white24),
            ),
            child: const Icon(Icons.settings, color: Colors.white70, size: 28),
          ),
        ),
      ),
    );
  }
}