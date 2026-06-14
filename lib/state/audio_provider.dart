// File name: lib/state/audio_provider.dart

import 'package:flame_audio/flame_audio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AudioState {
  final bool isMuted;
  const AudioState({this.isMuted = false});
}

class AudioNotifier extends StateNotifier<AudioState> {
  AudioNotifier() : super(const AudioState()) {
    _initAudio();
  }

  Future<void> _initAudio() async {
    // Preload sounds into memory so there is zero delay when the player taps a button
    await FlameAudio.audioCache.loadAll([
      'cash.wav',
      'error.wav',
      'engine_start.wav',
      'alert.wav',
    ]);
  }

  void toggleMute() {
    state = AudioState(isMuted: !state.isMuted);
  }

  // --- Sound Effect Triggers ---

  void playCash() {
    if (!state.isMuted) FlameAudio.play('cash.wav', volume: 0.8);
  }

  void playError() {
    if (!state.isMuted) FlameAudio.play('error.wav', volume: 0.5);
  }

  void playEngineStart() {
    if (!state.isMuted) FlameAudio.play('engine_start.wav', volume: 1.0);
  }

  void playAlert() {
    if (!state.isMuted) FlameAudio.play('alert.wav', volume: 0.9);
  }
}

final audioProvider = StateNotifierProvider<AudioNotifier, AudioState>((ref) {
  return AudioNotifier();
});