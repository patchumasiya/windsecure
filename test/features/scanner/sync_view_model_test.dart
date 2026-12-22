import 'package:flutter_test/flutter_test.dart';
import 'package:windsecure/features/scanner/domain/entities/software_signature.dart';
import 'package:windsecure/features/scanner/domain/repositories/signature_repository.dart';
import 'package:windsecure/features/viewmodel/sync_view_model.dart';

class _FakeSignatureRepository implements SignatureRepository {
  final List<SoftwareSignature> localSignatures;
  final DateTime? lastSync;
  final SignatureSyncResult? syncResult;
  final bool throwOnLoad;
  final bool throwOnSync;

  _FakeSignatureRepository({
    this.localSignatures = const [],
    this.lastSync,
    this.syncResult,
    this.throwOnLoad = false,
    this.throwOnSync = false,
  });

  @override
  Future<List<SoftwareSignature>> getLocalSignatures() async {
    if (throwOnLoad) {
      throw StateError('local read failed');
    }
    return localSignatures;
  }

  @override
  Future<DateTime?> getLastSyncAt() async {
    if (throwOnLoad) {
      throw StateError('local read failed');
    }
    return lastSync;
  }

  @override
  Future<SignatureSyncResult> syncSignatures({bool forceFull = false}) async {
    if (throwOnSync) {
      throw StateError('sync failed');
    }
    return syncResult ??
        SignatureSyncResult(
          syncedCount: 0,
          syncedAt: DateTime.utc(2026, 12, 20),
        );
  }
}

void main() {
  test('loadLocalState charge le cache et passe à upToDate', () async {
    final syncAt = DateTime.utc(2026, 12, 20);
    const signatures = <SoftwareSignature>[];
    final vm = SyncViewModel(
      _FakeSignatureRepository(localSignatures: signatures, lastSync: syncAt),
    );

    await vm.loadLocalState();

    expect(vm.status, SyncStatus.upToDate);
    expect(vm.lastSyncAt, syncAt);
    expect(vm.signatures, isEmpty);
    vm.dispose();
  });

  test('loadLocalState transforme une erreur locale en statut error', () async {
    final vm = SyncViewModel(_FakeSignatureRepository(throwOnLoad: true));

    await vm.loadLocalState();

    expect(vm.status, SyncStatus.error);
    expect(vm.errorMessage, contains('Erreur de lecture du cache local'));
    vm.dispose();
  });

  test('syncSignatures utilise le résultat distant', () async {
    final syncAt = DateTime.utc(2026, 12, 21);
    final vm = SyncViewModel(
      _FakeSignatureRepository(
        syncResult: SignatureSyncResult(syncedCount: 3, syncedAt: syncAt),
      ),
    );

    await vm.syncSignatures(forceFull: true);

    expect(vm.status, SyncStatus.upToDate);
    expect(vm.lastSyncAt, syncAt);
    expect(vm.lastSyncedCount, 3);
    vm.dispose();
  });

  test('syncSignatures conserve le cache en mode hors ligne', () async {
    final fallbackAt = DateTime.utc(2026, 12, 19);
    final vm = SyncViewModel(
      _FakeSignatureRepository(
        syncResult: SignatureSyncResult(
          syncedCount: 0,
          syncedAt: fallbackAt,
          fromCacheFallback: true,
        ),
      ),
    );

    await vm.syncSignatures();

    expect(vm.status, SyncStatus.offlineFallback);
    expect(vm.lastSyncAt, fallbackAt);
    expect(vm.errorMessage, contains('cache local'));
    vm.dispose();
  });

  test('syncSignatures transforme une exception en statut error', () async {
    final vm = SyncViewModel(_FakeSignatureRepository(throwOnSync: true));

    await vm.syncSignatures();

    expect(vm.status, SyncStatus.error);
    expect(vm.errorMessage, contains('Échec de synchronisation'));
    vm.dispose();
  });
}
