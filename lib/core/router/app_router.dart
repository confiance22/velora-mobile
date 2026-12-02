import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:velora_app/core/screens/not_found_screen.dart';
import 'package:velora_app/core/utils/motion.dart';
import 'package:velora_app/features/auth/presentation/screens/login_screen.dart';
import 'package:velora_app/features/auth/presentation/screens/register_screen.dart';
import 'package:velora_app/features/booking/presentation/screens/booking_screen.dart';
import 'package:velora_app/features/booking/presentation/screens/rentals_screen.dart';
import 'package:velora_app/features/fleet/presentation/screens/bike_detail_screen.dart';
import 'package:velora_app/features/fleet/presentation/screens/fleet_screen.dart';
import 'package:velora_app/features/home/presentation/screens/home_screen.dart';
import 'package:velora_app/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:velora_app/features/onboarding/presentation/screens/splash_screen.dart';
import 'package:velora_app/features/profile/presentation/screens/profile_screen.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/',
  debugLogDiagnostics: false,
  routes: <RouteBase>[
    GoRoute(
      path: '/',
      name: 'splash',
      pageBuilder: (context, state) =>
          _fadePage(context, state, const SplashScreen()),
    ),
    GoRoute(
      path: '/onboarding',
      name: 'onboarding',
      pageBuilder: (context, state) =>
          _fadePage(context, state, const OnboardingScreen()),
    ),
    GoRoute(
      path: '/login',
      name: 'login',
      pageBuilder: (context, state) =>
          _fadePage(context, state, const LoginScreen()),
    ),
    GoRoute(
      path: '/register',
      name: 'register',
      pageBuilder: (context, state) =>
          _fadePage(context, state, const RegisterScreen()),
    ),
    GoRoute(
      path: '/home',
      name: 'home',
      pageBuilder: (context, state) =>
          _fadePage(context, state, const HomeScreen()),
    ),
    GoRoute(
      path: '/fleet',
      name: 'fleet',
      pageBuilder: (context, state) =>
          _fadePage(context, state, const FleetScreen()),
    ),
    GoRoute(
      path: '/bike/:id',
      name: 'bike-detail',
      pageBuilder: (context, state) {
        final id = int.tryParse(state.pathParameters['id'] ?? '') ?? 0;
        return _fadePage(
          context,
          state,
          id <= 0 ? const NotFoundScreen() : BikeDetailScreen(bikeId: id),
        );
      },
    ),
    GoRoute(
      path: '/book/:id',
      name: 'book',
      pageBuilder: (context, state) {
        final id = int.tryParse(state.pathParameters['id'] ?? '') ?? 0;
        return _fadePage(
          context,
          state,
          id <= 0 ? const NotFoundScreen() : BookingScreen(bikeId: id),
        );
      },
    ),
    GoRoute(
      path: '/rentals',
      name: 'rentals',
      pageBuilder: (context, state) =>
          _fadePage(context, state, const RentalsScreen()),
    ),
    GoRoute(
      path: '/profile',
      name: 'profile',
      pageBuilder: (context, state) =>
          _fadePage(context, state, const ProfileScreen()),
    ),
    GoRoute(
      path: '/404',
      name: 'not-found',
      pageBuilder: (context, state) =>
          _fadePage(context, state, NotFoundScreen(path: state.uri.toString())),
    ),
  ],
  errorPageBuilder: (context, state) =>
      _fadePage(context, state, NotFoundScreen(path: state.uri.toString())),
);

CustomTransitionPage<void> _fadePage(
  BuildContext context,
  GoRouterState state,
  Widget child,
) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    opaque: true,
    transitionDuration: VelMotion.standard,
    reverseTransitionDuration: VelMotion.fast,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      if (VelMotion.reduced(context)) return child;
      final fade = CurvedAnimation(parent: animation, curve: VelMotion.curve);
      final scale = Tween<double>(begin: 0.985, end: 1).animate(fade);
      return FadeTransition(
        opacity: fade,
        child: ScaleTransition(scale: scale, child: child),
      );
    },
  );
}

void goToLogin() {
  try {
    if (appRouter.state.matchedLocation != '/login') {
      appRouter.go('/login');
    }
  } catch (_) {
    // The router is not mounted yet during the first frames; the auth controller
    // still clears the token, and the splash screen routes to login.
  }
}
