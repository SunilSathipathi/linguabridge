/// TODO(W2-M3): Implement TTS playback orchestration.
abstract interface class AudioPlayerService {
  Future<void> play();

  Future<void> stop();
}
