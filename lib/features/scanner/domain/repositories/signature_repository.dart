import 'package:equatable/equatable.dart';
import '../entities/software_signature.dart';

class SignatureSyncResult extends Equatable {
  final int syncedCount;
  final DateTime syncedAt;
  final bool fromCacheFallback;

  const SignatureSyncResult({
    required this.syncedCount,
    required this.syncedAt,
    this.fromCacheFallback = false,
  });

  @override
  List<Object?> get props => [syncedCount, syncedAt, fromCacheFallback];
}

abstract class SignatureRepository {
  Future<List<SoftwareSignature>> getLocalSignatures();
  Future<DateTime?> getLastSyncAt();
  Future<SignatureSyncResult> syncSignatures({bool forceFull = false});
}