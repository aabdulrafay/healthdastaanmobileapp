import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:healthdastaan/features/auth/presentation/forgot_password_screen.dart';
import 'package:healthdastaan/features/auth/presentation/login_screen.dart';
import 'package:healthdastaan/features/auth/presentation/register_practitioner_screen.dart';
import 'package:healthdastaan/features/auth/presentation/register_screen.dart';
import 'package:healthdastaan/features/auth/presentation/reset_password_screen.dart';
import 'package:healthdastaan/features/auth/presentation/verify_otp_screen.dart';
import 'package:healthdastaan/features/home/presentation/book_of_life_tab_screen.dart';
import 'package:healthdastaan/features/home/presentation/doctors_tab_screen.dart';
import 'package:healthdastaan/features/home/presentation/home_shell_screen.dart';
import 'package:healthdastaan/features/home/presentation/home_tab_screen.dart';
import 'package:healthdastaan/features/home/presentation/mental_health_tab_screen.dart';
import 'package:healthdastaan/features/home/presentation/profile_tab_screen.dart';
import 'package:healthdastaan/features/status/presentation/status_screen.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'rootNav');

/// Provider for application routing managed by GoRouter.
final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/home',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return HomeShellScreen(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                name: 'home',
                builder: (context, state) => const HomeTabScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/book-of-life',
                name: 'bookOfLife',
                builder: (context, state) => const BookOfLifeTabScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/mental-health',
                name: 'mentalHealth',
                builder: (context, state) => const MentalHealthTabScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/doctors',
                name: 'doctors',
                builder: (context, state) => const DoctorsTabScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                name: 'profile',
                builder: (context, state) => const ProfileTabScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/status',
        name: 'status',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const StatusScreen(),
      ),
      GoRoute(
        path: '/auth/login',
        name: 'login',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/auth/register',
        name: 'register',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/auth/register-practitioner',
        name: 'registerPractitioner',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const RegisterPractitionerScreen(),
      ),
      GoRoute(
        path: '/auth/forgot-password',
        name: 'forgotPassword',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final identifier = state.uri.queryParameters['identifier'];
          return ForgotPasswordScreen(initialIdentifier: identifier);
        },
      ),
      GoRoute(
        path: '/auth/reset-password',
        name: 'resetPassword',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final userId = state.uri.queryParameters['userId'];
          final identifier = state.uri.queryParameters['identifier'];
          return ResetPasswordScreen(
            userId: userId,
            identifier: identifier,
          );
        },
      ),
      GoRoute(
        path: '/auth/verify-otp',
        name: 'verifyOtp',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final userId = state.uri.queryParameters['userId'];
          final identifier = state.uri.queryParameters['identifier'];
          return VerifyOtpScreen(
            userId: userId,
            identifier: identifier,
          );
        },
      ),
    ],
  );
});
