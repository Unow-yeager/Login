class AppConstants {
  static const String appName = 'Project OG';
  static const String appVersion = '1.0.0';

  // Firebase
  static const String firebaseProjectId = 'project-og-firebase';

  // User ID prefixes
  static const String publicUserPrefix = 'OG-USER';
  static const String adminUserPrefix = 'OG-ADMIN';

  // Firestore collections
  static const String usersCollection = 'users';
  static const String rolesCollection = 'roles';
  static const String documentsCollection = 'documents';
  static const String appealsCollection = 'appeals';

  // Storage buckets
  static const String profileImagesBucket = 'profile_images';
  static const String documentsBucket = 'documents';

  // Validation
  static const int minPasswordLength = 8;
  static const int maxPasswordLength = 128;
  static const int minNameLength = 2;
  static const int maxNameLength = 50;

  // Timeouts
  static const Duration authTimeout = Duration(seconds: 30);
  static const Duration networkTimeout = Duration(seconds: 15);

  // Endpoints
  static const String firebaseRegion = 'us-central1';
}

enum UserRole { public, admin }

extension UserRoleExtension on UserRole {
  String get displayName {
    switch (this) {
      case UserRole.public:
        return 'Public User';
      case UserRole.admin:
        return 'Admin User';
    }
  }

  String get value {
    switch (this) {
      case UserRole.public:
        return 'public';
      case UserRole.admin:
        return 'admin';
    }
  }
}

// Helper class for UserRole conversions
class UserRoleHelper {
  static UserRole fromString(String? role) {
    if (role == null) return UserRole.public;
    switch (role.toLowerCase()) {
      case 'admin':
        return UserRole.admin;
      case 'public':
        return UserRole.public;
      default:
        return UserRole.public;
    }
  }

  static String toValue(UserRole role) {
    return role.value;
  }

  static String displayName(UserRole role) {
    return role.displayName;
  }
}

class AppStrings {
  // General
  static const String appTitle = 'Project OG';
  static const String welcome = 'Welcome to Project OG';

  // Auth
  static const String login = 'Login';
  static const String signup = 'Sign Up';
  static const String logout = 'Logout';
  static const String forgotPassword = 'Forgot Password?';
  static const String resetPassword = 'Reset Password';
  static const String email = 'Email';
  static const String password = 'Password';
  static const String confirmPassword = 'Confirm Password';
  static const String name = 'Full Name';
  static const String phone = 'Phone Number';
  static const String rememberMe = 'Remember me';

  // Validation
  static const String enterValidEmail = 'Please enter a valid email';
  static const String enterPassword = 'Please enter your password';
  static const String passwordTooShort =
      'Password must be at least 8 characters';
  static const String passwordsDoNotMatch = 'Passwords do not match';
  static const String enterName = 'Please enter your name';
  static const String enterPhone = 'Please enter your phone number';
  static const String agreeToTerms = 'Please agree to the terms and conditions';

  // Errors
  static const String errorOccurred = 'An error occurred';
  static const String userNotFound = 'User not found';
  static const String userAlreadyExists = 'User with this email already exists';
  static const String invalidCredentials = 'Invalid email or password';
  static const String networkError = 'Network error. Please try again';
  static const String firebaseError = 'Firebase error occurred';

  // Success
  static const String accountCreated = 'Account created successfully';
  static const String loginSuccess = 'Logged in successfully';
  static const String logoutSuccess = 'Logged out successfully';
  static const String profileUpdated = 'Profile updated successfully';

  // Buttons
  static const String continueBtn = 'Continue';
  static const String nextBtn = 'Next';
  static const String backBtn = 'Back';
  static const String submitBtn = 'Submit';
  static const String saveBtn = 'Save';
  static const String uploadBtn = 'Upload';
  static const String selectRole = 'Select Your Role';
  static const String publicUser = 'Public User';
  static const String adminUser = 'Admin User';

  // Role selection
  static const String chooseRole = 'Choose Your Role';
  static const String roleDescription =
      'Select the role that best describes you';
  static const String roleSelectionHint =
      'Your role determines your dashboard and available features';
}

class AppDimensions {
  // Padding
  static const double paddingXSmall = 4.0;
  static const double paddingSmall = 8.0;
  static const double paddingMedium = 16.0;
  static const double paddingLarge = 24.0;
  static const double paddingXLarge = 32.0;

  // Border radius
  static const double radiusSmall = 8.0;
  static const double radiusMedium = 12.0;
  static const double radiusLarge = 16.0;
  static const double radiusXLarge = 24.0;

  // Icon sizes
  static const double iconSmall = 16.0;
  static const double iconMedium = 24.0;
  static const double iconLarge = 32.0;
  static const double iconXLarge = 48.0;

  // Button sizes
  static const double buttonHeight = 48.0;
  static const double buttonRadius = 12.0;
}
