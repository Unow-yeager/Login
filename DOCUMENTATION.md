# Project OG - Authentication Module Documentation

## Overview

Project OG is a modern, secure authentication system for a political/public platform built with **Flutter + Firebase**. This module implements complete user authentication, role-based access control, and user management for both public users and administrators.

## Features Implemented

### ✅ Authentication

- [x] Firebase Email/Password Authentication
- [x] Login functionality with validation
- [x] Signup with auto profile creation
- [x] Password reset capability
- [x] Session persistence
- [x] Logout functionality
- [x] Email verification flow

### ✅ User Management

- [x] User profile creation
- [x] User profile updates
- [x] Unique user ID generation (OG-USER-0001, OG-ADMIN-0001)
- [x] Profile image upload
- [x] Document upload (Aadhaar, Voter ID, etc.)
- [x] Document verification status

### ✅ Role-Based Access

- [x] Role selection during signup
- [x] Two roles: Public User & Admin
- [x] Role-based dashboard routing
- [x] Permission-based security rules

### ✅ UI Screens

- [x] Splash Screen with animation
- [x] Onboarding Screen
- [x] Login Screen
- [x] Signup Screen
- [x] Role Selection Screen
- [x] Public Dashboard
- [x] Admin Dashboard

### ✅ Architecture

- [x] Clean Architecture
- [x] Repository Pattern
- [x] Riverpod State Management
- [x] Service Layer
- [x] Model Classes with null-safety
- [x] Custom error handling

### ✅ Security

- [x] Firebase Security Rules (Firestore)
- [x] Firebase Storage Rules
- [x] Input validation
- [x] Secure password handling
- [x] User data isolation
- [x] Admin-only operations

### ✅ Production Ready

- [x] Null safety throughout
- [x] Proper error handling
- [x] Loading states
- [x] Error messages
- [x] Material 3 Design
- [x] Responsive layout
- [x] Web + Android + iOS compatible

---

## Project Structure

```
lib/
├── main.dart                          # Entry point
├── core/
│   ├── constants/
│   │   └── app_constants.dart        # App constants & enums
│   ├── errors/
│   │   └── exceptions.dart           # Custom exceptions
│   ├── extensions/
│   │   └── extensions.dart           # String, DateTime extensions
│   └── utils/
│       └── utils.dart                # Utilities (validation, logging, ID generation)
├── data/
│   ├── models/
│   │   └── user_model.dart           # User data model
│   └── repositories/
│       ├── auth_repository.dart      # Authentication business logic
│       └── user_repository.dart      # User management logic
├── firebase/
│   └── firebase_initializer.dart     # Firebase setup
├── services/
│   ├── auth_service.dart             # Firebase Auth service
│   └── storage_service.dart          # Firebase Storage service
├── presentation/
│   ├── providers/
│   │   └── auth_provider.dart        # Riverpod providers
│   ├── screens/
│   │   ├── splash/
│   │   │   └── splash_screen.dart
│   │   ├── onboarding/
│   │   │   └── onboarding_screen.dart
│   │   ├── auth/
│   │   │   ├── login_screen.dart
│   │   │   └── signup_screen.dart
│   │   ├── role/
│   │   │   └── role_selection_screen.dart
│   │   └── dashboard/
│   │       ├── public_dashboard.dart
│   │       └── admin_dashboard.dart
│   └── widgets/
│       └── (custom widgets)
└── routes/
    └── app_routes.dart               # GoRouter configuration

Configuration Files:
├── pubspec.yaml                      # Dependencies
├── firestore.rules                   # Firestore security rules
├── storage.rules                     # Storage security rules
├── FIREBASE_SETUP.md                 # Firebase setup guide
├── FIRESTORE_SCHEMA.md               # Database schema
└── ARCHITECTURE.md                   # Architecture documentation
```

---

## Architecture

### Clean Architecture Layers

1. **Presentation Layer** (UI)
   - Screens
   - Widgets
   - Providers (State Management)
   - Routes

2. **Domain Layer** (Business Logic)
   - Repositories
   - Entities/Models

3. **Data Layer** (Data Access)
   - Services (Firebase, Storage)
   - Models
   - APIs

### Design Patterns Used

