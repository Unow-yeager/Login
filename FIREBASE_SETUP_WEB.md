# 🔧 Firebase Configuration Setup for Web

**Status**: ⚠️ NEEDS CONFIGURATION  
**Issue**: Firebase initialization requires web credentials  
**Fix**: Fill in your Firebase project details

---

## 📋 HOW TO GET YOUR FIREBASE CREDENTIALS

### Step 1: Go to Firebase Console

1. Open: https://console.firebase.google.com
2. Select your project (or create a new one)

### Step 2: Get Web App Credentials

1. Click **Project Settings** (gear icon, top-left)
2. Go to **Apps** section
3. Find your Web App (or add new: `</>` button)
4. Copy the Firebase config

### Step 3: What You'll See

You'll get something like this:

```javascript
const firebaseConfig = {
  apiKey: "AIzaSyD...",
  authDomain: "yourproject-abc123.firebaseapp.com",
  projectId: "yourproject-abc123",
  storageBucket: "yourproject-abc123.appspot.com",
  messagingSenderId: "123456789",
  appId: "1:123456789:web:abc123def456",
  measurementId: "G-ABC123XYZ",
};
```

### Step 4: Map to Firebase Options

| Firebase Config     | firebase_options.dart |
| ------------------- | --------------------- |
| `apiKey`            | `apiKey`              |
| `appId`             | `appId`               |
| `messagingSenderId` | `messagingSenderId`   |
| `projectId`         | `projectId`           |
| `authDomain`        | `authDomain`          |
| `storageBucket`     | `storageBucket`       |
| `measurementId`     | `measurementId`       |

---

## 🔑 UPDATE firebase_options.dart

**File**: `lib/firebase/firebase_options.dart`

**Find This**:

```dart
static const FirebaseOptions web = FirebaseOptions(
  apiKey: 'YOUR_API_KEY',
  appId: 'YOUR_APP_ID',
  messagingSenderId: 'YOUR_MESSAGING_SENDER_ID',
  projectId: 'YOUR_PROJECT_ID',
  authDomain: 'YOUR_AUTH_DOMAIN',
  storageBucket: 'YOUR_STORAGE_BUCKET',
  measurementId: 'YOUR_MEASUREMENT_ID',
);
```

**Replace with** (using your values):

```dart
static const FirebaseOptions web = FirebaseOptions(
  apiKey: 'AIzaSyD_1234567890abc_XYZ',
  appId: '1:123456789:web:abc123def456',
  messagingSenderId: '123456789',
  projectId: 'yourproject-abc123',
  authDomain: 'yourproject-abc123.firebaseapp.com',
  storageBucket: 'yourproject-abc123.appspot.com',
  measurementId: 'G-ABC123XYZ',
);
```

---

## ⚠️ IMPORTANT NOTES

### Security

- ⚠️ These credentials will be visible in the web app
- ✅ This is **NORMAL and EXPECTED** for web apps
- ✅ Secured by Firebase security rules (not API key alone)
- ⚠️ Never expose admin keys or service accounts

### If You Don't Have measurementId

- It's optional (for Google Analytics)
- You can omit it or leave it empty

### Firebase Rules

After setting credentials, configure Firestore security rules:

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /{document=**} {
      allow read, write: if request.auth != null;
    }
  }
}
```

---

## ✅ VERIFY IT WORKS

After updating `firebase_options.dart`:

```bash
flutter run -d edge
```

**Expected**: App loads with splash screen (no blank white screen)  
**Not expected**: Firebase initialization error

---

## 🔍 FIND YOUR PROJECT VALUES

### Option 1: Firebase Console (Easiest)

1. Go to: https://console.firebase.google.com
2. Select project
3. Settings → Apps → Web App
4. Copy config

### Option 2: Google Cloud Console

1. Go to: https://console.cloud.google.com
2. Select project
3. APIs & Services → Credentials
4. Copy API key and project ID

### Option 3: File Search (If You Used FlutterFire CLI Before)

```bash
# Search for existing config
find . -name "google-services.json" -o -name "GoogleService-Info.plist"
```

---

## 🆘 TROUBLESHOOTING

### Still seeing blank screen?

✅ Make sure you:

1. [ ] Filled in ALL 7 fields in firebase_options.dart
2. [ ] Used YOUR actual Firebase credentials (not examples)
3. [ ] Saved the file
4. [ ] Ran: `flutter clean && flutter pub get`
5. [ ] Restarted: `flutter run -d edge`

### "API key invalid" error?

- Copy the entire `apiKey` value (including quotes and all characters)
- Make sure it's from a web app, not Android/iOS

### "Project ID mismatch" error?

- Copy exact `projectId` from Firebase console
- No extra spaces or dashes

### "Auth domain invalid" error?

- Format should be: `your-project.firebaseapp.com`
- Not: `https://your-project.firebaseapp.com` (no https://)

---

## 📝 NEXT STEPS AFTER SETUP

1. ✅ Configure Firebase Firestore
   - Go to Firebase console → Firestore Database
   - Create database in test mode initially

2. ✅ Configure Firebase Authentication
   - Enable: Email/Password, Google, etc.

3. ✅ Configure Firebase Storage (if using)
   - Create storage bucket

4. ✅ Set up security rules
   - Firestore rules
   - Storage rules

---

## 🎯 MINIMAL WORKING SETUP

If you want to test without full Firebase setup:

**Edit** `lib/firebase/firebase_initializer.dart`:

```dart
import 'package:firebase_core/firebase_core.dart';
import '../core/utils/utils.dart';
import 'firebase_options.dart';

class FirebaseInitializer {
  static Future<void> initialize() async {
    try {
      LoggerUtils.info('Initializing Firebase...');

      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );

      LoggerUtils.info('Firebase initialized successfully');
    } catch (e, stackTrace) {
      LoggerUtils.error('Firebase initialization failed', e, stackTrace);
      // Don't rethrow - allow app to continue without Firebase
      // rethrow;
    }
  }
}
```

This allows the app to run even if Firebase fails.

---

**When ready with Firebase credentials, update `firebase_options.dart` and run `flutter run -d edge`**
