import 'package:flutter_test/flutter_test.dart';
import 'package:windsecure/features/scanner/data/model/software_rules_model.dart';
import 'package:windsecure/features/scanner/data/model/software_signature_model.dart';
import 'package:windsecure/features/scanner/domain/entities/signature_rule.dart';
import 'package:windsecure/features/scanner/domain/entities/software_signature.dart';

void main() {
  final updatedAt = DateTime.utc(2026, 12, 20, 10, 30);

  test('VulnerabilitySeverity supporte les valeurs connues et inconnues', () {
    expect(
      VulnerabilitySeverity.fromString('HIGH'),
      VulnerabilitySeverity.high,
    );
    expect(VulnerabilitySeverity.critical.toDbValue(), 'critical');
    expect(
      () => VulnerabilitySeverity.fromString('unknown'),
      throwsArgumentError,
    );
  });

  test('le modèle réalise un aller-retour Supabase vers entité', () {
    final map = <String, dynamic>{
      'id': '00000000-0000-4000-8000-000000000001',
      'software_name': 'Test App',
      'cve_id': 'CVE-2026-0001',
      'severity': 'critical',
      'affected_version': '1.2.3',
      'description': 'Description',
      'remediation': 'Mettre à jour',
      'rules_json': {
        'min_match_ratio': 0.75,
        'rules': [
          {
            'relative_path': 'bin/app.exe',
            'is_directory': false,
            'sha256': 'abc',
            'required': true,
          },
        ],
      },
      'updated_at': updatedAt.toIso8601String(),
    };

    final model = SoftwareSignatureModel.fromSupabaseMap(map);
    final entity = model.toEntity();
    final exported = SoftwareSignatureModel.fromEntity(entity).toSupabaseMap();

    expect(entity.softwareName, 'Test App');
    expect(entity.severity, VulnerabilitySeverity.critical);
    expect(entity.minMatchRatio, 0.75);
    expect(entity.rules, hasLength(1));
    expect(entity.rules.first.relativePath, 'bin/app.exe');
    expect(exported['rules_json']['rules'], isA<List>());
  });

  test('le modèle impose des valeurs sûres pour des règles JSON invalides', () {
    final model = SoftwareSignatureModel.fromSupabaseMap({
      'id': 'id',
      'software_name': 'App',
      'cve_id': 'CVE',
      'severity': 'low',
      'affected_version': '1',
      'rules_json': {'min_match_ratio': 4.0, 'rules': []},
      'updated_at': updatedAt.toIso8601String(),
    });

    expect(model.minMatchRatio, 1.0);
    expect(model.description, '');
    expect(model.remediation, '');
  });

  test('SignatureRuleModel rejette une relative_path invalide', () {
    expect(
      () => SignatureRuleModel.fromJson({
        'relative_path': '',
        'is_directory': false,
        'required': true,
      }),
      throwsFormatException,
    );
  });

  test('copyWith préserve les valeurs non modifiées', () {
    const rule = SignatureRule(
      relativePath: 'app.exe',
      isDirectory: false,
      sha256: 'hash',
      required: true,
    );
    final signature = SoftwareSignature(
      id: 'id',
      softwareName: 'App',
      cveId: 'CVE',
      severity: VulnerabilitySeverity.medium,
      affectedVersion: '1',
      description: 'desc',
      remediation: 'fix',
      rules: const [rule],
      updatedAt: updatedAt,
    );

    expect(
      signature.copyWith(severity: VulnerabilitySeverity.high).severity,
      VulnerabilitySeverity.high,
    );
    expect(signature.copyWith().softwareName, 'App');
  });
}
