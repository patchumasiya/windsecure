import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:windsecure/features/scanner/data/repositories/scan_repository_impl.dart';
import 'package:windsecure/features/scanner/domain/entities/signature_rule.dart';
import 'package:windsecure/features/scanner/domain/entities/software_signature.dart';

void main() {
  late Directory tempRoot;
  late ScanRepositoryImpl repository;

  setUp(() async {
    tempRoot = await Directory.systemTemp.createTemp('windsecure_scan_test_');
    repository = const ScanRepositoryImpl();
  });

  tearDown(() async {
    if (await tempRoot.exists()) {
      await tempRoot.delete(recursive: true);
    }
  });

  test(
    'détecte un logiciel vulnérable quand structure et SHA-256 correspondent',
    () async {
      final vulnDir = Directory(p.join(tempRoot.path, 'VulnApp'));
      final binDir = Directory(p.join(vulnDir.path, 'bin'));
      await binDir.create(recursive: true);

      final exeFile = File(p.join(binDir.path, 'app.exe'));
      const payload = 'vulnerable-binary-v1';
      await exeFile.writeAsString(payload);

      final expectedHash = sha256
          .convert(utf8.encode(payload))
          .toString()
          .toLowerCase();

      final signature = SoftwareSignature(
        id: '00000000-0000-4000-8000-000000000001',
        softwareName: 'VulnApp',
        cveId: 'CVE-2026-0001',
        severity: VulnerabilitySeverity.critical,
        affectedVersion: '1.0.0',
        description: 'Exécutable vulnérable de test',
        remediation: 'Mettre à jour vers 1.0.1',
        minMatchRatio: 1.0,
        updatedAt: DateTime.utc(2026, 12, 19, 12, 30),
        rules: [
          const SignatureRule(
            relativePath: 'bin',
            isDirectory: true,
            required: false,
          ),
          SignatureRule(
            relativePath: 'bin/app.exe',
            isDirectory: false,
            sha256: expectedHash,
            required: true,
          ),
        ],
      );

      final result = await repository.scanDirectory(
        directoryPath: tempRoot.path,
        signatures: [signature],
      );

      expect(result.errors, isEmpty);
      expect(result.hasVulnerabilities, isTrue);
      expect(result.vulnerabilityCount, 1);
      expect(result.vulnerabilities.first.signature.cveId, 'CVE-2026-0001');
      expect(result.scannedEntriesCount, greaterThanOrEqualTo(2));
    },
  );

  test('ne signale aucune vulnérabilité si le hash SHA-256 diffère', () async {
    final safeDir = Directory(p.join(tempRoot.path, 'SafeApp', 'bin'));
    await safeDir.create(recursive: true);
    await File(p.join(safeDir.path, 'app.exe')).writeAsString('patched-binary');

    final signature = SoftwareSignature(
      id: '00000000-0000-4000-8000-000000000002',
      softwareName: 'SafeApp',
      cveId: 'CVE-2026-0002',
      severity: VulnerabilitySeverity.high,
      affectedVersion: '1.0.0',
      description: 'Test non-correspondance',
      remediation: 'Aucune',
      minMatchRatio: 1.0,
      updatedAt: DateTime.utc(2026, 12, 19, 12, 30),
      rules: const [
        SignatureRule(
          relativePath: 'bin/app.exe',
          isDirectory: false,
          sha256: '0000000000000000000000000000000000000000000000000000000000000000',
          required: true,
        ),
      ],
    );

    final result = await repository.scanDirectory(
      directoryPath: tempRoot.path,
      signatures: [signature],
    );

    expect(result.hasVulnerabilities, isFalse);
    expect(result.vulnerabilityCount, 0);
  });

  test('signale une erreur quand le dossier cible n\'existe pas', () async {
    final missingPath = p.join(tempRoot.path, 'missing');

    final result = await repository.scanDirectory(
      directoryPath: missingPath,
      signatures: const [],
    );

    expect(result.scannedEntriesCount, 0);
    expect(result.vulnerabilities, isEmpty);
    expect(result.errors, hasLength(1));
    expect(result.errors.first, contains('n\'existe pas'));
  });

  test('refuse une signature quand une règle requise est absente', () async {
    final appDir = Directory(p.join(tempRoot.path, 'App'));
    await appDir.create(recursive: true);
    await File(p.join(appDir.path, 'present.exe')).writeAsString('present');

    final signature = SoftwareSignature(
      id: '00000000-0000-4000-8000-000000000003',
      softwareName: 'App',
      cveId: 'CVE-2026-0003',
      severity: VulnerabilitySeverity.high,
      affectedVersion: '2.0.0',
      description: 'Règle requise manquante',
      remediation: 'Corriger',
      minMatchRatio: 0.5,
      updatedAt: DateTime.utc(2026, 12, 20),
      rules: [
        SignatureRule(
          relativePath: 'missing.dll',
          isDirectory: false,
          required: true,
        ),
        SignatureRule(
          relativePath: 'present.exe',
          isDirectory: false,
          required: false,
        ),
      ],
    );

    final result = await repository.scanDirectory(
      directoryPath: tempRoot.path,
      signatures: [signature],
    );

    expect(result.vulnerabilityCount, 0);
  });
}
