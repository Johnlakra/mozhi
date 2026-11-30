// /verify-voice-off step 2, as a test: the offline core never imports a
// concrete audio/speech engine or any network client.
//   - lib/data/**                       (models, FSRS, queue, repositories)
//   - lib/features/{home,learn,grow}/** (core screens + providers)
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Imports that would make a core path hard-depend on network, mic or audio.
final _forbidden = <RegExp>[
  RegExp(r"package:dio/"),
  RegExp(r"package:http/"),
  RegExp(r"package:connectivity_plus/"),
  RegExp(r"package:just_audio/"),
  RegExp(r"package:flutter_tts/"),
  RegExp(r"package:record/"),
  RegExp(r"package:speech_to_text/"),
  RegExp(r"package:permission_handler/"),
  RegExp(r"dart:io'.*show.*HttpClient"),
  RegExp(r"services/audio/(remote_audio|local_audio|clip_player|audio_factory|network_status)\.dart"),
  RegExp(r"services/speech/"),
  RegExp(r"services/packs/"),
  RegExp(r"features/speak/"),
];

void main() {
  final roots = ['lib/data', 'lib/features/home', 'lib/features/learn', 'lib/features/grow'];
  final files = [
    for (final r in roots)
      ...Directory(r).listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.dart')),
  ];

  test('core paths exist', () => expect(files.length, greaterThan(20)));

  for (final f in files) {
    test('${f.path} has no network / mic / concrete audio imports', () {
      final lines = f.readAsLinesSync();
      final violations = <String>[
        for (final (i, line) in lines.indexed)
          if (line.trimLeft().startsWith('import ') || line.trimLeft().startsWith('export '))
            for (final bad in _forbidden)
              if (bad.hasMatch(line)) '${f.path}:${i + 1}: $line',
      ];
      expect(violations, isEmpty);
    });
  }
}
