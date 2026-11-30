import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// Where downloaded pack files (and the last remote index) are cached, so a
/// downloaded pack can be re-imported fully offline. Two implementations:
/// [DiskPackFiles] (app-support dir) and [MemoryPackFiles] (tests).
abstract interface class PackFiles {
  Future<List<int>?> read(String name);

  /// Atomic: a crash never leaves a half-written file that later "hits".
  Future<void> write(String name, List<int> bytes);
  Future<void> delete(String name);
}

/// `<app support>/packs/<name>`.
class DiskPackFiles implements PackFiles {
  DiskPackFiles({Future<Directory> Function()? root}) : _root = root ?? _defaultRoot;

  final Future<Directory> Function() _root;
  Directory? _dir;

  static Future<Directory> _defaultRoot() async =>
      Directory('${(await getApplicationSupportDirectory()).path}${Platform.pathSeparator}packs');

  Future<File> _file(String name) async {
    if (name.contains('/') || name.contains(r'\') || name.contains('..')) {
      throw ArgumentError.value(name, 'name', 'must be a plain file name');
    }
    final dir = _dir ??= await _root();
    return File('${dir.path}${Platform.pathSeparator}$name');
  }

  @override
  Future<List<int>?> read(String name) async {
    try {
      final f = await _file(name);
      if (await f.exists()) return await f.readAsBytes();
    } catch (_) {}
    return null;
  }

  @override
  Future<void> write(String name, List<int> bytes) async {
    final f = await _file(name);
    await f.parent.create(recursive: true);
    final tmp = File('${f.path}.part');
    await tmp.writeAsBytes(bytes, flush: true);
    await tmp.rename(f.path);
  }

  @override
  Future<void> delete(String name) async {
    try {
      final f = await _file(name);
      if (await f.exists()) await f.delete();
    } catch (_) {}
  }
}

class MemoryPackFiles implements PackFiles {
  final Map<String, List<int>> files = {};
  @override
  Future<List<int>?> read(String name) async => files[name];
  @override
  Future<void> write(String name, List<int> bytes) async => files[name] = List.of(bytes);
  @override
  Future<void> delete(String name) async => files.remove(name);
}
