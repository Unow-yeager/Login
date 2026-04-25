import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import '../../services/auth_service.dart';
import '../../services/storage_service.dart';
import '../../core/errors/exceptions.dart';
import '../../core/utils/utils.dart';
import '../../core/constants/app_constants.dart';

class UserRepository {
  final AuthService _authService;
  final StorageService _storageService;
  final FirebaseFirestore _firestore;

  UserRepository({
    required AuthService authService,
    required StorageService storageService,
    FirebaseFirestore? firestore,
  })  : _authService = authService,
        _storageService = storageService,
        _firestore = firestore ?? FirebaseFirestore.instance;

  // Update user profile
  Future<void> updateUserProfile({
    required String uid,
    String? name,
    String? phone,
    String? district,
  }) async {
    try {
      LoggerUtils.info('UserRepository: Updating user profile for $uid');

      final updates = <String, dynamic>{};

      if (name != null && name.isNotEmpty) {
        if (!ValidationUtils.isValidName(name)) {
          throw ValidationException(
            message: 'Invalid name',
            code: 'invalid-name',
          );
        }
        updates['name'] = name;
      }

      if (phone != null && phone.isNotEmpty) {
        if (!ValidationUtils.isValidPhone(phone)) {
          throw ValidationException(
            message: 'Invalid phone number',
            code: 'invalid-phone',
          );
        }
        updates['phone'] = phone;
      }

      if (district != null && district.isNotEmpty) {
        updates['district'] = district;
      }

      if (updates.isEmpty) return;

      await _authService.updateUserProfile(uid: uid, updates: updates);
      LoggerUtils.info('User profile updated successfully');
    } catch (e) {
      LoggerUtils.error('UserRepository: Error updating profile', e);
      rethrow;
    }
  }

  // Upload profile image
  Future<String> uploadProfileImage({
    required String uid,
    required File imageFile,
  }) async {
    try {
      LoggerUtils.info('UserRepository: Uploading profile image for $uid');

      // Validate file
      if (!imageFile.existsSync()) {
        throw StorageException(
          message: 'Image file not found',
          code: 'file-not-found',
        );
      }

      final imageUrl = await _storageService.uploadProfileImage(
        uid: uid,
        imageFile: imageFile,
      );

      // Update user profile with image URL
      await _authService.updateUserProfile(
        uid: uid,
        updates: {'profileImage': imageUrl},
      );

      LoggerUtils.info('Profile image uploaded and saved');
      return imageUrl;
    } catch (e) {
      LoggerUtils.error('UserRepository: Error uploading profile image', e);
      rethrow;
    }
  }

  // Upload document (ID, Aadhaar, etc.)
  Future<String> uploadDocument({
    required String uid,
    required File documentFile,
    required String documentType,
  }) async {
    try {
      LoggerUtils.info(
        'UserRepository: Uploading document ($documentType) for $uid',
      );

      // Validate file
      if (!documentFile.existsSync()) {
        throw StorageException(
          message: 'Document file not found',
          code: 'file-not-found',
        );
      }

      final documentUrl = await _storageService.uploadDocument(
        uid: uid,
        documentFile: documentFile,
        documentType: documentType,
      );

      // Save document to Firestore
      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(uid)
          .update({
        'documentUrl': documentUrl,
        'documentType': documentType,
        'updatedAt': Timestamp.now(),
      });

      LoggerUtils.info('Document uploaded and saved');
      return documentUrl;
    } catch (e) {
      LoggerUtils.error('UserRepository: Error uploading document', e);
      rethrow;
    }
  }

  // Get user by UID
  Future<UserModel?> getUserByUID(String uid) async {
    try {
      return await _authService.getUserProfile(uid);
    } catch (e) {
      LoggerUtils.error('UserRepository: Error getting user', e);
      rethrow;
    }
  }

  // Stream user profile
  Stream<UserModel?> streamUserProfile(String uid) {
    return _authService.streamUserProfile(uid);
  }

  // Update user role
  Future<void> updateUserRole({
    required String uid,
    required String role,
  }) async {
    try {
      LoggerUtils.info('UserRepository: Updating user role for $uid');

      // Validate role
      try {
        UserRoleHelper.fromString(role);
      } catch (e) {
        throw ValidationException(
          message: 'Invalid role',
          code: 'invalid-role',
        );
      }

      await _authService.updateUserProfile(uid: uid, updates: {'role': role});

      LoggerUtils.info('User role updated successfully');
    } catch (e) {
      LoggerUtils.error('UserRepository: Error updating role', e);
      rethrow;
    }
  }

  // Verify document
  Future<void> verifyDocument({
    required String uid,
    required bool isVerified,
  }) async {
    try {
      await _authService.updateUserProfile(
        uid: uid,
        updates: {'isDocumentVerified': isVerified},
      );
    } catch (e) {
      LoggerUtils.error('UserRepository: Error verifying document', e);
      rethrow;
    }
  }

  // Get all users (admin only)
  Future<List<UserModel>> getAllUsers({required String uid}) async {
    try {
      LoggerUtils.info('UserRepository: Fetching all users');

      // Check if user is admin
      final userProfile = await _authService.getUserProfile(uid);
      if (userProfile?.userRole != UserRole.admin) {
        throw DatabaseException(
          message: 'Only admins can view all users',
          code: 'permission-denied',
        );
      }

      final querySnapshot =
          await _firestore.collection(AppConstants.usersCollection).get();

      final users = querySnapshot.docs
          .map((doc) => UserModel.fromFirestore(doc))
          .toList();

      LoggerUtils.info('Fetched ${users.length} users');
      return users;
    } catch (e) {
      LoggerUtils.error('UserRepository: Error fetching all users', e);
      rethrow;
    }
  }
}
