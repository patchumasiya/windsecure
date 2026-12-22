import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as p;
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:windsecure/features/scanner/data/model/software_signature_model.dart';
import 'package:windsecure/features/scanner/domain/entities/signature_rule.dart';
import 'package:windsecure/features/scanner/domain/entities/software_signature.dart';
import '../../domain/repositories/signature_generator_repository.dart';

class SignatureGeneratorRepositoryImpl implements SignatureGeneratorRepository {
  static const String _tableName = 'signatures';
  static const int _maxHashBytes = 16 * 1024 * 1024;

  final SupabaseClient _supabaseClient;

  const SignatureGeneratorRepositoryImpl(this._supabaseClient);

  @override
  Future<SoftwareSignature> generateFromDirectory({
    required String directoryPath,
    required String softwareName,
    required String cveId,
    required VulnerabilitySeverity severity,
    required String affectedVersion,
    required String description,
    required String remediation,
    required bool includeSha256,
    required double minMatchRatio,
  }) async {
    final rootDir = Directory(directoryPath);
    if (!await rootDir.exists()) {
      throw FileSystemException('Dossier introuvable', directoryPath);
    }

    final payload = <String, dynamic>{
      'rootPath': p.normalize(directoryPath),
      'includeSha256': includeSha256,
      'maxHashBytes': _maxHashBytes,
    };

    final rawRules =
        await Isolate.run(() => _collectRulesInIsolate(payload));

    final rules = rawRules
        .map(
          (item) => SignatureRule(
            relativePath: item['relativePath'] as String,
            isDirectory: item['isDirectory'] as bool,
            sha256: item['sha256'] as String?,
            required: item['required'] as bool,
          ),
        )
        .toList();

    final now = DateTime.now().toUtc();
    final id = _generateUuidV4Like(now);

    return SoftwareSignature(
      id: id,
      softwareName: softwareName.trim(),
      cveId: cveId.trim().toUpperCase(),
      severity: severity,
      affectedVersion: affectedVersion.trim(),
      description: description.trim(),
      remediation: remediation.trim(),
      rules: rules,
      minMatchRatio: minMatchRatio.clamp(0.0, 1.0),
      updatedAt: now,
    );
  }

  @override
  String exportToJson(SoftwareSignature signature) {
    final map = SoftwareSignatureModel.fromEntity(signature).toSupabaseMap();
    return const JsonEncoder.withIndent('  ').convert(map);
  }

  @override
  Future<void> publishToSupabase(SoftwareSignature signature) async {
    final map = SoftwareSignatureModel.fromEntity(signature).toSupabaseMap();
    await _supabaseClient.from(_tableName).upsert(map, onConflict: 'id');
  }

  static List _collectRulesInIsolate(
    Map<String, dynamic> payload,
  ) {
    final rootPath = payload['rootPath'] as String;
    final includeSha256 = payload['includeSha256'] as bool;
    final maxHashBytes = payload['maxHashBytes'] as int;

    final rules = [];
    final stack = <Directory>[Directory(rootPath)];

    while (stack.isNotEmpty) {
      final current = stack.removeLast();
      List<FileSystemEntity> entries;
      try {
        entries = current.listSync(followLinks: false);
      } on FileSystemException {
        continue;
      }

      for (final entity in entries) {
        final relPath = p
            .relative(entity.path, from: rootPath)
            .replaceAll('\\', '/');
        if (relPath.isEmpty || relPath == '.') {
          continue;
        }

        if (entity is Directory) {
          rules.add({
            'relativePath': relPath,
            'isDirectory': true,
            'sha256': null,
            'required': false,
          });
          stack.add(entity);
        } else if (entity is File) {
          String? hash;
          if (includeSha256) {
            try {
              final stat = entity.statSync();
              if (stat.size <= maxHashBytes) {
                final bytes = entity.readAsBytesSync();
                hash = sha256.convert(bytes).toString().toLowerCase();
              }
            } on FileSystemException {
              hash = null;
            }
          }

          rules.add({
            'relativePath': relPath,
            'isDirectory': false,
            'sha256': hash,
            'required': true,
          });
        }
      }
    }

    rules.sort(
      (a, b) => (a['relativePath'] as String)
          .compareTo(b['relativePath'] as String),
    );
    return rules;
  }

  static String _generateUuidV4Like(DateTime now) {
    final micros = now.microsecondsSinceEpoch.toRadixString(16).padLeft(12, '0');
    final tail = micros.substring(micros.length - 12);
    return '00000000-0000-4000-8000-$tail';
  }
}