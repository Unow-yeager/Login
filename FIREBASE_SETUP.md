# Firebase Setup Guide for Project OG

## Prerequisites

- Firebase Console Project (https://console.firebase.google.com)
- Flutter SDK
- Dart SDK

## Step 1: Create Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com)
2. Click "Create a project"
3. Name it "Project OG"
4. Disable Google Analytics (optional)
5. Click "Create project"

## Step 2: Enable Authentication

1. In Firebase Console, go to **Authentication**
2. Click **Get Started**
3. Enable **Email/Password** sign-in method
4. Save

## Step 3: Create Firestore Database

1. Go to **Firestore Database**
2. Click **Create Database**
3. Start in **Test mode** (change to production later)
4. Select the region closest to your users
5. Click **Enable**

## Step 4: Set Up Firebase Storage

1. Go to **Storage**
2. Click **Get Started**
3. Accept the default rules (we'll update them)
4. Select region (same as Firestore)
5. Click **Done**

## Step 5: Configure Android

### For Android:

1. Go to Project Settings in Firebase Console
2. Download `google-services.json`
3. Place it in `android/app/` directory
4. In `android/build.gradle`:

```gradle
buildscript {
  dependencies {
    classpath 'com.google.gms:google-services:4.4.0'
  }
}
```

5. In `android/app/build.gradle`:

```gradle
apply plugin: 'com.google.gms.google-services'
```

## Step 6: Configure iOS

### For iOS:

1. Go to Project Settings in Firebase Console
2. Download `GoogleService-Info.plist`
3. Open iOS project in Xcode
4. Right-click `Runner`
5. Select "Add Files to Runner"
6. Select `GoogleService-Info.plist`
7. Ensure it's added to "Runner" target

## Step 7: Configure Web

### For Web:

In `web/index.html`, add Firebase SDK before `</body>`:

```html
<script src="https://www.gstatic.com/firebasejs/10.7.0/firebase-app-compat.js"></script>
<script src="https://www.gstatic.com/firebasejs/10.7.0/firebase-auth-compat.js"></script>
<script src="https://www.gstatic.com/firebasejs/10.7.0/firebase-firestore-compat.js"></script>
<script src="https://www.gstatic.com/firebasejs/10.7.0/firebase-storage-compat.js"></script>

<script>
  var firebaseConfig = {
    apiKey: "YOUR_API_KEY",
    authDomain: "YOUR_PROJECT.firebaseapp.com",
    projectId: "YOUR_PROJECT_ID",
    storageBucket: "YOUR_PROJECT.appspot.com",
    messagingSenderId: "YOUR_MESSAGING_SENDER_ID",
    appId: "YOUR_APP_ID",
  };
  firebase.initializeApp(firebaseConfig);
</script>
```

## Step 8: Get Firebase Config

1. In Firebase Console, go to Project Settings
2. Select your platform (Android, iOS, Web)
3. Copy the configuration values
4. Update your code if using manual configuration

## Step 9: Deploy Security Rules

### Firestore Rules:

1. Go to **Firestore Database** → **Rules**
2. Replace with content from `firestore.rules`
3. Click **Publish**

### Storage Rules:

1. Go to **Storage** → **Rules**
2. Replace with content from `storage.rules`
3. Click **Publish**

## Step 10: Initialize Database Structure

Create the following collections in Firestore:

- `users` - User profiles
- `roles` - Role definitions
- `documents` - User documents
- `appeals` - User appeals

## Troubleshooting

### Firebase Not Initializing

- Check `google-services.json` is in correct location
- Verify Firebase project ID matches configuration
- Check internet connection

### Authentication Errors

- Verify email/password sign-in is enabled
- Check Firebase rules allow authentication
- Ensure user document exists in Firestore

### Firestore Access Denied

- Check Firestore rules are published
- Verify user is authenticated
- Check rule logic matches your requirements

### Storage Upload Fails

- Check Storage rules are published
- Verify file size is under limits (5MB for images, 10MB for docs)
- Ensure file format is allowed

## Security Best Practices

1. **Always use HTTPS** in production
2. **Keep sensitive data encrypted** in Firestore
3. **Validate all inputs** on client and server
4. **Use strong security rules** - don't use test mode in production
5. **Enable multi-factor authentication** for admin accounts
6. **Regular backups** of Firestore data
7. **Monitor Firebase usage** to prevent abuse
8. **Use service accounts** for backend operations
