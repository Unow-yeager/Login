import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/errors/exceptions.dart';
import '../../core/utils/utils.dart';
import '../../data/models/user_model.dart';
import '../../core/constants/app_constants.dart';

class AuthService {
  final FirebaseAuth _firebaseAuth;
  final FirebaseFirestore _firestore;

  AuthService({FirebaseAuth? firebaseAuth, FirebaseFirestore? firestore})
      : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  // Get current user
  User? get currentUser => _firebaseAuth.currentUser;

  Stream<User?> get authStateChanges => _firebaseAuth.authStateChanges();

  // Sign up with email and password
  Future<UserCredential> signUpWithEmail({
    required String email,
    required String password,
    required String name,
    required String phone,
    required String role,
  }) async {
    try {
      LoggerUtils.info('Starting sign up process for $email');

      // Check if user already exists
      final methods = await _firebaseAuth.fetchSignInMethodsForEmail(email);
      if (methods.isNotEmpty) {
        throw AuthenticationException(
          message: 'User with this email already exists',
          code: 'user-already-exists',
        );
      }

      // Create user account
      final userCredential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = userCredential.user;
      if (user == null) {
        throw AuthenticationException(
          message: 'Failed to create user account',
          code: 'user-creation-failed',
        );
      }

      LoggerUtils.info('User account created: ${user.uid}');

      // Generate unique user ID
      final userId = await IdGenerator.generateUniqueUserId(
        UserRoleHelper.fromString(role),
        firestore: _firestore,
      );

      // Create user profile in Firestore
      final userModel = UserModel(
        uid: user.uid,
        email: email,
        name: name,
        phone: phone,
        role: role,
        userId: userId,
        createdAt: DateTime.now(),
        isEmailVerified: false,
      );

      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(user.uid)
          .set(userModel.toMap());

      LoggerUtils.info('User profile created in Firestore');

      // Send email verification
      await user.sendEmailVerification();
      LoggerUtils.info('Email verification sent');

      return userCredential;
    } on FirebaseAuthException catch (e) {
      LoggerUtils.error('Firebase auth error during signup: ${e.message}', e);
      throw AuthenticationException(
        message: _getAuthErrorMessage(e.code),
        code: e.code,
      );
    } catch (e, stackTrace) {
      LoggerUtils.error('Error during signup', e, stackTrace);
      if (e is AppException) rethrow;
      throw AuthenticationException(message: 'Failed to create account');
    }
  }

  // Login with email and password
  Future<UserCredential> loginWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      LoggerUtils.info('Starting login process for $email');

      final userCredential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      LoggerUtils.info('Login successful for ${userCredential.user?.uid}');

      return userCredential;
    } on FirebaseAuthException catch (e) {
      LoggerUtils.error('Firebase auth error during login: ${e.message}', e);
      throw AuthenticationException(
        message: _getAuthErrorMessage(e.code),
        code: e.code,
      );
    } catch (e, stackTrace) {
      LoggerUtils.error('Error during login', e, stackTrace);
      if (e is AppException) rethrow;
      throw AuthenticationException(message: 'Failed to login');
    }
  }

  // Logout
  Future<void> logout() async {
    try {
      LoggerUtils.info('Logging out user');
      await _firebaseAuth.signOut();
      LoggerUtils.info('Logout successful');
    } catch (e, stackTrace) {
      LoggerUtils.error('Error during logout', e, stackTrace);
      throw AuthenticationException(message: 'Failed to logout');
    }
  }

  // Password reset
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      LoggerUtils.info('Sending password reset email to $email');
      await _firebaseAuth.sendPasswordResetEmail(email: email);
      LoggerUtils.info('Password reset email sent');
    } on FirebaseAuthException catch (e) {
      LoggerUtils.error('Firebase auth error: ${e.message}', e);
      throw AuthenticationException(
        message: _getAuthErrorMessage(e.code),
        code: e.code,
      );
    } catch (e, stackTrace) {
      LoggerUtils.error('Error sending password reset email', e, stackTrace);
      throw AuthenticationException(
        message: 'Failed to send password reset email',
      );
    }
  }

  // Get user profile
  Future<UserModel?> getUserProfile(String uid) async {
    try {
      LoggerUtils.info('Fetching user profile for $uid');

      final doc = await _firestore
          .collection(AppConstants.usersCollection)
          .doc(uid)
          .get();

      if (!doc.exists) {
        LoggerUtils.warning('User document not found for $uid');
        return null;
      }

      final userModel = UserModel.fromFirestore(doc);
      LoggerUtils.info('User profile fetched successfully');

      return userModel;
    } catch (e, stackTrace) {
      LoggerUtils.error('Error fetching user profile', e, stackTrace);
      throw DatabaseException(message: 'Failed to fetch user profile');
    }
  }

  // Update user profile
  Future<void> updateUserProfile({
    required String uid,
    required Map<String, dynamic> updates,
  }) async {
    try {
      LoggerUtils.info('Updating user profile for $uid');

      updates['updatedAt'] = Timestamp.now();

      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(uid)
          .update(updates);

      LoggerUtils.info('User profile updated successfully');
    } catch (e, stackTrace) {
      LoggerUtils.error('Error updating user profile', e, stackTrace);
      throw DatabaseException(message: 'Failed to update user profile');
    }
  }

  // Stream user profile
  Stream<UserModel?> streamUserProfile(String uid) {
    return _firestore
        .collection(AppConstants.usersCollection)
        .doc(uid)
        .snapshots()
        .map((doc) {
      if (!doc.exists) return null;
      return UserModel.fromFirestore(doc);
    }).handleError((e) {
      LoggerUtils.error('Error streaming user profile', e);
    });
  }

  // Helper: Get auth error message
  String _getAuthErrorMessage(String code) {
    switch (code) {
      case 'invalid-email':
        return 'The email address is invalid';
      case 'user-disabled':
        return 'This user account has been disabled';
      case 'user-not-found':
        return 'No user found with this email';
      case 'wrong-password':
        return 'Invalid password';
      case 'email-already-in-use':
        return 'Email is already in use';
      case 'operation-not-allowed':
        return 'This operation is not allowed';
      case 'weak-password':
        return 'The password is too weak';
      case 'too-many-requests':
        return 'Too many login attempts. Please try again later';
      default:
        return 'Authentication error occurred';
    }
  }

  // Check if user is authenticated
  bool get isAuthenticated => currentUser != null;

  // Get current user UID
  String? get currentUserUID => currentUser?.uid;

  // Check if email is verified
  bool get isEmailVerified => currentUser?.emailVerified ?? false;

  // Reload user
  Future<void> reloadUser() async {
    try {
      await currentUser?.reload();
    } catch (e) {
      LoggerUtils.error('Error reloading user', e);
    }
  }
}
