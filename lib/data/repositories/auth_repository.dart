import '../models/user_model.dart';
import '../../services/auth_service.dart';
import '../../core/errors/exceptions.dart';
import '../../core/utils/utils.dart';
import '../../core/constants/app_constants.dart';

class AuthRepository {
  final AuthService _authService;

  AuthRepository({required AuthService authService})
    : _authService = authService;

  Future<UserModel?> signUp({
    required String email,
    required String password,
    required String name,
    required String phone,
    required String role,
  }) async {
    try {
      LoggerUtils.info('AuthRepository: Starting signup');

      // Validate inputs
      if (!ValidationUtils.isValidEmail(email)) {
        throw ValidationException(
          message: 'Invalid email address',
          code: 'invalid-email',
        );
      }

      if (!ValidationUtils.isValidPassword(password)) {
        throw ValidationException(
          message: 'Password is too short',
          code: 'weak-password',
        );
      }

      if (!ValidationUtils.isValidName(name)) {
        throw ValidationException(
          message: 'Invalid name',
          code: 'invalid-name',
        );
      }

      if (!ValidationUtils.isValidPhone(phone)) {
        throw ValidationException(
          message: 'Invalid phone number',
          code: 'invalid-phone',
        );
      }

      await _authService.signUpWithEmail(
        email: email,
        password: password,
        name: name,
        phone: phone,
        role: role,
      );

      // Fetch the created user profile
      final userProfile = await _authService.getUserProfile(
        _authService.currentUserUID!,
      );
      LoggerUtils.info('AuthRepository: Signup completed');

      return userProfile;
    } catch (e) {
      LoggerUtils.error('AuthRepository signup error', e);
      rethrow;
    }
  }

  Future<UserModel?> login({
    required String email,
    required String password,
  }) async {
    try {
      LoggerUtils.info('AuthRepository: Starting login');

      // Validate inputs
      if (!ValidationUtils.isValidEmail(email)) {
        throw ValidationException(
          message: 'Invalid email address',
          code: 'invalid-email',
        );
      }

      if (password.isEmpty) {
        throw ValidationException(
          message: 'Password is required',
          code: 'empty-password',
        );
      }

      await _authService.loginWithEmail(email: email, password: password);

      final userProfile = await _authService.getUserProfile(
        _authService.currentUserUID!,
      );
      LoggerUtils.info('AuthRepository: Login completed');

      return userProfile;
    } catch (e) {
      LoggerUtils.error('AuthRepository login error', e);
      rethrow;
    }
  }

  Future<void> logout() async {
    try {
      LoggerUtils.info('AuthRepository: Logging out');
      await _authService.logout();
      LoggerUtils.info('AuthRepository: Logout completed');
    } catch (e) {
      LoggerUtils.error('AuthRepository logout error', e);
      rethrow;
    }
  }

  Future<void> sendPasswordResetEmail(String email) async {
    try {
      if (!ValidationUtils.isValidEmail(email)) {
        throw ValidationException(
          message: 'Invalid email address',
          code: 'invalid-email',
        );
      }

      await _authService.sendPasswordResetEmail(email);
    } catch (e) {
      LoggerUtils.error('AuthRepository send reset email error', e);
      rethrow;
    }
  }

  Stream<UserModel?> getUserProfileStream(String uid) {
    return _authService.streamUserProfile(uid);
  }

  Stream<bool> get authStateStream =>
      _authService.authStateChanges.map((user) => user != null);

  bool get isAuthenticated => _authService.isAuthenticated;

  String? get currentUserUID => _authService.currentUserUID;

  Future<UserModel?> getCurrentUserProfile() async {
    if (_authService.currentUserUID == null) return null;
    return _authService.getUserProfile(_authService.currentUserUID!);
  }
}
