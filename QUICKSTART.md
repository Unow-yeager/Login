# QUICK START GUIDE - Project OG Authentication

## 🚀 Get Started in 5 Minutes

### Step 1: Install Dependencies

```bash
flutter pub get
```

### Step 2: Configure Firebase

1. Go to [Firebase Console](https://console.firebase.google.com)
2. Create a new project or use existing one
3. Download config files:
   - **Android**: `google-services.json` → `android/app/`
   - **iOS**: `GoogleService-Info.plist` → `ios/Runner/`
   - **Web**: Add credentials to `web/index.html`

### Step 3: Run the App

```bash
# Android/iOS
flutter run

# Web
flutter run -d web

# Specific device
flutter run -d <device_id>
```

### Step 4: Test Authentication

Use test credentials:

- Email: `test@example.com`
- Password: `TestPass@123`
- Role: `Public User`

---

## 📁 Project Structure Overview

```
login page/
├── lib/
│   ├── main.dart                    # Entry point
│   ├── core/                        # Utilities & constants
│   ├── data/                        # Models & repositories
│   ├── firebase/                    # Firebase setup
│   ├── services/                    # External services
│   ├── presentation/                # UI screens
│   ├── routes/                      # Navigation
│   └── providers/                   # State management
├── pubspec.yaml                     # Dependencies
├── firebase.rules                   # Firestore rules
├── storage.rules                    # Storage rules
└── README.md                        # Documentation
```

---

## 🔐 Initial Setup Checklist

- [ ] Flutter SDK installed (3.2+)
- [ ] Firebase project created
- [ ] `google-services.json` added
- [ ] `GoogleService-Info.plist` added
- [ ] Dependencies installed (`flutter pub get`)
- [ ] Firebase rules deployed
- [ ] Test credentials created
- [ ] App runs without errors

---

## 📱 Platform-Specific Setup

### Android

```bash
# In android/app/build.gradle, add:
apply plugin: 'com.google.gms.google-services'

# In android/build.gradle, add:
classpath 'com.google.gms:google-services:4.4.0'
```

### iOS

```bash
# In ios/Podfile, uncomment platform line
platform :ios, '11.0'

# Run pod install
cd ios
pod install
cd ..
```

### Web

```html
<!-- In web/index.html, add before </body>: -->
<script src="https://www.gstatic.com/firebasejs/10.7.0/firebase-app-compat.js"></script>
<script src="https://www.gstatic.com/firebasejs/10.7.0/firebase-auth-compat.js"></script>
<!-- More scripts... -->
```

---

## 🎯 Key Screens

### 1. **Splash Screen**

- Checks authentication status
- Auto-navigates to appropriate screen

### 2. **Onboarding**

- App introduction
- Skip or continue options

### 3. **Login**

- Email and password
- Forgot password link
- Sign up link

### 4. **Signup**

- Full name, email, phone
- Role selection (Public/Admin)
- Terms acceptance

### 5. **Public Dashboard**

- User profile info
- User ID display
- Document upload status

### 6. **Admin Dashboard**

- Admin stats
- Management tools
- System information

---

## 🔑 API Examples

### Login

```dart
await ref.read(authNotifierProvider.notifier).login(
  email: "user@example.com",
  password: "password123",
);
```

### Signup

```dart
await ref.read(authNotifierProvider.notifier).signup(
  email: "user@example.com",
  password: "password123",
  name: "John Doe",
  phone: "+1234567890",
  role: "public",
);
```

### Logout

```dart
await ref.read(authNotifierProvider.notifier).logout();
```

---

## 📊 Watch State Changes

```dart
final authState = ref.watch(authNotifierProvider);
final user = ref.watch(currentUserProvider);
final authStream = ref.watch(authStateStreamProvider);
```

---

## ⚠️ Common Issues & Solutions

### Firebase Not Found

```bash
# Clean and rebuild
flutter clean
flutter pub get
flutter run
```

### Null Safety Errors

- Check all type annotations
- Use `?.` for optional access
- Check null checks before usage

### Routing Issues

- Ensure routes are registered in `AppRouter`
- Check route names match
- Verify navigation parameters

### State Not Updating

- Watch provider correctly
- Use ConsumerWidget or Consumer
- Check if state is being modified

---

## 🧪 Testing

### Run with Firebase Emulator

```bash
firebase emulators:start
```

### Test Different Scenarios

1. First-time user flow
2. Returning user flow
3. Admin login flow
4. Password reset flow
5. Image upload flow

---

## 📈 Monitoring

### Firebase Console

1. Go to Firestore to see user documents
2. Check Auth tab for registered users
3. Monitor Storage for uploads
4. Review Logs for errors

### Flutter DevTools

```bash
flutter pub global activate devtools
devtools
```

---

## 🚀 Production Deployment

### Before Deploy

- [ ] Change Firebase rules from test to production
- [ ] Enable email verification
- [ ] Set up error monitoring
- [ ] Test all flows
- [ ] Performance testing

### Build for Release

**Android:**

```bash
flutter build apk --release
flutter build appbundle --release
```

**iOS:**

```bash
flutter build ipa --release
```

**Web:**

```bash
flutter build web --release
```

---

## 💾 Database Initialization

Run this to set up initial data:

```dart
// Initialize roles
await FirebaseFirestore.instance.collection('roles').doc('public').set({
  'roleId': 'public',
  'displayName': 'Public User',
  'permissions': [...],
});

await FirebaseFirestore.instance.collection('roles').doc('admin').set({
  'roleId': 'admin',
  'displayName': 'Admin',
  'permissions': [...],
});
```

---

## 📚 Full Documentation

See these files for detailed information:

- **README.md** - Project overview
- **DOCUMENTATION.md** - Complete documentation
- **FIREBASE_SETUP.md** - Firebase configuration
- **FIRESTORE_SCHEMA.md** - Database structure
- **ARCHITECTURE.md** - Architecture details

---

## 🆘 Need Help?

1. Check DOCUMENTATION.md
2. Review Firebase setup guide
3. Check troubleshooting section in DOCUMENTATION.md
4. Review code comments
5. Search Flutter/Firebase docs

---

## ✅ Success Checklist

After setup, you should be able to:

- [ ] Run app without errors
- [ ] See splash screen
- [ ] Navigate to login
- [ ] Create new account
- [ ] Login with credentials
- [ ] See dashboard
- [ ] Upload profile image
- [ ] Logout and login again

---

**Ready to build? Start with:**

```bash
flutter run
```

**Questions?** Check the full documentation files in the project!

---

_Last Updated: April 2026_
_Project OG v1.0.0_
