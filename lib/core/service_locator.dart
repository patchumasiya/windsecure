import 'package:get_it/get_it.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:windsecure/core/database/app_database.dart';
import 'package:windsecure/features/viewmodel/scanner_view_model.dart';
import 'package:windsecure/features/viewmodel/sync_view_model.dart';
import '../../features/scanner/data/datasources/local_signature_datasource.dart';
import '../../features/scanner/data/datasources/remote_signature_datasource.dart';
import '../../features/scanner/data/repositories/scan_repository_impl.dart';
import '../../features/scanner/data/repositories/signature_repository_impl.dart';
import '../../features/scanner/domain/repositories/scan_repository.dart';
import '../../features/scanner/domain/repositories/signature_repository.dart';

final GetIt getIt = GetIt.instance;

Future<void> setupServiceLocator({
  required SupabaseClient supabaseClient,
}) async {
  if (!getIt.isRegistered<SupabaseClient>()) {
    getIt.registerLazySingleton<SupabaseClient>(() => supabaseClient);
  }

  if (!getIt.isRegistered<AppDatabase>()) {
    getIt.registerLazySingleton<AppDatabase>(() => AppDatabase());
  }

  if (!getIt.isRegistered<LocalSignatureDataSource>()) {
    getIt.registerLazySingleton<LocalSignatureDataSource>(
      () => LocalSignatureDataSourceImpl(getIt<AppDatabase>()),
    );
  }

  if (!getIt.isRegistered<RemoteSignatureDataSource>()) {
    getIt.registerLazySingleton<RemoteSignatureDataSource>(
      () => RemoteSignatureDataSourceImpl(getIt<SupabaseClient>()),
    );
  }

  if (!getIt.isRegistered<SignatureRepository>()) {
    getIt.registerLazySingleton<SignatureRepository>(
      () => SignatureRepositoryImpl(
        remoteDataSource: getIt<RemoteSignatureDataSource>(),
        localDataSource: getIt<LocalSignatureDataSource>(),
      ),
    );
  }

  if (!getIt.isRegistered<ScanRepository>()) {
    getIt.registerLazySingleton<ScanRepository>(
      () => const ScanRepositoryImpl(),
    );
  }

  if (!getIt.isRegistered<SyncViewModel>()) {
    getIt.registerFactory<SyncViewModel>(
      () => SyncViewModel(getIt<SignatureRepository>()),
    );
  }

  if (!getIt.isRegistered<ScannerViewModel>()) {
    getIt.registerFactory<ScannerViewModel>(
      () => ScannerViewModel(getIt<ScanRepository>()),
    );
  }
}