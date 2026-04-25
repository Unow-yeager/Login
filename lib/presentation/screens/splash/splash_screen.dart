import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:project_og/routes/app_routes.dart';
import 'package:project_og/presentation/providers/auth_provider.dart';
import 'package:project_og/core/constants/app_constants.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _checkAuthState();
  }

  void _initializeAnimations() {
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    _scaleAnimation = Tween<double>(begin: 0.5, end: 1).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutBack),
    );

    _animationController.forward();
  }

  void _checkAuthState() {
    // Timeout after 5 seconds - will navigate even if Firebase is down
    Future.delayed(const Duration(seconds: 5), () {
      if (mounted) {
        context.go(AppRoutes.onboarding);
      }
    });

    // Try to read auth state - will catch if Firebase isn't available
    try {
      final authState = ref.read(authStateStreamProvider);
      authState.when(
        data: (isAuthenticated) {
          if (isAuthenticated && mounted) {
            // User is logged in, get user profile and navigate to appropriate dashboard
            ref.read(currentUserProvider).when(
                  data: (user) {
                    if (mounted && user != null) {
                      final role = user.userRole;
                      if (role == UserRole.admin) {
                        context.go(AppRoutes.adminDashboard);
                      } else {
                        context.go(AppRoutes.publicDashboard);
                      }
                    }
                  },
                  loading: () {},
                  error: (err, stack) {},
                );
          } else if (mounted) {
            // Not authenticated, go to onboarding/login
            context.go(AppRoutes.onboarding);
          }
        },
        loading: () {
          // Loading, keep on splash screen
        },
        error: (err, stack) {
          // Firebase error or not available - go to onboarding
          if (mounted) {
            context.go(AppRoutes.onboarding);
          }
        },
      );
    } catch (e) {
      // Firebase not available - go to onboarding
      if (mounted) {
        Future.delayed(const Duration(milliseconds: 100), () {
          if (mounted) {
            context.go(AppRoutes.onboarding);
          }
        });
      }
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: ScaleTransition(
          scale: _scaleAnimation,
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // App Logo/Icon
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: Colors.blue,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Center(
                    child: Text(
                      'OG',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 48,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                // App Title
                const Text(
                  AppConstants.appName,
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 8),
                // Subtitle
                const Text(
                  'Political & Public Platform',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 48),
                // Loading Animation
                SizedBox(
                  width: 48,
                  height: 48,
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(
                      Colors.blue.shade400,
                    ),
                    strokeWidth: 3,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Loading...',
                  style: TextStyle(fontSize: 14, color: Colors.grey),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
