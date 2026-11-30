import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart' show sha1;
import 'package:path_provider/path_provider.dart';

/// On-disk cache of synthesized clips (Sarvam / Bhashini results), so a word
/// fetched once plays instantly — and offline — forever after.
///
/// Layout: `<root>/<locale>/<sha1(locale|voice|text)>.wav`, where `voice`
/// identifies the engine + model + speaker (see [RemoteVoice]). Grouping by
/// locale lets [hasAnyFor] answer "is there cached audio for this language?"
/// cheaply.
class AudioDiskCache {
  AudioDiskCache({Future<Directory> Function()? root}) : _root = root ?? _defaultRoot;

  final Future<Directory> Function() _root;
  Directory? _dir;

  static Future<Directory> _defaultRoot() async =>
      Directory('${(await getApplicationSupportDirectory()).path}${Platform.pathSeparator}tts_cache');

  /// Stable key: a hash of text + language + voice (engine/model/speaker).
  static String keyFor({required String text, required String locale, required String voice}) =>
      sha1.convert(utf8.encode('$locale|$voice|${text.trim()}')).toString();

  Future<Directory> get _base async => _dir ??= await _root();

  Future<File> fileFor(String locale, String key) async {
    final base = await _base;
    return File('${base.path}${Platform.pathSeparator}${_safeLocale(locale)}${Platform.pathSeparator}$key.wav');
  }

  /// The cached clip, or null on a miss (or an empty / unreadable file).
  Future<File?> lookup(String locale, String key) async {
    try {
      final f = await fileFor(locale, key);
      if (await f.exists() && await f.length() > 0) return f;
    } catch (_) {}
    return null;
  }

  /// Writes atomically (temp file + rename) so a crash never leaves a
  /// half-written clip that would later "hit".
  Future<File> write(String locale, String key, List<int> bytes) async {
    final f = await fileFor(locale, key);
    await f.parent.create(recursive: true);
    final tmp = File('${f.path}.part');
    await tmp.writeAsBytes(bytes, flush: true);
    return tmp.rename(f.path);
  }

  Future<bool> hasAnyFor(String locale) async {
    try {
      final dir = Directory('${(await _base).path}${Platform.pathSeparator}${_safeLocale(locale)}');
      if (!await dir.exists()) return false;
      return await dir.list().any((e) => e is File && e.path.endsWith('.wav'));
    } catch (_) {
      return false;
    }
  }

  Future<int> sizeBytes() async {
    final base = await _base;
    if (!await base.exists()) return 0;
    var total = 0;
    await for (final e in base.list(recursive: true)) {
      if (e is File) total += await e.length();
    }
    return total;
  }

  Future<void> clear() async {
    final base = await _base;
    if (await base.exists()) await base.delete(recursive: true);
  }

  static String _safeLocale(String locale) => locale.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');
}

/// Identifies one remote voice for cache keys: engine + model + speaker.
abstract interface class RemoteVoice {
  /// e.g. `sarvam/bulbul:v2/anushka`.
  String get voiceId;
}
