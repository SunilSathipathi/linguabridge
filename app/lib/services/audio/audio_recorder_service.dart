/// TODO(W2-M3): Implement microphone capture and amplitude streaming.
abstract interface class AudioRecorderService {
  Future<void> start();

  Future<void> stop();
}
