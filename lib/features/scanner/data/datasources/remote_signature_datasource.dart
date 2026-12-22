import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:windsecure/features/scanner/data/model/software_signature_model.dart';


abstract class RemoteSignatureDataSource {
  Future<List<SoftwareSignatureModel>> fetchSignatures({DateTime? updatedSince});
}

class RemoteSignatureDataSourceImpl implements RemoteSignatureDataSource {
  static const String _tableName = 'signatures';

  final SupabaseClient _client;

  const RemoteSignatureDataSourceImpl(this._client);

  @override
  Future<List<SoftwareSignatureModel>> fetchSignatures({
    DateTime? updatedSince,
  }) async {
    final query = _client.from(_tableName).select();

    final rows = updatedSince != null
        ? await query
            .gte('updated_at', updatedSince.toUtc().toIso8601String())
            .order('updated_at', ascending: true)
        : await query.order('updated_at', ascending: true);

    return rows
        .map<SoftwareSignatureModel>(
          (item) => SoftwareSignatureModel.fromSupabaseMap(
            Map<String, dynamic>.from(item),
          ),
        )
        .toList();
  }
}