import 'package:windsecure/features/scanner/domain/entities/software_signature.dart';


abstract class SignatureGeneratorRepository {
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
  });

  String exportToJson(SoftwareSignature signature);

  Future<void> publishToSupabase(SoftwareSignature signature);
}