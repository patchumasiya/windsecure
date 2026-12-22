import 'package:flutter/foundation.dart';
import 'package:windsecure/features/scanner/domain/entities/software_signature.dart';
import 'package:windsecure/features/scanner/domain/repositories/signature_repository.dart';


enum SyncStatus {
  idle,
  syncing,
  upToDate,
  offlineFallback,
  error,
}

class SyncViewModel extends ChangeNotifier {
  final SignatureRepository _signatureRepository;

  SyncViewModel(this._signatureRepository);

  SyncStatus _status = SyncStatus.idle;
  DateTime? _lastSyncAt;
  int _lastSyncedCount = 0;
  List<SoftwareSignature> _signatures = const [];
  String? _errorMessage;

  SyncStatus get status => _status;
  DateTime? get lastSyncAt => _lastSyncAt;
  int get lastSyncedCount => _lastSyncedCount;
  List<SoftwareSignature> get signatures => _signatures;
  String? get errorMessage => _errorMessage;
  bool get isSyncing => _status == SyncStatus.syncing;

  Future<void> loadLocalState() async {
    try {
      _lastSyncAt = await _signatureRepository.getLastSyncAt();
      _signatures = await _signatureRepository.getLocalSignatures();
      _status = _lastSyncAt != null ? SyncStatus.upToDate : SyncStatus.idle;
      _errorMessage = null;
    } catch (e) {
      _status = SyncStatus.error;
      _errorMessage = 'Erreur de lecture du cache local : $e';
    }
    notifyListeners();
  }

  Future<void> syncSignatures({bool forceFull = false}) async {
    if (_status == SyncStatus.syncing) {
      return;
    }

    _status = SyncStatus.syncing;
    _errorMessage = null;
    notifyListeners();

    try {
      final SignatureSyncResult result = await _signatureRepository.syncSignatures(
        forceFull: forceFull,
      );

      _signatures = await _signatureRepository.getLocalSignatures();
      _lastSyncedCount = result.syncedCount;

      if (result.fromCacheFallback) {
        _status = SyncStatus.offlineFallback;
        if (result.syncedAt.millisecondsSinceEpoch > 0) {
          _lastSyncAt = result.syncedAt;
        }
        _errorMessage =
            'Synchronisation distante indisponible : utilisation du cache local.';
      } else {
        _status = SyncStatus.upToDate;
        _lastSyncAt = result.syncedAt;
      }
    } catch (e) {
      _status = SyncStatus.error;
      _errorMessage = 'Échec de synchronisation : $e';
    }

    notifyListeners();
  }
}