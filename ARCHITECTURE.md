# Architecture Documentation - Project OG Authentication Module

## Overview

This document outlines the complete architecture of the Project OG authentication system, built following **Clean Architecture** principles with emphasis on scalability, maintainability, and testability.

---

## Architecture Layers

```
┌─────────────────────────────────────────────────────────────┐
│              PRESENTATION LAYER (UI)                        │
│  ┌────────────────────────────────────────────────────────┐ │
│  │  Screens │ Widgets │ Dialogs │ Routes                 │ │
│  └────────────────────────────────────────────────────────┘ │
│  ┌────────────────────────────────────────────────────────┐ │
│  │         STATE MANAGEMENT (Riverpod Providers)         │ │
│  └────────────────────────────────────────────────────────┘ │
└─────────────────────────────────────────────────────────────┘
                            △
                            │
┌─────────────────────────────────────────────────────────────┐
│              DOMAIN LAYER (Business Logic)                  │
│  ┌────────────────────────────────────────────────────────┐ │
│  │  Repositories │ Entities │ Use Cases                  │ │
│  └────────────────────────────────────────────────────────┘ │
└─────────────────────────────────────────────────────────────┘
                            △
                            │
┌─────────────────────────────────────────────────────────────┐
│              DATA LAYER (Data Access)                       │
│  ┌────────────────────────────────────────────────────────┐ │
│  │  Models │ Services │ APIs │ Local Storage            │ │
│  └────────────────────────────────────────────────────────┘ │
└─────────────────────────────────────────────────────────────┘
```

---

## Detailed Layer Breakdown

### 1. PRESENTATION LAYER

#### Components

**Screens**

```
splash/           - SplashScreen
onboarding/       - OnboardingScreen
auth/             - LoginScreen, SignupScreen
role/             - RoleSelectionScreen
dashboard/        - PublicDashboard, AdminDashboard
```

**Widgets**

- Custom form fields
- Dialog boxes
- List items
- Loading indicators

**State Management (Riverpod)**

- `authNotifierProvider` - Auth state
- `currentUserProvider` - Current user
- `userProfileStreamProvider` - Profile updates
- `authStateStreamProvider` - Login state

#### Responsibilities

- Display UI to user
- Handle user interactions
- Show loading states
- Display errors
- Navigate between screens

**Files:**

- `lib/presentation/screens/` - All screen implementations
- `lib/presentation/providers/` - Riverpod state management
- `lib/routes/` - Navigation routing

---

### 2. STATE MANAGEMENT LAYER (Riverpod)

#### Architecture

```
Consumer Widget
      │
      ↓
Riverpod Provider
      │
      ├─→ StateNotifier
      │   └─→ AuthNotifier
      │       ├─→ signup()
      │       ├─→ login()
      │       ├─→ logout()
      │       └─→ sendPasswordResetEmail()
      │
      └─→ FutureProvider / StreamProvider
          └─→ Async data fetching
```

#### Key Providers

**Service Providers**

```dart
final authServiceProvider         // Firebase Auth
final storageServiceProvider      // Firebase Storage
```

**Repository Providers**

```dart
final authRepositoryProvider      // Auth logic
final userRepositoryProvider      // User logic
```

**State Providers**

```dart
final authNotifierProvider        // Auth state + actions
final authStateStreamProvider     // Real-time auth state
final currentUserProvider         // Current user data
final userProfileStreamProvider   // User profile stream
```

#### Usage Pattern

```dart
// In ConsumerWidget
@override
Widget build(BuildContext context, WidgetRef ref) {
  final authState = ref.watch(authNotifierProvider);

  return Text(authState.user?.name ?? 'Guest');
}

// Calling actions
ref.read(authNotifierProvider.notifier).login(
  email: email,
  password: password,
);
```

**File:** `lib/presentation/providers/auth_provider.dart`

---

### 3. DOMAIN LAYER (Business Logic)

#### Repositories

**AuthRepository**

```
┌─────────────────────────────┐
│    AuthRepository           │
├─────────────────────────────┤
│ - signup()                  │
│ - login()                   │
│ - logout()                  │
│ - sendPasswordResetEmail()  │
│ - getUserProfileStream()    │
│ - authStateStream           │
└─────────────────────────────┘
```

Responsibilities:

- Business logic for authentication
- Input validation
- Error handling
- Delegate to services

**UserRepository**

```
┌─────────────────────────────┐
│    UserRepository           │
├─────────────────────────────┤
│ - updateUserProfile()       │
│ - uploadProfileImage()      │
│ - uploadDocument()          │
│ - updateUserRole()          │
│ - getUserByUID()            │
│ - streamUserProfile()       │
│ - verifyDocument()          │
│ - getAllUsers()             │
└─────────────────────────────┘
```

Responsibilities:

- User profile management
- Document handling
- File uploads
- Role management

#### Models

**UserModel**

```dart
class UserModel {
  final String uid;
  final String name;
  final String email;
  final String phone;
  final String role;
  final String? userId;
  final String? profileImage;
  final String? documentUrl;
  final DateTime createdAt;
  // ...
}
```