- **Repository Pattern**: Abstraction between data and business logic
- **Provider Pattern**: State management with Riverpod
- **Service Layer**: Encapsulation of external services
- **Dependency Injection**: Providers for service injection
- **Builder Pattern**: Widget building

---

## State Management (Riverpod)

### Core Providers

```dart
// Service providers
final authServiceProvider         // Firebase Auth service
final storageServiceProvider      // Firebase Storage service

// Repository providers
final authRepositoryProvider      // Auth business logic
final userRepositoryProvider      // User management logic

// State providers
final authNotifierProvider        // Authentication state
final authStateStreamProvider     // Auth state stream
final currentUserProvider         // Current logged-in user
final userProfileStreamProvider   // User profile stream
final currentUserUIDProvider      // Current user UID
```

### AuthState Structure

```dart
class AuthState {
  final bool isLoading;
  final UserModel? user;
  final String? error;
  final bool isAuthenticated;
}
```

---

## Database Schema

### Collections

1. **users** - User profiles
   - Document ID: Firebase UID
   - Fields: name, email, phone, role, userId, profileImage, etc.

2. **roles** - Role definitions
   - Document ID: public / admin
   - Fields: roleId, displayName, permissions

3. **documents** - User documents
   - Path: users/{uid}/documents/{docId}
   - Fields: documentType, documentUrl, status, etc.

4. **appeals** - User appeals/complaints
   - Document ID: Auto-generated
   - Fields: userId, title, status, category, etc.

**Security Rules:** See `firestore.rules` and `storage.rules` files

---

## Authentication Flow

```
Splash Screen
    ↓
    ├─→ [User Logged In?]
    │   ├─→ YES → Get user profile
    │   │         └─→ Role-Based Dashboard
    │   └─→ NO → Onboarding
    │
    ├─→ Onboarding Screen
    │   └─→ Login or Signup
    │
    ├─→ Login Screen
    │   ├─→ Validate email & password
    │   ├─→ Firebase authentication
    │   └─→ Role-Based Dashboard
    │
    ├─→ Signup Screen
    │   ├─→ Validate inputs
    │   ├─→ Create Firebase account
    │   ├─→ Create Firestore document
    │   ├─→ Generate unique user ID
    │   └─→ Role Selection Screen
    │
    ├─→ Role Selection Screen
    │   ├─→ Update user role
    │   └─→ Role-Based Dashboard
    │
    └─→ Dashboards
        ├─→ Public Dashboard
        └─→ Admin Dashboard
```

---

## API Reference

### Authentication Repository

```dart
// Signup
Future<UserModel?> signUp({
  required String email,
  required String password,
  required String name,
  required String phone,
  required String role,
})

// Login
Future<UserModel?> login({
  required String email,
  required String password,
})

// Logout
Future<void> logout()

// Password Reset
Future<void> sendPasswordResetEmail(String email)

// Get Profile Stream
Stream<UserModel?> getUserProfileStream(String uid)

// Auth State Stream
Stream<bool> get authStateStream
```

### User Repository

```dart
// Update Profile
Future<void> updateUserProfile({
  required String uid,
  String? name,
  String? phone,
  String? district,
})

// Upload Profile Image
Future<String> uploadProfileImage({
  required String uid,
  required File imageFile,
})

// Upload Document
Future<String> uploadDocument({
  required String uid,
  required File documentFile,
  required String documentType,
})

// Update Role
Future<void> updateUserRole({
  required String uid,
  required String role,
})

// Get All Users (Admin)
Future<List<UserModel>> getAllUsers({required String uid})
```

---

## Validation

### Built-in Validators

```dart
// Email validation
ValidationUtils.isValidEmail(String email)

// Password validation
ValidationUtils.isValidPassword(String password)
ValidationUtils.isStrongPassword(String password)

// Phone validation
ValidationUtils.isValidPhone(String phone)

// Name validation
ValidationUtils.isValidName(String name)

// Form validators
ValidationUtils.validateEmail(String? value)
ValidationUtils.validatePassword(String? value)
ValidationUtils.validateName(String? value)
ValidationUtils.validatePhone(String? value)
ValidationUtils.validatePasswordMatch(String? password, String? confirm)
```

---

## Error Handling

### Exception Types

