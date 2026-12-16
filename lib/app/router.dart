import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../domain/models/business_profile.dart';
import '../features/dashboard/screens/dashboard_screen.dart';
import '../features/onboarding/providers/profile_providers.dart';
import '../features/onboarding/screens/onboarding_screen.dart';
import '../features/settings/screens/profile_edit_screen.dart';
import '../features/settings/screens/settings_screen.dart';
import '../features/transactions/screens/transactions_screen.dart';
import 'routes.dart';
import 'splash_screen.dart';

export 'routes.dart';

/// Where the app may go, based on the business profile.
enum ProfileGate {
  /// Profile not read yet (or reading failed): stay on the splash screen.
  loading,

  /// No profile saved: onboarding only.
  needsOnboarding,

  /// Profile saved: the main app.
  ready,
}

ProfileGate profileGateOf(AsyncValue<BusinessProfile?> profile) {
  if (!profile.hasValue) return ProfileGate.loading;
  return profile.value == null
      ? ProfileGate.needsOnboarding
      : ProfileGate.ready;
}

/// Redirect rule for go_router. Returns null to stay on [location].
String? redirectFor(ProfileGate gate, String location) {
  switch (gate) {
    case ProfileGate.loading:
      return location == AppRoutes.splash ? null : AppRoutes.splash;
    case ProfileGate.needsOnboarding:
      return location == AppRoutes.onboarding ? null : AppRoutes.onboarding;
    case ProfileGate.ready:
      return location == AppRoutes.splash || location == AppRoutes.onboarding
          ? AppRoutes.dashboard
          : null;
  }
}

/// The app router: splash, onboarding, and a bottom navigation shell with
/// three tabs. Re-runs the redirect only when the [ProfileGate] changes, so
/// editing an existing profile does not disturb the navigation stack.
final appRouterProvider = Provider<GoRouter>((ref) {
  final gate = ValueNotifier<ProfileGate>(ProfileGate.loading);
  ref.listen(
    currentProfileProvider,
    (_, next) => gate.value = profileGateOf(next),
    fireImmediately: true,
  );

  final rootNavigatorKey = GlobalKey<NavigatorState>();
  final router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: AppRoutes.splash,
    refreshListenable: gate,
    redirect: (context, state) =>
        redirectFor(gate.value, state.matchedLocation),
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (context, state) => const OnboardingScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.dashboard,
                builder: (context, state) => const DashboardScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.transactions,
                builder: (context, state) => const TransactionsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.settings,
                builder: (context, state) => const SettingsScreen(),
                routes: [
                  GoRoute(
                    path: 'profile',
                    // Full screen, above the bottom navigation bar.
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) => const ProfileEditScreen(),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
  ref.onDispose(() {
    router.dispose();
    gate.dispose();
  });
  return router;
});

/// Scaffold with the bottom navigation bar that hosts the tab branches.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (index) => navigationShell.goBranch(
          index,
          // Tapping the active tab again returns to its first page.
          initialLocation: index == navigationShell.currentIndex,
        ),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: 'Transaksi',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Pengaturan',
          ),
        ],
      ),
    );
  }
}
