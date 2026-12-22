import 'package:equatable/equatable.dart';
import 'vulnerability_match.dart';

class ScanResult extends Equatable {
  final String targetPath;
  final int scannedEntriesCount;
  final Duration duration;
  final List<VulnerabilityMatch> vulnerabilities;
  final DateTime scannedAt;
  final List<String> errors;

  const ScanResult({
    required this.targetPath,
    required this.scannedEntriesCount,
    required this.duration,
    required this.vulnerabilities,
    required this.scannedAt,
    this.errors = const [],
  });

  bool get hasVulnerabilities => vulnerabilities.isNotEmpty;

  int get vulnerabilityCount => vulnerabilities.length;

  @override
  List<Object?> get props => [
        targetPath,
        scannedEntriesCount,
        duration,
        vulnerabilities,
        scannedAt,
        errors,
      ];
}