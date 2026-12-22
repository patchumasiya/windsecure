import '../entities/scan_result.dart';
import '../entities/software_signature.dart';

abstract class ScanRepository {
  Future<ScanResult> scanDirectory({
    required String directoryPath,
    required List<SoftwareSignature> signatures,
  });
}