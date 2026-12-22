import 'dart:io';
import 'dart:isolate';
import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as p;
import '../../domain/entities/scan_result.dart';
import '../../domain/entities/signature_rule.dart';
import '../../domain/entities/software_signature.dart';
import '../../domain/entities/vulnerability_match.dart';
import '../../domain/repositories/scan_repository.dart';

class ScanRepositoryImpl implements ScanRepository {
  const ScanRepositoryImpl();

  @override
  Future<ScanResult> scanDirectory({
    required String directoryPath,
    required List<SoftwareSignature> signatures,
  }) async {
    final stopwatch = Stopwatch()..start();
    final scannedAt = DateTime.now().toUtc();

    final rootDir = Directory(directoryPath);
    if (!await rootDir.exists()) {
      stopwatch.stop();
      return ScanResult(
        targetPath: directoryPath,
        scannedEntriesCount: 0,
        duration: stopwatch.elapsed,
        vulnerabilities: const [],
        scannedAt: scannedAt,
        errors: ['Le dossier cible n\'existe pas : $directoryPath'],
      );
    }

    final payload = <String, dynamic>{
      'rootPath': p.normalize(directoryPath),
      'signatures': signatures.map(_serializeSignature).toList(),
    };

    final rawReport = await Isolate.run(() => _runScanInIsolate(payload));
    stopwatch.stop();

    final signatureById = <String, SoftwareSignature>{
      for (final sig in signatures) sig.id: sig,
    };

    final rawMatches =
        (rawReport['matches'] as List<dynamic>).cast();
    final errors = (rawReport['errors'] as List<dynamic>).cast<String>();
    final scannedEntriesCount = rawReport['scannedEntriesCount'] as int;

    final matches = <VulnerabilityMatch>[];
    for (final item in rawMatches) {
      final sigId = item['signatureId'] as String;
      final signature = signatureById[sigId];
      if (signature == null) {
        continue;
      }

      matches.add(
        VulnerabilityMatch(
          signature: signature,
          matchedPath: item['matchedPath'] as String,
          matchRatio: (item['matchRatio'] as num).toDouble(),
          matchedRulesCount: item['matchedRulesCount'] as int,
          totalRulesCount: item['totalRulesCount'] as int,
          matchedPaths:
              (item['matchedPaths'] as List<dynamic>).cast<String>(),
        ),
      );
    }

    return ScanResult(
      targetPath: directoryPath,
      scannedEntriesCount: scannedEntriesCount,
      duration: stopwatch.elapsed,
      vulnerabilities: matches,
      scannedAt: scannedAt,
      errors: errors,
    );
  }

  static Map<String, dynamic> _serializeSignature(SoftwareSignature sig) {
    return {
      'id': sig.id,
      'minMatchRatio': sig.minMatchRatio,
      'rules': sig.rules
          .map(
            (SignatureRule r) => {
              'relativePath': _normalizeRelativePath(r.relativePath),
              'isDirectory': r.isDirectory,
              'sha256': r.sha256?.toLowerCase(),
              'required': r.required,
            },
          )
          .toList(),
    };
  }

  static String _normalizeRelativePath(String input) {
    final normalized = input.replaceAll('\\', '/');
    return normalized.startsWith('/') ? normalized.substring(1) : normalized;
  }

