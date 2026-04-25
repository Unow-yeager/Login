import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';
import '../../core/constants/app_constants.dart';

class UserModel extends Equatable {
  final String uid;
  final String email;
  final String name;
  final String phone;
  final String role;
  final String? userId; // e.g., OG-USER-0001
  final String? profileImage;
  final String? district;
  final String? documentUrl;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final bool isEmailVerified;
  final bool isPhoneVerified;
  final bool isDocumentVerified;

  const UserModel({
    required this.uid,
    required this.email,
    required this.name,
    required this.phone,
    required this.role,
    this.userId,
    this.profileImage,
    this.district,
    this.documentUrl,
    required this.createdAt,
    this.updatedAt,
    this.isEmailVerified = false,
    this.isPhoneVerified = false,
    this.isDocumentVerified = false,
  });

  UserRole get userRole => UserRoleHelper.fromString(role);

  UserModel copyWith({
    String? uid,
    String? email,
    String? name,
    String? phone,
    String? role,
    String? userId,
    String? profileImage,
    String? district,
    String? documentUrl,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isEmailVerified,
    bool? isPhoneVerified,
    bool? isDocumentVerified,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      userId: userId ?? this.userId,
      profileImage: profileImage ?? this.profileImage,
      district: district ?? this.district,
      documentUrl: documentUrl ?? this.documentUrl,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isEmailVerified: isEmailVerified ?? this.isEmailVerified,
      isPhoneVerified: isPhoneVerified ?? this.isPhoneVerified,
      isDocumentVerified: isDocumentVerified ?? this.isDocumentVerified,
    );
  }

  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return UserModel.fromMap(data, doc.id);
  }

  factory UserModel.fromMap(Map<String, dynamic> map, String uid) {
    return UserModel(
      uid: uid,
      email: map['email'] ?? '',
      name: map['name'] ?? '',
      phone: map['phone'] ?? '',
      role: map['role'] ?? UserRole.public.value,
      userId: map['userId'],
      profileImage: map['profileImage'],
      district: map['district'],
      documentUrl: map['documentUrl'],
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate(),
      isEmailVerified: map['isEmailVerified'] ?? false,
      isPhoneVerified: map['isPhoneVerified'] ?? false,
      isDocumentVerified: map['isDocumentVerified'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'name': name,
      'phone': phone,
      'role': role,
      'userId': userId,
      'profileImage': profileImage,
      'district': district,
      'documentUrl': documentUrl,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
      'isEmailVerified': isEmailVerified,
      'isPhoneVerified': isPhoneVerified,
      'isDocumentVerified': isDocumentVerified,
    };
  }

  @override
  List<Object?> get props => [
        uid,
        email,
        name,
        phone,
        role,
        userId,
        profileImage,
        district,
        documentUrl,
        createdAt,
        updatedAt,
        isEmailVerified,
        isPhoneVerified,
        isDocumentVerified,
      ];
}
