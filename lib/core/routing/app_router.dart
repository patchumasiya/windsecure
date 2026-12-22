import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

abstract class AppRoutes {
  static const String scanner = '/scanner';
  static const String generator = '/generator';
}

GoRouter createAppRouter({
  required Widget Function(BuildContext context, GoRouterState state)
      scannerBuilder,
  Widget Function(BuildContext context, GoRouterState state)? generatorBuilder,
}) {
  return GoRouter(
    initialLocation: AppRoutes.scanner,
    routes: [
      GoRoute(
        path: AppRoutes.scanner,
        builder: scannerBuilder,
      ),
      if (generatorBuilder != null)
        GoRoute(
          path: AppRoutes.generator,
          builder: generatorBuilder,
        ),
    ],
  );
}