  static Map<String, dynamic> _runScanInIsolate(Map<String, dynamic> payload) {
    final rootPath = payload['rootPath'] as String;
    final signatures =
        (payload['signatures'] as List<dynamic>).cast();

    final errors = <String>[];
    final filesByRelPath = <String, String>{};
    final dirsByRelPath = <String, String>{};
    var scannedEntriesCount = 0;

    final rootDir = Directory(rootPath);
    final stack = <Directory>[rootDir];

    while (stack.isNotEmpty) {
      final currentDir = stack.removeLast();
      List<FileSystemEntity> entries;
      try {
        entries = currentDir.listSync(followLinks: false);
      } on FileSystemException catch (e) {
        errors.add('Accès refusé (${currentDir.path}) : ${e.message}');
        continue;
      }

      for (final entity in entries) {
        scannedEntriesCount++;
        final relPath = _normalizeRelativePath(
          p.relative(entity.path, from: rootPath),
        );

        if (entity is Directory) {
          dirsByRelPath[relPath] = entity.path;
          stack.add(entity);
        } else if (entity is File) {
          filesByRelPath[relPath] = entity.path;
        }
      }
    }

    final hashCache = <String, String?>{};
    final matches = [];

    for (final sig in signatures) {
      final sigId = sig['id'] as String;
      final minMatchRatio = (sig['minMatchRatio'] as num).toDouble();
      final rules =
          (sig['rules'] as List<dynamic>).cast();

      if (rules.isEmpty) {
        continue;
      }

      var requiredFailed = false;
      var matchedCount = 0;
      final matchedPaths = <String>[];
      var bestBasePath = rootPath;

      for (final rule in rules) {
        final ruleRelPath = rule['relativePath'] as String;
        final isDirectory = rule['isDirectory'] as bool;
        final expectedSha256 = rule['sha256'] as String?;
        final isRequired = rule['required'] as bool;

        final matchResult = _matchRule(
          rootPath: rootPath,
          ruleRelPath: ruleRelPath,
          isDirectory: isDirectory,
          expectedSha256: expectedSha256,
          filesByRelPath: filesByRelPath,
          dirsByRelPath: dirsByRelPath,
          hashCache: hashCache,
          errors: errors,
        );

        if (matchResult != null) {
          matchedCount++;
          matchedPaths.add(matchResult);
          bestBasePath = p.dirname(matchResult);
        } else if (isRequired) {
          requiredFailed = true;
        }
      }

      if (requiredFailed) {
        continue;
      }

      final ratio = matchedCount / rules.length;
      if (ratio >= minMatchRatio) {
        matches.add({
          'signatureId': sigId,
          'matchedPath': bestBasePath,
          'matchRatio': ratio,
          'matchedRulesCount': matchedCount,
          'totalRulesCount': rules.length,
          'matchedPaths': matchedPaths,
        });
      }
    }

    return {
      'scannedEntriesCount': scannedEntriesCount,
      'matches': matches,
      'errors': errors,
    };
  }

  static String? _matchRule({
    required String rootPath,
    required String ruleRelPath,
    required bool isDirectory,
    required String? expectedSha256,
    required Map<String, String> filesByRelPath,
    required Map<String, String> dirsByRelPath,
    required Map<String, String?> hashCache,
    required List<String> errors,
  }) {
    if (isDirectory) {
      if (dirsByRelPath.containsKey(ruleRelPath)) {
        return dirsByRelPath[ruleRelPath];
      }
      final suffix = '/$ruleRelPath';
      for (final entry in dirsByRelPath.entries) {
        if (entry.key == ruleRelPath || entry.key.endsWith(suffix)) {
          return entry.value;
        }
      }
      return null;
    }

    final candidates = <String>[];
    final direct = filesByRelPath[ruleRelPath];
    if (direct != null) {
      candidates.add(direct);
    } else {
      final suffix = '/$ruleRelPath';
      for (final entry in filesByRelPath.entries) {
        if (entry.key.endsWith(suffix)) {
          candidates.add(entry.value);
        }
      }
    }

    if (candidates.isEmpty) {
      return null;
    }

    if (expectedSha256 == null || expectedSha256.isEmpty) {
      return candidates.first;
    }

    for (final filePath in candidates) {
      final actualHash = _computeSha256Cached(
        filePath: filePath,
        hashCache: hashCache,
        errors: errors,
      );
      if (actualHash != null && actualHash == expectedSha256) {
        return filePath;
      }
    }

    return null;
  }

  static String? _computeSha256Cached({
    required String filePath,
    required Map<String, String?> hashCache,
    required List<String> errors,
  }) {
    if (hashCache.containsKey(filePath)) {
      return hashCache[filePath];
    }

    try {
      final bytes = File(filePath).readAsBytesSync();
      final digest = sha256.convert(bytes).toString().toLowerCase();
      hashCache[filePath] = digest;
      return digest;
    } on FileSystemException catch (e) {
      errors.add('Lecture impossible pour SHA-256 ($filePath) : ${e.message}');
      hashCache[filePath] = null;
      return null;
    }
  }
}