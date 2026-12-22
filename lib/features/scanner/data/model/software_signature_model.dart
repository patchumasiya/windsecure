import 'package:equatable/equatable.dart';
import 'package:windsecure/features/scanner/data/model/software_rules_model.dart';

import '../../domain/entities/software_signature.dart';

class SoftwareSignatureModel extends Equatable {
  final String id;
  final String softwareName;
  final String cveId;
  final String severity;
  final String affectedVersion;
  final String description;
  final String remediation;
  final List<SignatureRuleModel> rules;
  final double minMatchRatio;
  final DateTime updatedAt;

  const SoftwareSignatureModel({
    required this.id,
    required this.softwareName,
    required this.cveId,
    required this.severity,
    required this.affectedVersion,
    required this.description,
    required this.remediation,
    required this.rules,
    required this.updatedAt,
    this.minMatchRatio = 1.0,
  });

  factory SoftwareSignatureModel.fromSupabaseMap(Map<String, dynamic> map) {
    final rawRules = _extractRulesList(map['rules_json']);
    final parsedRules = rawRules
        .map((item) => SignatureRuleModel.fromJson(item))
        .toList();

    final rawRatio = _extractMinMatchRatio(map['rules_json']);

    return SoftwareSignatureModel(
      id: map['id'] as String,
      softwareName: map['software_name'] as String,
      cveId: map['cve_id'] as String,
      severity: map['severity'] as String,
      affectedVersion: map['affected_version'] as String,
      description: map['description'] as String? ?? '',
      remediation: map['remediation'] as String? ?? '',
      rules: parsedRules,
      minMatchRatio: rawRatio,
      updatedAt: DateTime.parse(map['updated_at'] as String).toUtc(),
    );
  }

  Map<String, dynamic> toSupabaseMap() {
    return {
      'id': id,
      'software_name': softwareName,
      'cve_id': cveId,
      'severity': severity,
      'affected_version': affectedVersion,
      'description': description,
      'remediation': remediation,
      'rules_json': {
        'min_match_ratio': minMatchRatio,
        'rules': rules.map((r) => r.toJson()).toList(),
      },
      'updated_at': updatedAt.toUtc().toIso8601String(),
    };
  }

  factory SoftwareSignatureModel.fromEntity(SoftwareSignature entity) {
    return SoftwareSignatureModel(
      id: entity.id,
      softwareName: entity.softwareName,
      cveId: entity.cveId,
      severity: entity.severity.toDbValue(),
      affectedVersion: entity.affectedVersion,
      description: entity.description,
      remediation: entity.remediation,
      rules: entity.rules.map(SignatureRuleModel.fromEntity).toList(),
      minMatchRatio: entity.minMatchRatio,
      updatedAt: entity.updatedAt,
    );
  }

  SoftwareSignature toEntity() {
    return SoftwareSignature(
      id: id,
      softwareName: softwareName,
      cveId: cveId,
      severity: VulnerabilitySeverity.fromString(severity),
      affectedVersion: affectedVersion,
      description: description,
      remediation: remediation,
      rules: rules.map((r) => r.toEntity()).toList(),
      minMatchRatio: minMatchRatio,
      updatedAt: updatedAt,
    );
  }

  static List _extractRulesList(dynamic rulesJson) {
    if (rulesJson is List) {
      return rulesJson.cast();
    }
    if (rulesJson is Map<String, dynamic>) {
      final rawList = rulesJson['rules'];
      if (rawList is List) {
        return rawList.cast();
      }
    }
    return const [];
  }

  static double _extractMinMatchRatio(dynamic rulesJson) {
    if (rulesJson is Map<String, dynamic>) {
      final value = rulesJson['min_match_ratio'];
      if (value is num) {
        return value.toDouble().clamp(0.0, 1.0);
      }
    }
    return 1.0;
  }

  @override
  List<Object?> get props => [
        id,
        softwareName,
        cveId,
        severity,
        affectedVersion,
        description,
        remediation,
        rules,
        minMatchRatio,
        updatedAt,
      ];
}