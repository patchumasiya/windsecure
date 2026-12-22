import 'dart:io';

import 'package:path/path.dart' as p;

Future<void> main(List<String> args) async {
  final baseDir = Directory(
    args.isNotEmpty ? args.first : p.join(Directory.current.path, 'test_fixtures'),
  );

  final vulnBin = Directory(p.join(baseDir.path, 'LegacyApp_1_0', 'bin'));
  final vulnCfg = Directory(p.join(baseDir.path, 'LegacyApp_1_0', 'config'));
  await vulnBin.create(recursive: true);
  await vulnCfg.create(recursive: true);
  await File(p.join(vulnBin.path, 'legacy.exe')).writeAsString('v1.0-vuln-payload');
  await File(p.join(vulnCfg.path, 'version.txt')).writeAsString('1.0.0');

  final safeBin = Directory(p.join(baseDir.path, 'ModernApp_2_5', 'bin'));
  await safeBin.create(recursive: true);
  await File(p.join(safeBin.path, 'modern.exe')).writeAsString('v2.5-safe-payload');

  stdout.writeln('Fixtures créées dans : ${baseDir.path}');
}