import 'package:equatable/equatable.dart';

import 'signature_rule.dart';

enum VulnerabilitySeverity {
  low,
  medium,
  high,
  critical;

  static VulnerabilitySeverity fromString(String value) {
    switch (value.toLowerCase()) {
      case 'low':
        return VulnerabilitySeverity.low;
      case 'medium':
        return VulnerabilitySeverity.medium;
      case 'high':
        return VulnerabilitySeverity.high;
      case 'critical':
        return VulnerabilitySeverity.critical;
      default:
        throw ArgumentError('Gravité inconnue : $value');
    }
  }

  String toDbValue() => name;
}

class SoftwareSignature extends Equatable {
  final String id;
  final String softwareName;
  final String cveId;
  final VulnerabilitySeverity severity;
  final String affectedVersion;
  final String description;
  final String remediation;
  final List<SignatureRule> rules;
  final double minMatchRatio;
  final DateTime updatedAt;

  const SoftwareSignature({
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

  SoftwareSignature copyWith({
    String? id,
    String? softwareName,
    String? cveId,
    VulnerabilitySeverity? severity,
    String? affectedVersion,
    String? description,
    String? remediation,
    List<SignatureRule>? rules,
    double? minMatchRatio,
    DateTime? updatedAt,
  }) {
    return SoftwareSignature(
      id: id ?? this.id,
      softwareName: softwareName ?? this.softwareName,
      cveId: cveId ?? this.cveId,
      severity: severity ?? this.severity,
      affectedVersion: affectedVersion ?? this.affectedVersion,
      description: description ?? this.description,
      remediation: remediation ?? this.remediation,
      rules: rules ?? this.rules,
      minMatchRatio: minMatchRatio ?? this.minMatchRatio,
      updatedAt: updatedAt ?? this.updatedAt,
    );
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