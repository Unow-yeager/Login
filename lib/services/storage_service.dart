import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import '../../core/errors/exceptions.dart';
import '../../core/utils/utils.dart';
import '../../core/constants/app_constants.dart';

class StorageService {
  final FirebaseStorage _firebaseStorage;

  StorageService({FirebaseStorage? firebaseStorage})
    : _firebaseStorage = firebaseStorage ?? FirebaseStorage.instance;

  // Upload profile image
  Future<String> uploadProfileImage({
    required String uid,
    required File imageFile,
  }) async {
    try {
      LoggerUtils.info('Uploading profile image for $uid');

      final fileName =
          'profile_${uid}_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final ref = _firebaseStorage
          .ref()
          .child(AppConstants.profileImagesBucket)
          .child(fileName);

      final uploadTask = ref.putFile(
        imageFile,
        SettableMetadata(
          contentType: 'image/jpeg',
          customMetadata: {'uploadedBy': uid},
        ),
      );

      await uploadTask;
      final downloadUrl = await ref.getDownloadURL();

      LoggerUtils.info('Profile image uploaded successfully: $downloadUrl');
      return downloadUrl;
    } catch (e, stackTrace) {
      LoggerUtils.error('Error uploading profile image', e, stackTrace);
      throw StorageException(message: 'Failed to upload profile image');
    }
  }

  // Upload document
  Future<String> uploadDocument({
    required String uid,
    required File documentFile,
    required String documentType, // e.g., 'aadhaar', 'voter_id'
  }) async {
    try {
      LoggerUtils.info('Uploading document for $uid: $documentType');

      final fileName =
          '${documentType}_${uid}_${DateTime.now().millisecondsSinceEpoch}.pdf';
      final ref = _firebaseStorage
          .ref()
          .child(AppConstants.documentsBucket)
          .child(uid)
          .child(fileName);

      final uploadTask = ref.putFile(
        documentFile,
        SettableMetadata(
          contentType: documentFile.path.endsWith('.pdf')
              ? 'application/pdf'
              : 'image/jpeg',
          customMetadata: {
            'uploadedBy': uid,
            'documentType': documentType,
            'uploadTime': DateTime.now().toIso8601String(),
          },
        ),
      );

      // Listen to upload progress
      uploadTask.snapshotEvents.listen((TaskSnapshot snapshot) {
        final progress =
            (snapshot.bytesTransferred / snapshot.totalBytes) * 100;
        LoggerUtils.info('Upload progress: $progress%');
      });

      await uploadTask;
      final downloadUrl = await ref.getDownloadURL();

      LoggerUtils.info('Document uploaded successfully: $downloadUrl');
      return downloadUrl;
    } catch (e, stackTrace) {
      LoggerUtils.error('Error uploading document', e, stackTrace);
      throw StorageException(message: 'Failed to upload document');
    }
  }

  // Delete file
  Future<void> deleteFile(String filePath) async {
    try {
      LoggerUtils.info('Deleting file: $filePath');
      await _firebaseStorage.ref(filePath).delete();
      LoggerUtils.info('File deleted successfully');
    } catch (e, stackTrace) {
      LoggerUtils.error('Error deleting file', e, stackTrace);
      throw StorageException(message: 'Failed to delete file');
    }
  }

  // Get download URL
  Future<String> getDownloadURL(String filePath) async {
    try {
      return await _firebaseStorage.ref(filePath).getDownloadURL();
    } catch (e, stackTrace) {
      LoggerUtils.error('Error getting download URL', e, stackTrace);
      throw StorageException(message: 'Failed to get download URL');
    }
  }

  // Upload file with progress tracking
  Stream<double> uploadFileWithProgress({
    required String uid,
    required File file,
    required String bucket,
  }) async* {
    try {
      final fileName = '${uid}_${DateTime.now().millisecondsSinceEpoch}';
      final ref = _firebaseStorage.ref().child(bucket).child(fileName);

      final uploadTask = ref.putFile(file);

      await for (TaskSnapshot snapshot in uploadTask.snapshotEvents) {
        final progress = snapshot.bytesTransferred / snapshot.totalBytes;
        yield progress;
      }
    } catch (e, stackTrace) {
      LoggerUtils.error('Error uploading file with progress', e, stackTrace);
      throw StorageException(message: 'Failed to upload file');
    }
  }
}