Immutable with:

- `copyWith()` for updates
- `toMap()` for serialization
- `fromMap()` for deserialization
- Equatable for comparison

**Files:**

- `lib/data/repositories/auth_repository.dart`
- `lib/data/repositories/user_repository.dart`
- `lib/data/models/user_model.dart`

---

### 4. DATA LAYER (Data Access)

#### Services

**AuthService** - Firebase Authentication

```
┌──────────────────────────────┐
│     AuthService              │
├──────────────────────────────┤
│ + signUpWithEmail()          │
│ + loginWithEmail()           │
│ + logout()                   │
│ + sendPasswordResetEmail()   │
│ + getUserProfile()           │
│ + updateUserProfile()        │
│ + streamUserProfile()        │
│ + authStateChanges (Stream)  │
└──────────────────────────────┘
```

**StorageService** - Firebase Storage

```
┌──────────────────────────────┐
│    StorageService            │
├──────────────────────────────┤
│ + uploadProfileImage()       │
│ + uploadDocument()           │
│ + deleteFile()               │
│ + getDownloadURL()           │
│ + uploadFileWithProgress()   │
└──────────────────────────────┘
```

#### Data Flow

```
Service (Firebase)
    ↓
    ├─→ Parse & Transform
    ↓
Model
    ↓
    └─→ Return to Repository
```

**Files:**

- `lib/services/auth_service.dart`
- `lib/services/storage_service.dart`

---

## Dependency Injection

### Provider Chain

```
Consumer Widget
    ↓
    ├─→ authNotifierProvider
    │   ├─→ authRepositoryProvider
    │   │   └─→ authServiceProvider
    │   └─→ userRepositoryProvider
    │       ├─→ authServiceProvider
    │       └─→ storageServiceProvider
    │           └─→ FirebaseStorage.instance
    └─→ (direct providers)
```

### Initialization

```dart
// Automatic with Riverpod
final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService();
});

// Used by repositories
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final authService = ref.watch(authServiceProvider);
  return AuthRepository(authService: authService);
});
```

---

## Error Handling Strategy

### Exception Hierarchy

```
AppException (Base)
├── AuthenticationException
├── FirebaseException
├── NetworkException
├── ValidationException
├── StorageException
└── DatabaseException
```

### Error Flow

```
Service Layer
    ↓
    [Catch Exception]
    ↓
Repository Layer
    ↓
    [Handle/Rethrow]
    ↓
Provider/Notifier
    ↓
    [Set error state]
    ↓
Presentation
    ↓
    [Show error UI]
```

### Example

```dart
try {
  await authService.loginWithEmail(email: email, password: password);
} on FirebaseAuthException catch (e) {
  throw AuthenticationException(
    message: _getAuthErrorMessage(e.code),
    code: e.code,
  );
} catch (e) {
  throw AuthenticationException(message: 'Login failed');
}
```

**File:** `lib/core/errors/exceptions.dart`

---

## Data Flow Examples

### Authentication Flow

```
UI (LoginScreen)
    ↓
    [User enters credentials]
    ↓
    ref.read(authNotifierProvider.notifier).login()
    ↓
AuthNotifier.login()
    ├─→ Set isLoading = true
    ├─→ Call authRepository.login()
    │   ├─→ Validate inputs
    │   ├─→ Call authService.loginWithEmail()
    │   │   ├─→ Firebase Authentication
    │   │   ├─→ Get user profile from Firestore
    │   │   └─→ Return UserModel
    │   └─→ Return UserModel
    ├─→ Set user = UserModel
    ├─→ Set isAuthenticated = true
    └─→ Set isLoading = false
    ↓
UI updates (provider watched)
    ↓
Navigate to Dashboard
```

### File Upload Flow

```
UI (Dashboard)
    ↓
    [User selects file]
    ↓
await userRepository.uploadProfileImage()
    ├─→ Validate file
    ├─→ Call storageService.uploadProfileImage()
    │   ├─→ Upload to Firebase Storage
    │   └─→ Get download URL
    ├─→ Update Firestore user document
    │   ├─→ Call authService.updateUserProfile()
    │   └─→ Update 'profileImage' field
    └─→ Return URL
    ↓
UI updates with new profile image
```

---

## State Management Pattern

### Authentication State

```dart
class AuthState {
  final bool isLoading;          // Async operation flag
  final UserModel? user;         // Logged-in user
  final String? error;           // Error message
  final bool isAuthenticated;    // Login status
}
```

### State Updates

```
Initial State
    ↓
    [Action triggered]
    ↓
Loading State (isLoading = true)
    ↓
    [Operation completes]
    ↓
Success State (user set, error = null)
    or
Error State (error set, user = null)
```

### UI Reaction

```dart
final authState = ref.watch(authNotifierProvider);

if (authState.isLoading) {
  return LoadingIndicator();
}

if (authState.error != null) {
  return ErrorMessage(authState.error);
}

if (authState.isAuthenticated) {
  return Dashboard();
}

return LoginScreen();
```

---

## Routing Architecture

### Route Structure

