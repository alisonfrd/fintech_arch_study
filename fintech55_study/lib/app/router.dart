import 'package:fintech55_study/features/auth/presentation/session_viewmodel.dart';
import 'package:fintech55_study/features/transactions/presentation/transaction_page.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/observability/analytics.dart';
import '../features/auth/presentation/dashboard_page.dart';
import '../features/auth/presentation/login_page.dart';

GoRouter createRouter({
  required SessionViewmodel session,
  required AnalyticsService analytics,
}) {
  return GoRouter(
    initialLocation: '/dashboard',
    refreshListenable: session,
    redirect: (context, state) {
      if (!session.initialized) return '/splash';

      final loggedIn = session.isAuthenticated;
      final isLoggingIn = state.matchedLocation == '/login';

      if (!loggedIn && !isLoggingIn) return '/login';
      if (loggedIn && isLoggingIn) return '/dashboard';

      return null;
    },
    observers: [_AnalyticsRouteObserver(analytics)],
    routes: [
      GoRoute(path: '/login', builder: (context, state) => const LoginPage()),
      GoRoute(
        path: '/dashboard',
        builder: (context, state) => const DashboardPage(),
      ),
      GoRoute(
        path: '/transactions',
        builder: (context, state) => const TransactionPage(),
      ),
    ],
  );
}

class _AnalyticsRouteObserver extends NavigatorObserver {
  _AnalyticsRouteObserver(this._analytics);
  final AnalyticsService _analytics;

  void _log(Route<dynamic> route) {
    final name = route.settings.name ?? route.toString();
    _analytics.logEvent(name);
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    final name = route.settings.name ?? route.settings.name ?? route.toString();
    _analytics.logScreenView(name);

    super.didPush(route, previousRoute);
  }

  @override
  void didReplace({Route? newRoute, Route? oldRoute}) {
    if (newRoute != null) _log(newRoute);
    super.didReplace(newRoute: newRoute, oldRoute: oldRoute);
  }
}
