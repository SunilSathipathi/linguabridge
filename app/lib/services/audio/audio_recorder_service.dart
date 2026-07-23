import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:record/record.dart';

/// Captures microphone audio and streams normalized amplitude updates.
abstract interface class AudioRecorderService {
  /// Returns the current microphone permission state.
  Future<MicrophonePermissionState> currentPermission();

  /// Requests microphone permission and returns the updated state.
  Future<MicrophonePermissionState> requestPermission();

  /// Opens the platform settings page for the app.
  Future<void> openPermissionSettings();

  /// Starts a fresh recording session.
  Future<void> start();

  /// Stops the active recording and returns the recorded file path.
  Future<String?> stop();

  /// Cancels the active recording and discards captured data.
  Future<void> cancel();

  /// Deletes a recorded file by absolute path.
  Future<void> delete(String path);

  /// Emits normalized amplitude values in the range [0, 1].
  Stream<double> get amplitudeStream;
}

enum MicrophonePermissionState { granted, denied, permanentlyDenied }

final audioRecorderServiceProvider = Provider<AudioRecorderService>((Ref ref) {
  final RecordAudioRecorderService service = RecordAudioRecorderService(
    AudioRecorder(),
  );
  ref.onDispose(service.dispose);
  return service;
});

final class RecordAudioRecorderService implements AudioRecorderService {
  RecordAudioRecorderService(this._recorder);

  final AudioRecorder _recorder;

  Stream<double>? _amplitudeCache;

  @override
  Future<MicrophonePermissionState> currentPermission() async {
    return _toPermissionState(await Permission.microphone.status);
  }

  @override
  Future<MicrophonePermissionState> requestPermission() async {
    return _toPermissionState(await Permission.microphone.request());
  }

  @override
  Future<void> openPermissionSettings() {
    return openAppSettings();
  }

  @override
  Future<void> start() {
    return _recorder.start(
      const RecordConfig(),
      path:
          '${Directory.systemTemp.path}/linguabridge_${DateTime.now().microsecondsSinceEpoch}.m4a',
    );
  }

  @override
  Future<String?> stop() {
    return _recorder.stop();
  }

  @override
  Future<void> cancel() {
    return _recorder.cancel();
  }

  @override
  Future<void> delete(String path) async {
    final File file = File(path);
    if (await file.exists()) {
      await file.delete();
    }
  }

  @override
  Stream<double> get amplitudeStream {
    _amplitudeCache ??= _recorder
        .onAmplitudeChanged(const Duration(milliseconds: 120))
        .map((Amplitude amplitude) {
          final double current = amplitude.current;
          if (current >= 0) {
            return 1.0;
          }
          if (current <= -60) {
            return 0.0;
          }
          return ((current + 60) / 60).clamp(0.0, 1.0).toDouble();
        })
        .asBroadcastStream();

    return _amplitudeCache!;
  }

  void dispose() {
    unawaited(_recorder.dispose());
  }

  MicrophonePermissionState _toPermissionState(PermissionStatus status) {
    if (status == PermissionStatus.granted ||
        status == PermissionStatus.limited) {
      return MicrophonePermissionState.granted;
    }
    if (status == PermissionStatus.permanentlyDenied ||
        status == PermissionStatus.restricted) {
      return MicrophonePermissionState.permanentlyDenied;
    }
    return MicrophonePermissionState.denied;
  }
}
