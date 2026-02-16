import 'package:fintech55_study/app/router.dart';
import 'package:fintech55_study/core/observability/analytics.dart';
import 'package:fintech55_study/features/auth/presentation/session_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class FintechApp extends StatelessWidget {
  const FintechApp({super.key});

  @override
  Widget build(BuildContext context) {
    final session = context.read<SessionViewmodel>();
    final analytics = context.read<AnalyticsService>();

    final router = createRouter(analytics: analytics, session: session);
    return MaterialApp.router(
      title: "Fintech Study",
      theme: ThemeData(colorSchemeSeed: Colors.green, useMaterial3: true),
      routerConfig: router,
    );
  }
}
