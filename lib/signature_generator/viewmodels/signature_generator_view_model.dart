import 'package:flutter/foundation.dart';
import 'package:windsecure/features/scanner/domain/entities/software_signature.dart';
import '../domain/repositories/signature_generator_repository.dart';

enum GeneratorStatus {
  idle,
  generating,
  generated,
  publishing,
  published,
  error,
}

class SignatureGeneratorViewModel extends ChangeNotifier {
  final SignatureGeneratorRepository _repository;

  SignatureGeneratorViewModel(this._repository);

  GeneratorStatus _status = GeneratorStatus.idle;
  SoftwareSignature? _generatedSignature;
  String _jsonPreview = '';
  String? _message;

  GeneratorStatus get status => _status;
  SoftwareSignature? get generatedSignature => _generatedSignature;
  String get jsonPreview => _jsonPreview;
  String? get message => _message;
  bool get isBusy =>
      _status == GeneratorStatus.generating ||
      _status == GeneratorStatus.publishing;

  Future<void> generate({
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
    if (isBusy) {
      return;
    }

    if (directoryPath.trim().isEmpty ||
        softwareName.trim().isEmpty ||
        cveId.trim().isEmpty) {
      _status = GeneratorStatus.error;
      _message = 'Dossier, nom du logiciel et CVE sont requis.';
      notifyListeners();
      return;
    }

    _status = GeneratorStatus.generating;
    _message = null;
    notifyListeners();

    try {
      final signature = await _repository.generateFromDirectory(
        directoryPath: directoryPath,
        softwareName: softwareName,
        cveId: cveId,
        severity: severity,
        affectedVersion: affectedVersion,
        description: description,
        remediation: remediation,
        includeSha256: includeSha256,
        minMatchRatio: minMatchRatio,
      );

      _generatedSignature = signature;
      _jsonPreview = _repository.exportToJson(signature);
      _status = GeneratorStatus.generated;
      _message = 'Signature générée (${signature.rules.length} règles).';
    } catch (e) {
      _status = GeneratorStatus.error;
      _message = 'Échec de génération : $e';
    }

    notifyListeners();
  }

  Future<void> publish() async {
    final signature = _generatedSignature;
    if (signature == null || isBusy) {
      return;
    }

    _status = GeneratorStatus.publishing;
    _message = null;
    notifyListeners();

    try {
      await _repository.publishToSupabase(signature);
      _status = GeneratorStatus.published;
      _message = 'Signature publiée dans Supabase.';
    } catch (e) {
      _status = GeneratorStatus.error;
      _message = 'Échec de publication Supabase : $e';
    }

    notifyListeners();
  }
}