```
GoRouter
├── /splash
├── /onboarding
├── /login
├── /signup
├── /role-selection
├── /public-dashboard
└── /admin-dashboard
```

### Navigation Pattern

```
Splash Screen
    ↓
    [Check auth state]
    ↓
    ├─→ Authenticated → Dashboard
    └─→ Not authenticated → Onboarding
        ↓
        [User chooses action]
        ↓
        ├─→ Login → LoginScreen → Dashboard
        └─→ Signup → SignupScreen → RoleSelection → Dashboard
```

### Code Example

```dart
context.go(AppRoutes.publicDashboard);
context.go(AppRoutes.login);
context.push('/profile'); // With history
```

**File:** `lib/routes/app_routes.dart`

---

## Security Architecture

### Authentication Security

```
Firebase Auth
├── Email verification
├── Password hashing
├── Secure session tokens
├── Automatic token refresh
└── Account lockout protection
```

### Data Security

```
Firestore Rules
├── User can only access own data
├── Admins have full access
├── Subcollections are protected
└── All read/write operations validated

Storage Rules
├── File size limits
├── File type restrictions
├── User-based access control
└── Expiring download URLs
```

### Input Validation

```
Every input field
    ↓
    ├─→ Client-side validation
    │   ├─→ Email format
    │   ├─→ Password strength
    │   ├─→ Phone format
    │   └─→ Name length
    ↓
Firestore Rules
    ↓
    └─→ Server-side validation
```

---

## Performance Considerations

### Optimization Strategies

1. **Lazy Loading**
   - Screens load on-demand
   - Images loaded asynchronously

2. **Caching**
   - Stream providers cache results
   - User profile cached

3. **Indexing**
   - Firestore queries indexed
   - Fast lookups for common queries

4. **Pagination**
   - User lists paginated
   - Reduces initial load

### Response Times

```
Login:           ~1-2 seconds
Signup:          ~2-3 seconds
Image Upload:    ~3-5 seconds
Profile Fetch:   ~1-2 seconds
```

---

## Testing Architecture

### Unit Testing

```
Services
    ↓
    [Mock Firebase]
    ↓
    ├─→ AuthService tests
    ├─→ StorageService tests
    └─→ Validation tests
```

### Integration Testing

```
Repositories
    ↓
    [Mock Services]
    ↓
    ├─→ AuthRepository tests
    └─→ UserRepository tests
```

### Widget Testing

```
Screens
    ↓
    [Mock Providers]
    ↓
    ├─→ UI rendering tests
    ├─→ User interaction tests
    └─→ Navigation tests
```

---

## Scalability

### Adding New Features

```
1. Create new screen
   └─→ lib/presentation/screens/feature/

2. Create provider
   └─→ lib/presentation/providers/feature_provider.dart

3. Create repository
   └─→ lib/data/repositories/feature_repository.dart

4. Create service (if needed)
   └─→ lib/services/feature_service.dart

5. Add route
   └─→ lib/routes/app_routes.dart

6. Add model (if needed)
   └─→ lib/data/models/feature_model.dart
```

### Modularity

Each feature is:

- **Independent** - Minimal coupling
- **Testable** - Easy to unit test
- **Reusable** - Can be used elsewhere
- **Maintainable** - Clear structure
- **Extensible** - Easy to extend

---

## Monitoring & Debugging

### Logging

```dart
LoggerUtils.info('User logged in');
LoggerUtils.error('Login failed', exception);
LoggerUtils.debug('Auth state changed');
```

### Firebase Analytics

```dart
FirebaseAnalytics.instance.logEvent(
  name: 'user_login',
  parameters: {'role': 'admin'},
);
```

### Error Tracking

```
Firebase Crashlytics
    ↓
    [Automatic crash reporting]
    ↓
    └─→ Monitor production errors
```

---

## Best Practices Followed

✅ **Clean Architecture** - Clear separation of concerns
✅ **SOLID Principles** - Single responsibility, etc.
✅ **Null Safety** - No null pointer exceptions
✅ **Immutability** - Predictable state
✅ **Error Handling** - Comprehensive exception handling
✅ **Dependency Injection** - Loose coupling
✅ **DRY** - Don't repeat yourself
✅ **Code Comments** - Well-documented
✅ **Naming Conventions** - Clear variable names
✅ **Performance** - Optimized queries and caching

---

## Maintenance Guide

### Regular Tasks

- Review Firebase logs weekly
- Update dependencies monthly
- Audit security rules quarterly
- Backup database weekly
- Monitor error rates

### Scaling Considerations

- Database indexes for frequently queried fields
- Caching layer for repeated queries
- CDN for image storage
- Load testing before peak seasons

---

## Conclusion

This architecture provides a **robust**, **scalable**, and **maintainable** foundation for the Project OG authentication system. It follows industry best practices and is ready for production deployment and future feature additions.

**Key Strengths:**

- ✅ Separation of concerns
- ✅ Easy to test
- ✅ Easy to extend
- ✅ Secure by default
- ✅ Performance optimized
- ✅ Production ready

---

**Last Updated:** April 2026
**Architecture Version:** 1.0
**Status:** Approved ✅
