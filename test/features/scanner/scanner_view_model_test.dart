import 'package:flutter_test/flutter_test.dart';
import 'package:windsecure/features/scanner/domain/entities/scan_result.dart';
import 'package:windsecure/features/scanner/domain/entities/software_signature.dart';
import 'package:windsecure/features/scanner/domain/repositories/scan_repository.dart';
import 'package:windsecure/features/viewmodel/scanner_view_model.dart';

class _FakeScanRepository implements ScanRepository {
  @override
  Future<ScanResult> scanDirectory({
    required String directoryPath,
    required List<SoftwareSignature> signatures,
  }) async {
    return ScanResult(
      targetPath: directoryPath,
      scannedEntriesCount: 5,
      duration: const Duration(milliseconds: 12),
      vulnerabilities: const [],
      scannedAt: DateTime.utc(2026, 12, 20),
    );
  }
}

class _ThrowingScanRepository implements ScanRepository {
  @override
  Future<ScanResult> scanDirectory({
    required String directoryPath,
    required List<SoftwareSignature> signatures,
  }) async {
    throw StateError('scan failed');
  }
}

void main() {
  test('startScan refuse un chemin vide avec statut error', () async {
    final vm = ScannerViewModel(_FakeScanRepository());

    await vm.startScan(signatures: const [], overridePath: '   ');

    expect(vm.status, ScannerStatus.error);
    expect(vm.lastResult, isNull);
    vm.dispose();
  });

  test('startScan passe à completed avec un dossier valide', () async {
    final vm = ScannerViewModel(_FakeScanRepository());

    await vm.startScan(
      signatures: const [],
      overridePath: '/tmp/fake_program_files',
    );

    expect(vm.status, ScannerStatus.completed);
    expect(vm.lastResult?.scannedEntriesCount, 5);
    vm.dispose();
  });

  test(
    'setDirectoryPath normalise les espaces et réinitialise l\'erreur',
    () async {
      final vm = ScannerViewModel(_ThrowingScanRepository());

      vm.setDirectoryPath('  C:\\\\Program Files\\\\App  ');
      expect(vm.selectedDirectoryPath, 'C:\\\\Program Files\\\\App');

      await vm.startScan(signatures: const []);
      expect(vm.status, ScannerStatus.error);
      expect(vm.errorMessage, contains('Erreur lors de l\'analyse'));

      vm.resetScan();
      expect(vm.status, ScannerStatus.idle);
      expect(vm.lastResult, isNull);
      expect(vm.errorMessage, isNull);
      vm.dispose();
    },
  );

  test('ne lance pas deux analyses simultanées', () async {
    final vm = ScannerViewModel(_DelayedScanRepository());

    final first = vm.startScan(signatures: const [], overridePath: 'C:\\\\App');
    await vm.startScan(signatures: const [], overridePath: 'C:\\\\Other');
    await first;

    expect(vm.lastResult?.targetPath, 'C:\\\\App');
    vm.dispose();
  });
}

class _DelayedScanRepository implements ScanRepository {
  @override
  Future<ScanResult> scanDirectory({
    required String directoryPath,
    required List<SoftwareSignature> signatures,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 20));
    return ScanResult(
      targetPath: directoryPath,
      scannedEntriesCount: 1,
      duration: const Duration(milliseconds: 20),
      vulnerabilities: const [],
      scannedAt: DateTime.utc(2026, 12, 20),
    );
  }
}