```dart
AppException              // Base exception
├── AuthenticationException    // Auth errors
├── FirebaseException          // Firebase errors
├── NetworkException           // Network errors
├── ValidationException        // Validation errors
├── StorageException           // Storage errors
└── DatabaseException          // Database errors
```

### Error Messages

Localized error messages for:

- Invalid email
- Weak password
- User not found
- User already exists
- Network errors
- Firebase errors

---

## Security Features

### Authentication

- Email verification
- Secure password storage (Firebase)
- Session management
- Account lockout (Firebase)

### Firestore Rules

- User can only read/update their own profile
- Admins have full access
- Documents subcollection is protected
- Appeals are user-specific

### Storage Rules

- Files size limits (5MB for images, 10MB for docs)
- File type restrictions (images/PDFs only)
- User-based access control
- Admin override capabilities

---

## Testing Credentials

For testing, use:

**Test Account (Public User):**

```
Email: test@example.com
Password: TestPass@123
```

**Test Account (Admin):**

```
Email: admin@example.com
Password: AdminPass@123
```

---

## Deployment Checklist

### Before Production

- [ ] Firebase project created and configured
- [ ] Google services configuration added (Android/iOS/Web)
- [ ] Firestore rules deployed
- [ ] Storage rules deployed
- [ ] Authentication enabled (email/password)
- [ ] Firebase rules changed from test to production
- [ ] API keys restricted appropriately
- [ ] User verification enabled
- [ ] Error monitoring set up (Crashlytics)
- [ ] Performance monitoring enabled

### Post-Deployment

- [ ] Monitor user creation and auth errors
- [ ] Review Firebase security rules regularly
- [ ] Set up automated backups
- [ ] Monitor API quotas
- [ ] Track user engagement
- [ ] Plan for scaling

---

## Performance Optimization

### Implemented Optimizations

- Lazy loading of screens
- Cached user profile streams
- Efficient Firestore queries with indexes
- Optimized image uploads (compression recommended)
- Pagination ready for lists

### Recommended Further Optimizations

1. Implement image compression before upload
2. Add offline support with Hive
3. Implement request caching
4. Use Firestore batch operations for multi-doc updates
5. Implement analytics tracking

---

## Troubleshooting

### Common Issues

**Firebase Not Initializing**

- Ensure google-services.json is in android/app/
- Check GoogleService-Info.plist is in iOS project
- Verify Firebase credentials

**Login Fails with "user-not-found"**

- User doesn't exist in Firebase Auth
- Check email spelling
- User might be on different provider

**Firestore Access Denied**

- User not authenticated
- Rules don't allow operation
- User document doesn't exist

**Image Upload Fails**

- File size exceeds limit
- Wrong file format
- Storage rules blocking access

**State Not Updating**

- Provider not properly watched
- Consumer widget not refreshing
- State not being modified correctly

---

## Future Enhancements

- [ ] Social login (Google, Facebook)
- [ ] Biometric authentication
- [ ] Two-factor authentication
- [ ] Profile picture cropping
- [ ] Document verification workflow
- [ ] Admin approval process
- [ ] Analytics dashboard
- [ ] Push notifications
- [ ] Offline mode
- [ ] Multi-language support

---

## Support & Maintenance

### Regular Maintenance

- Monitor Firebase logs
- Update dependencies monthly
- Review security rules quarterly
- Backup database weekly

### Support Contacts

- Firebase Support: https://firebase.google.com/support
- Flutter Documentation: https://flutter.dev/docs
- Community: Stack Overflow (tag: flutter, firebase)

---

## License & Credits

**Built for Project OG**

- Flutter 3.2+
- Firebase Console
- Riverpod State Management
- GoRouter Navigation

---

## Changelog

### Version 1.0.0 (Initial Release)

- Complete authentication system
- User profile management
- Role-based access control
- Firebase integration
- Document upload
- Admin dashboard
- Security rules
- Clean Architecture

---

For more information, see:

- [FIREBASE_SETUP.md](FIREBASE_SETUP.md) - Firebase configuration
- [FIRESTORE_SCHEMA.md](FIRESTORE_SCHEMA.md) - Database structure
- [ARCHITECTURE.md](ARCHITECTURE.md) - Architecture details
