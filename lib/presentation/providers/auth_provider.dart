import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/user_model.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/user_repository.dart';
import '../../services/auth_service.dart';
import '../../services/storage_service.dart';
import '../../core/utils/utils.dart';

// Service Providers
final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService();
});

final storageServiceProvider = Provider<StorageService>((ref) {
  return StorageService();
});

// Repository Providers
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final authService = ref.watch(authServiceProvider);
  return AuthRepository(authService: authService);
});

final userRepositoryProvider = Provider<UserRepository>((ref) {
  final authService = ref.watch(authServiceProvider);
  final storageService = ref.watch(storageServiceProvider);
  return UserRepository(
    authService: authService,
    storageService: storageService,
  );
});

// Auth State Provider
class AuthState {
  final bool isLoading;
  final UserModel? user;
  final String? error;
  final bool isAuthenticated;

  AuthState({
    this.isLoading = false,
    this.user,
    this.error,
    this.isAuthenticated = false,
  });

  AuthState copyWith({
    bool? isLoading,
    UserModel? user,
    String? error,
    bool? isAuthenticated,
  }) {
    return AuthState(
      isLoading: isLoading ?? this.isLoading,
      user: user ?? this.user,
      error: error ?? this.error,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  final AuthRepository _authRepository;
  final UserRepository _userRepository;

  AuthNotifier({
    required AuthRepository authRepository,
    required UserRepository userRepository,
  })  : _authRepository = authRepository,
        _userRepository = userRepository,
        super(AuthState());

  Future<void> signup({
    required String email,
    required String password,
    required String name,
    required String phone,
    required String role,
  }) async {
    try {
      state = state.copyWith(isLoading: true, error: null);

      final userModel = await _authRepository.signUp(
        email: email,
        password: password,
        name: name,
        phone: phone,
        role: role,
      );

      state = state.copyWith(
        isLoading: false,
        user: userModel,
        isAuthenticated: userModel != null,
      );

      LoggerUtils.info('Signup completed successfully');
    } catch (e) {
      LoggerUtils.error('Signup error', e);
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> login({required String email, required String password}) async {
    try {
      state = state.copyWith(isLoading: true, error: null);

      final userModel = await _authRepository.login(
        email: email,
        password: password,
      );

      state = state.copyWith(
        isLoading: false,
        user: userModel,
        isAuthenticated: userModel != null,
      );

      LoggerUtils.info('Login completed successfully');
    } catch (e) {
      LoggerUtils.error('Login error', e);
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> logout() async {
    try {
      state = state.copyWith(isLoading: true, error: null);
      await _authRepository.logout();
      state = AuthState();
      LoggerUtils.info('Logout completed');
    } catch (e) {
      LoggerUtils.error('Logout error', e);
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> sendPasswordResetEmail(String email) async {
    try {
      state = state.copyWith(isLoading: true, error: null);
      await _authRepository.sendPasswordResetEmail(email);
      state = state.copyWith(isLoading: false);
      LoggerUtils.info('Password reset email sent');
    } catch (e) {
      LoggerUtils.error('Password reset error', e);
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  void clearError() {
    state = state.copyWith(error: null);
  }
}

final authNotifierProvider = StateNotifierProvider<AuthNotifier, AuthState>((
  ref,
) {
  final authRepository = ref.watch(authRepositoryProvider);
  final userRepository = ref.watch(userRepositoryProvider);

  return AuthNotifier(
    authRepository: authRepository,
    userRepository: userRepository,
  );
});

// Auth state stream
final authStateStreamProvider = StreamProvider<bool>((ref) {
  final authRepository = ref.watch(authRepositoryProvider);
  return authRepository.authStateStream;
});

// Current user UID
final currentUserUIDProvider = Provider<String?>((ref) {
  final authRepository = ref.watch(authRepositoryProvider);
  return authRepository.currentUserUID;
});

// Current user profile
final currentUserProvider = FutureProvider<UserModel?>((ref) async {
  final authRepository = ref.watch(authRepositoryProvider);
  return authRepository.getCurrentUserProfile();
});

// User profile stream
final userProfileStreamProvider = StreamProvider.family<UserModel?, String>((
  ref,
  uid,
) {
  final userRepository = ref.watch(userRepositoryProvider);
  return userRepository.streamUserProfile(uid);
});
