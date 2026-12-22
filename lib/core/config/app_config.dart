import 'package:flutter_dotenv/flutter_dotenv.dart';

class AppConfig {
  final String supabaseUrl;
  final String supabaseAnonKey;

  const AppConfig({
    required this.supabaseUrl,
    required this.supabaseAnonKey,
  });

  static Future<AppConfig> load({String fileName = '.env'}) async {
    await dotenv.load(fileName: fileName);

    final url = dotenv.env['SUPABASE_URL']?.trim() ?? '';
    final anonKey = dotenv.env['SUPABASE_ANON_KEY']?.trim() ?? '';

    if (url.isEmpty || anonKey.isEmpty) {
      throw StateError(
        'Variables manquantes dans $fileName : SUPABASE_URL et SUPABASE_ANON_KEY sont requis.',
      );
    }

    return AppConfig(
      supabaseUrl: url,
      supabaseAnonKey: anonKey,
    );
  }
}