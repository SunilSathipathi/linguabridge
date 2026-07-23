import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';

/// Plays synthesized translation audio and supports interruption.
abstract interface class AudioPlayerService {
  /// Plays a synthesized audio reference until completion.
  Future<void> play(String audioReference);

  /// Stops the active playback, if any.
  Future<void> stop();

  /// Releases native audio resources.
  Future<void> dispose();
}

final audioPlayerServiceProvider = Provider<AudioPlayerService>((Ref ref) {
  final JustAudioPlayerService service = JustAudioPlayerService(AudioPlayer());
  ref.onDispose(() {
    unawaited(service.dispose());
  });
  return service;
});

final class JustAudioPlayerService implements AudioPlayerService {
  JustAudioPlayerService(this._player);

  final AudioPlayer _player;
  String? _tempAudioFilePath;

  @override
  Future<void> play(String audioReference) async {
    await _clearTempAudioFile();

    final String trimmed = audioReference.trim();
    if (trimmed.isEmpty) {
      throw const FormatException('Missing audio reference');
    }

    final Uri? uri = Uri.tryParse(trimmed);
    if (uri != null && (uri.scheme == 'http' || uri.scheme == 'https')) {
      await _player.setUrl(trimmed);
      await _player.play();
      return;
    }

    final List<int>? bytes = _decodeBase64Audio(trimmed);
    if (bytes == null || bytes.isEmpty) {
      throw const FormatException('Unsupported audio reference format');
    }

    final String filePath = await _writeAudioBytesToTempFile(bytes);
    await _player.setFilePath(filePath);
    await _player.play();
  }

  @override
  Future<void> stop() {
    return _player.stop();
  }

  @override
  Future<void> dispose() {
    return Future.wait<void>(<Future<void>>[
      _clearTempAudioFile(),
      _player.dispose(),
    ]);
  }

  List<int>? _decodeBase64Audio(String value) {
    if (value.startsWith('data:')) {
      final int commaIndex = value.indexOf(',');
      if (commaIndex <= 0 || commaIndex == value.length - 1) {
        return null;
      }
      final String encoded = value.substring(commaIndex + 1);
      try {
        return base64Decode(encoded);
      } on FormatException {
        return null;
      }
    }

    try {
      return base64Decode(value);
    } on FormatException {
      return null;
    }
  }

  Future<String> _writeAudioBytesToTempFile(List<int> bytes) async {
    final String path =
        '${Directory.systemTemp.path}/linguabridge_tts_${DateTime.now().microsecondsSinceEpoch}.mp3';
    final File file = File(path);
    await file.writeAsBytes(bytes, flush: true);
    _tempAudioFilePath = file.path;
    return file.path;
  }

  Future<void> _clearTempAudioFile() async {
    final String? path = _tempAudioFilePath;
    if (path == null || path.isEmpty) {
      return;
    }

    _tempAudioFilePath = null;
    final File file = File(path);
    if (await file.exists()) {
      await file.delete();
    }
  }
}
