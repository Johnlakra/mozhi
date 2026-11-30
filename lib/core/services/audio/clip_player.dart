import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';

/// Plays a clip (bundled asset or cached file). Abstracted so engines can be
/// unit-tested without the just_audio platform plugin.
abstract class ClipPlayer {
  /// Loads and starts playback. Completes once playback has *started* (not
  /// finished), so the resolver's timeout never cuts a long clip short.
  Future<void> playAsset(String asset, {double speed = 1.0});
  Future<void> playFile(String path, {double speed = 1.0});
  Future<void> stop();
  Future<void> dispose();
}

/// just_audio-backed player. The native player is created lazily on first
/// use, so nothing touches the platform while voice is off.
class JustAudioClipPlayer implements ClipPlayer {
  AudioPlayer? _player;
  AudioPlayer get _p => _player ??= AudioPlayer();

  @override
  Future<void> playAsset(String asset, {double speed = 1.0}) async {
    await _p.setAsset(asset);
    await _start(speed);
  }

  @override
  Future<void> playFile(String path, {double speed = 1.0}) async {
    await _p.setFilePath(path);
    await _start(speed);
  }

  Future<void> _start(double speed) async {
    await _p.setSpeed(speed);
    // play() completes when playback ends; don't await it.
    unawaited(_p.play().catchError((Object e) => debugPrint('[audio] playback error: $e')));
  }

  @override
  Future<void> stop() async => _player?.stop();

  @override
  Future<void> dispose() async {
    await _player?.dispose();
    _player = null;
  }
}
