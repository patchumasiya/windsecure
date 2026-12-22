import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:windsecure/core/config/app_config.dart';
import 'package:windsecure/core/routing/app_router.dart';
import 'package:windsecure/core/service_locator.dart';
import 'package:windsecure/features/viewmodel/scanner_view_model.dart';
import 'package:windsecure/features/viewmodel/sync_view_model.dart';
import 'package:windsecure/ui/scanner/scanner_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final config = await AppConfig.load();

  await Supabase.initialize(
    url: config.supabaseUrl,
    publishableKey: config.supabaseAnonKey,
  );

  await setupServiceLocator(supabaseClient: Supabase.instance.client);

  runApp(const WindSecureApp());
}

class WindSecureApp extends StatefulWidget {
  const WindSecureApp({super.key});

  @override
  State<WindSecureApp> createState() => _WindSecureAppState();
}

class _WindSecureAppState extends State<WindSecureApp> {
  late final SyncViewModel _syncViewModel;
  late final ScannerViewModel _scannerViewModel;
  late final router = createAppRouter(
    scannerBuilder: (_, _) => const ScannerScreen(),
  );

  @override
  void initState() {
    super.initState();
    _syncViewModel = getIt<SyncViewModel>()..loadLocalState();
    _scannerViewModel = getIt<ScannerViewModel>();
  }

  @override
  void dispose() {
    _syncViewModel.dispose();
    _scannerViewModel.dispose();
    router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<SyncViewModel>.value(value: _syncViewModel),
        ChangeNotifierProvider<ScannerViewModel>.value(value: _scannerViewModel),
      ],
      child: MaterialApp.router(
        title: 'WindSecure Scanner',
        debugShowCheckedModeBanner: false,
        routerConfig: router,
      ),
    );
  }
}