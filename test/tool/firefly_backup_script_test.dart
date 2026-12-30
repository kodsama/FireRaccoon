import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('firefly_backup.sh volumes prints compose volume names', () async {
    final root = Directory.current.path;
    final script = File('$root/tool/firefly_backup.sh');
    expect(script.existsSync(), isTrue);

    final result = await Process.run(
      'bash',
      [script.path, 'volumes'],
      environment: {...Platform.environment, 'COMPOSE_PROJECT_NAME': 'demo'},
    );

    expect(result.exitCode, 0, reason: result.stderr.toString());
    final out = result.stdout.toString();
    expect(out, contains('project=demo'));
    expect(out, contains('db=demo_firefly_db'));
    expect(out, contains('upload=demo_firefly_upload'));
  });

  group('with a docker that only writes down what it was asked', () {
    late Directory work;
    late File calls;

    setUp(() {
      work = Directory.systemTemp.createTempSync('backup-script');
      calls = File('${work.path}/calls')..createSync();
      final docker = File('${work.path}/bin/docker')
        ..createSync(recursive: true)
        ..writeAsStringSync(r'''
#!/usr/bin/env bash
echo "$1" >> "$CALLS"
case "$1" in
  ps) echo db-container ;;
  run) exit "${RUN_EXIT:-0}" ;;
esac
''');
      Process.runSync('chmod', ['+x', docker.path]);
    });
    tearDown(() => work.deleteSync(recursive: true));

    Future<ProcessResult> run(List<String> args, {String runExit = '0'}) =>
        Process.run(
          'bash',
          ['${Directory.current.path}/tool/firefly_backup.sh', ...args],
          environment: {
            ...Platform.environment,
            'PATH': '${work.path}/bin:${Platform.environment['PATH']}',
            'COMPOSE_PROJECT_NAME': 'demo',
            'CALLS': calls.path,
            'RUN_EXIT': runExit,
          },
        );

    test('the database is held still while it is copied', () async {
      final result = await run(['backup', '${work.path}/out']);

      expect(result.exitCode, 0, reason: '${result.stderr}');
      final asked = calls.readAsLinesSync();
      expect(asked.indexOf('pause'), lessThan(asked.indexOf('run')));
      expect(asked.last, 'unpause');
    });

    test('a copy that fails does not leave it paused', () async {
      final result = await run(['backup', '${work.path}/out'], runExit: '1');

      expect(result.exitCode, isNot(0));
      expect(calls.readAsLinesSync().last, 'unpause');
    });

    test('a damaged archive is refused before anything is touched', () async {
      // Nothing is up: this is about the archive.
      File('${work.path}/bin/docker').writeAsStringSync(
        '#!/usr/bin/env bash\n[ "\$1" = ps ] || echo "\$1" >> "\$CALLS"\n',
      );
      for (final part in ['db', 'upload']) {
        File('${work.path}/a/volumes/$part/$part.tar.gz')
          ..createSync(recursive: true)
          ..writeAsStringSync('not an archive');
      }
      final archive = '${work.path}/a.tar.gz';
      Process.runSync('tar', ['-czf', archive, '-C', '${work.path}/a', '.']);

      final result = await run(['restore', archive]);

      expect(result.exitCode, 1);
      expect(result.stderr, contains('Nothing was changed'));
      expect(calls.readAsStringSync(), isEmpty);
    });
  });
}
