import 'package:flutter_test/flutter_test.dart';
import 'package:windsecure/features/scanner/domain/entities/software_signature.dart';
import 'package:windsecure/signature_generator/domain/repositories/signature_generator_repository.dart';
import 'package:windsecure/signature_generator/viewmodels/signature_generator_view_model.dart';

class _FakeGeneratorRepository implements SignatureGeneratorRepository {
  SoftwareSignature? generated;
  bool publishCalled = false;
  bool throwOnGenerate = false;
  bool throwOnPublish = false;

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
    if (throwOnGenerate) {
      throw StateError('generation failed');
    }
    generated = SoftwareSignature(
      id: '00000000-0000-4000-8000-000000000001',
      softwareName: softwareName,
      cveId: cveId.toUpperCase(),
      severity: severity,
      affectedVersion: affectedVersion,
      description: description,
      remediation: remediation,
      rules: const [],
      minMatchRatio: minMatchRatio,
      updatedAt: DateTime.utc(2026, 12, 20),
    );
    return generated!;
  }

  @override
  String exportToJson(SoftwareSignature signature) =>
      '{"id":"${signature.id}"}';

  @override
  Future<void> publishToSupabase(SoftwareSignature signature) async {
    if (throwOnPublish) {
      throw StateError('publish failed');
    }
    publishCalled = true;
  }
}

void main() {
  _FakeGeneratorRepository makeRepository() => _FakeGeneratorRepository();

  test('generate refuse les champs requis vides', () async {
    final repository = makeRepository();
    final vm = SignatureGeneratorViewModel(repository);

    await vm.generate(
      directoryPath: ' ',
      softwareName: '',
      cveId: '',
      severity: VulnerabilitySeverity.medium,
      affectedVersion: '1.0',
      description: '',
      remediation: '',
      includeSha256: true,
      minMatchRatio: 1,
    );

    expect(vm.status, GeneratorStatus.error);
    expect(vm.message, contains('sont requis'));
    vm.dispose();
  });

  test('generate produit une signature et un aperçu JSON', () async {
    final repository = makeRepository();
    final vm = SignatureGeneratorViewModel(repository);

    await vm.generate(
      directoryPath: '/tmp/app',
      softwareName: 'App',
      cveId: 'cve-2026-1',
      severity: VulnerabilitySeverity.high,
      affectedVersion: '1.0',
      description: 'Test',
      remediation: 'Update',
      includeSha256: true,
      minMatchRatio: 0.8,
    );

    expect(vm.status, GeneratorStatus.generated);
    expect(vm.generatedSignature?.cveId, 'CVE-2026-1');
    expect(vm.jsonPreview, contains('"id"'));
    vm.dispose();
  });

  test('publish publie uniquement une signature générée', () async {
    final repository = makeRepository();
    final vm = SignatureGeneratorViewModel(repository);

    await vm.publish();
    expect(repository.publishCalled, isFalse);

    await vm.generate(
      directoryPath: '/tmp/app',
      softwareName: 'App',
      cveId: 'CVE-2026-1',
      severity: VulnerabilitySeverity.critical,
      affectedVersion: '1.0',
      description: '',
      remediation: '',
      includeSha256: false,
      minMatchRatio: 1,
    );
    await vm.publish();

    expect(repository.publishCalled, isTrue);
    expect(vm.status, GeneratorStatus.published);
    vm.dispose();
  });

  test('generate et publish exposent les exceptions', () async {
    final repository = makeRepository()..throwOnGenerate = true;
    final vm = SignatureGeneratorViewModel(repository);

    await vm.generate(
      directoryPath: '/tmp/app',
      softwareName: 'App',
      cveId: 'CVE-2026-1',
      severity: VulnerabilitySeverity.low,
      affectedVersion: '1',
      description: '',
      remediation: '',
      includeSha256: true,
      minMatchRatio: 1,
    );
    expect(vm.status, GeneratorStatus.error);
    expect(vm.message, contains('Échec de génération'));

    repository.throwOnGenerate = false;
    await vm.generate(
      directoryPath: '/tmp/app',
      softwareName: 'App',
      cveId: 'CVE-2026-1',
      severity: VulnerabilitySeverity.low,
      affectedVersion: '1',
      description: '',
      remediation: '',
      includeSha256: true,
      minMatchRatio: 1,
    );
    repository.throwOnPublish = true;
    await vm.publish();
    expect(vm.status, GeneratorStatus.error);
    expect(vm.message, contains('Échec de publication'));
    vm.dispose();
  });
}
