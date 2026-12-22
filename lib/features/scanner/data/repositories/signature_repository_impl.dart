import '../../domain/entities/software_signature.dart';
import '../../domain/repositories/signature_repository.dart';
import '../datasources/local_signature_datasource.dart';
import '../datasources/remote_signature_datasource.dart';

class SignatureRepositoryImpl implements SignatureRepository {
  final RemoteSignatureDataSource _remoteDataSource;
  final LocalSignatureDataSource _localDataSource;

  const SignatureRepositoryImpl({
    required this._remoteDataSource,
    required this._localDataSource,
  });

  @override
  Future<List<SoftwareSignature>> getLocalSignatures() async {
    final models = await _localDataSource.getAllSignatures();
    return models.map((model) => model.toEntity()).toList();
  }

  @override
  Future<DateTime?> getLastSyncAt() {
    return _localDataSource.getLastSyncAt();
  }

  @override
  Future<SignatureSyncResult> syncSignatures({bool forceFull = false}) async {
    final lastSync = forceFull ? null : await _localDataSource.getLastSyncAt();

    try {
      final remoteModels = await _remoteDataSource.fetchSignatures(
        updatedSince: lastSync,
      );

      if (remoteModels.isNotEmpty) {
        await _localDataSource.upsertSignatures(remoteModels);
      }

      final newestTimestamp = remoteModels.isNotEmpty
          ? remoteModels
              .map((m) => m.updatedAt.toUtc())
              .reduce((a, b) => a.isAfter(b) ? a : b)
          : (lastSync ?? DateTime.now().toUtc());

      await _localDataSource.setLastSyncAt(newestTimestamp);

      return SignatureSyncResult(
        syncedCount: remoteModels.length,
        syncedAt: newestTimestamp,
        fromCacheFallback: false,
      );
    } catch (_) {
      final fallbackSync = await _localDataSource.getLastSyncAt();
      return SignatureSyncResult(
        syncedCount: 0,
        syncedAt: fallbackSync ?? DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
        fromCacheFallback: true,
      );
    }
  }
}