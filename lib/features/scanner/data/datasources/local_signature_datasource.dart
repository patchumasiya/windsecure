import 'dart:convert';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:windsecure/features/scanner/data/model/software_signature_model.dart';
import '../../../../core/database/app_database.dart';

abstract class LocalSignatureDataSource {
  Future<List<SoftwareSignatureModel>> getAllSignatures();
  Future<void> upsertSignatures(List<SoftwareSignatureModel> signatures);
  Future<DateTime?> getLastSyncAt();
  Future<void> setLastSyncAt(DateTime timestamp);
  Future<int> getSignatureCount();
}

class LocalSignatureDataSourceImpl implements LocalSignatureDataSource {
  static const String _lastSyncKey = 'last_sync_at';

  final AppDatabase _appDatabase;

  const LocalSignatureDataSourceImpl(this._appDatabase);

  @override
  Future<List<SoftwareSignatureModel>> getAllSignatures() async {
    final db = await _appDatabase.database;
    final rows = await db.query(
      AppDatabase.signaturesTable,
      orderBy: 'updated_at DESC',
    );

    return rows.map(_rowToModel).toList();
  }

  @override
  Future<void> upsertSignatures(List<SoftwareSignatureModel> signatures) async {
    if (signatures.isEmpty) {
      return;
    }

    final db = await _appDatabase.database;
    await db.transaction((txn) async {
      final batch = txn.batch();
      for (final signature in signatures) {
        final supabaseMap = signature.toSupabaseMap();
        batch.insert(
          AppDatabase.signaturesTable,
          {
            'id': supabaseMap['id'],
            'software_name': supabaseMap['software_name'],
            'cve_id': supabaseMap['cve_id'],
            'severity': supabaseMap['severity'],
            'affected_version': supabaseMap['affected_version'],
            'description': supabaseMap['description'],
            'remediation': supabaseMap['remediation'],
            'rules_json': jsonEncode(supabaseMap['rules_json']),
            'updated_at': supabaseMap['updated_at'],
          },
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
      await batch.commit(noResult: true);
    });
  }

  @override
  Future<DateTime?> getLastSyncAt() async {
    final db = await _appDatabase.database;
    final rows = await db.query(
      AppDatabase.syncMetaTable,
      columns: ['value'],
      where: 'key = ?',
      whereArgs: [_lastSyncKey],
      limit: 1,
    );

    if (rows.isEmpty) {
      return null;
    }

    final raw = rows.first['value'] as String?;
    if (raw == null || raw.isEmpty) {
      return null;
    }

    return DateTime.tryParse(raw)?.toUtc();
  }

  @override
  Future<void> setLastSyncAt(DateTime timestamp) async {
    final db = await _appDatabase.database;
    await db.insert(
      AppDatabase.syncMetaTable,
      {
        'key': _lastSyncKey,
        'value': timestamp.toUtc().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<int> getSignatureCount() async {
    final db = await _appDatabase.database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) AS total FROM ${AppDatabase.signaturesTable}',
    );
    if (result.isEmpty) {
      return 0;
    }
    final total = result.first['total'];
    return total is int ? total : 0;
  }

  SoftwareSignatureModel _rowToModel(Map<String, Object?> row) {
    final rawRulesJson = row['rules_json'] as String? ?? '[]';
    final decodedRules = jsonDecode(rawRulesJson);

    return SoftwareSignatureModel.fromSupabaseMap({
      'id': row['id'] as String,
      'software_name': row['software_name'] as String,
      'cve_id': row['cve_id'] as String,
      'severity': row['severity'] as String,
      'affected_version': row['affected_version'] as String,
      'description': row['description'] as String? ?? '',
      'remediation': row['remediation'] as String? ?? '',
      'rules_json': decodedRules,
      'updated_at': row['updated_at'] as String,
    });
  }
}