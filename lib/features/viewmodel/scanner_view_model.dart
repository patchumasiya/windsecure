import 'package:flutter/foundation.dart';
import 'package:windsecure/features/scanner/domain/entities/scan_result.dart';
import 'package:windsecure/features/scanner/domain/entities/software_signature.dart';
import 'package:windsecure/features/scanner/domain/repositories/scan_repository.dart';


enum ScannerStatus {
  idle,
  scanning,
  completed,
  error,
}

class ScannerViewModel extends ChangeNotifier {
  final ScanRepository _scanRepository;

  ScannerViewModel(this._scanRepository);

  ScannerStatus _status = ScannerStatus.idle;
  String _selectedDirectoryPath = '';
  ScanResult? _lastResult;
  String? _errorMessage;

  ScannerStatus get status => _status;
  String get selectedDirectoryPath => _selectedDirectoryPath;
  ScanResult? get lastResult => _lastResult;
  String? get errorMessage => _errorMessage;
  bool get isScanning => _status == ScannerStatus.scanning;

  void setDirectoryPath(String path) {
    final trimmed = path.trim();
    if (_selectedDirectoryPath == trimmed) {
      return;
    }
    _selectedDirectoryPath = trimmed;
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> startScan({
    required List<SoftwareSignature> signatures,
    String? overridePath,
  }) async {
    if (_status == ScannerStatus.scanning) {
      return;
    }

    final targetPath = (overridePath ?? _selectedDirectoryPath).trim();
    if (targetPath.isEmpty) {
      _status = ScannerStatus.error;
      _errorMessage = 'Veuillez sélectionner un dossier d\'installation.';
      notifyListeners();
      return;
    }

    _selectedDirectoryPath = targetPath;
    _status = ScannerStatus.scanning;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _scanRepository.scanDirectory(
        directoryPath: targetPath,
        signatures: signatures,
      );
      _lastResult = result;
      _status = ScannerStatus.completed;
    } catch (e) {
      _status = ScannerStatus.error;
      _errorMessage = 'Erreur lors de l\'analyse : $e';
    }

    notifyListeners();
  }

  void resetScan() {
    _status = ScannerStatus.idle;
    _lastResult = null;
    _errorMessage = null;
    notifyListeners();
  }
}