import 'package:go_router/go_router.dart';

import 'package:velora_app/core/screens/not_found_screen.dart';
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
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      path: '/onboarding',
      name: 'onboarding',
      builder: (context, state) => const OnboardingScreen(),
    ),
    GoRoute(
      path: '/login',
      name: 'login',
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: '/register',
      name: 'register',
      builder: (context, state) => const RegisterScreen(),
    ),
    GoRoute(
      path: '/home',
      name: 'home',
      builder: (context, state) => const HomeScreen(),
    ),
    GoRoute(
      path: '/fleet',
      name: 'fleet',
      builder: (context, state) => const FleetScreen(),
    ),
    GoRoute(
      path: '/bike/:id',
      name: 'bike-detail',
      builder: (context, state) {
        final id = int.tryParse(state.pathParameters['id'] ?? '') ?? 0;
        if (id <= 0) return const NotFoundScreen();
        return BikeDetailScreen(bikeId: id);
      },
    ),
    GoRoute(
      path: '/book/:id',
      name: 'book',
      builder: (context, state) {
        final id = int.tryParse(state.pathParameters['id'] ?? '') ?? 0;
        if (id <= 0) return const NotFoundScreen();
        return BookingScreen(bikeId: id);
      },
    ),
    GoRoute(
      path: '/rentals',
      name: 'rentals',
      builder: (context, state) => const RentalsScreen(),
    ),
    GoRoute(
      path: '/profile',
      name: 'profile',
      builder: (context, state) => const ProfileScreen(),
    ),
    GoRoute(
      path: '/404',
      name: 'not-found',
      builder: (context, state) => NotFoundScreen(path: state.uri.toString()),
    ),
  ],
  errorBuilder: (context, state) => NotFoundScreen(path: state.uri.toString()),
);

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
