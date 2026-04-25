import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:project_og/data/models/user_model.dart';
import 'package:project_og/core/constants/app_constants.dart';
import 'package:project_og/presentation/screens/splash/splash_screen.dart';
import 'package:project_og/presentation/screens/onboarding/onboarding_screen.dart';
import 'package:project_og/presentation/screens/auth/login_screen.dart';
import 'package:project_og/presentation/screens/auth/signup_screen.dart';
import 'package:project_og/presentation/screens/role/role_selection_screen.dart';
import 'package:project_og/presentation/screens/dashboard/public_dashboard.dart';
import 'package:project_og/presentation/screens/dashboard/admin_dashboard.dart';

class AppRoutes {
  static const String splash = '/splash';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String signup = '/signup';
  static const String roleSelection = '/role-selection';
  static const String publicDashboard = '/public-dashboard';
  static const String adminDashboard = '/admin-dashboard';
  static const String root = '/';
}

class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: AppRoutes.splash,
    redirect: _redirect,
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.signup,
        builder: (context, state) => const SignupScreen(),
      ),
      GoRoute(
        path: AppRoutes.roleSelection,
        builder: (context, state) => const RoleSelectionScreen(),
      ),
      GoRoute(
        path: AppRoutes.publicDashboard,
        builder: (context, state) => const PublicDashboard(),
      ),
      GoRoute(
        path: AppRoutes.adminDashboard,
        builder: (context, state) => const AdminDashboard(),
      ),
    ],
  );

  static String? _redirect(BuildContext context, GoRouterState state) {
    // Implement redirect logic if needed
    return null;
  }

  static Future<String?> getInitialRoute(UserModel? user) async {
    // If no user logged in
    if (user == null) {
      return AppRoutes.splash;
    }

    // Navigate based on role
    final role = UserRoleHelper.fromString(user.role);
    if (role == UserRole.admin) {
      return AppRoutes.adminDashboard;
    } else {
      return AppRoutes.publicDashboard;
    }
  }
}
