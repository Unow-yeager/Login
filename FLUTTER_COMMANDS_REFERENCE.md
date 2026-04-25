# QUICK REFERENCE: Flutter Dependency Repair Commands

## ⚡ ONE-SHOT REPAIR (Copy & Paste)

```bash
cd "c:\Users\prave\OneDrive\Documents\Login page"

# Step 1: Clean cache and rebuild (3-5 minutes total)
flutter pub cache clean          # Type: y when prompted
flutter clean
flutter pub get

# Step 2: Verify zero errors
flutter analyze

# Step 3: Test web build
flutter build web
```

**Expected Result**: `√ Built build\web`

---

## 📋 COMMAND EXPLANATIONS

### `flutter pub cache clean`

**What it does**: Deletes all cached package binaries from global Pub cache  
**Location**: `~/.pub-cache` or `C:\Users\{user}\AppData\Local\Pub\Cache`  
**Why needed**: Removes old corrupted/incompatible package binaries  
**Side effect**: Forces fresh download on next `flutter pub get`  
**Time**: 5-30 seconds

```powershell
flutter pub cache clean
# Output: "This will remove everything inside C:\Users\prave\AppData\Local\Pub\Cache."
# Response: y (then Enter)
```

---

### `flutter clean`

**What it does**: Deletes local build artifacts and generated files  
**Removes**:

- `.dart_tool/` (build cache)
- `build/` (compiled binaries)
- `ephemeral/` (platform-specific generated files)
- Generated config files

**Why needed**: Forces complete recompilation with fresh dependencies  
**Time**: 1-10 seconds

```powershell
flutter clean
# Output:
# Deleting build...
# Deleting .dart_tool...
# Deleting ephemeral...
```

---

### `flutter pub get`

**What it does**: Downloads and installs dependencies from pubspec.yaml  
**Process**:

1. Reads `pubspec.yaml`
2. Resolves version constraints
3. Downloads packages from pub.dev
4. Generates `pubspec.lock` (locked versions)
5. Creates `.dart_tool/` with package metadata

**Why needed**: Gets fresh packages (now without image_cropper)  
**Time**: 30-60 seconds (network-dependent)

```powershell
flutter pub get
# Output:
# Resolving dependencies... (6.4s)
# Downloading packages... (48.4s)
# Got dependencies!
# 44 packages have newer versions incompatible with dependency constraints.
```

---

### `flutter analyze`

**What it does**: Runs Dart analyzer on all project code  
**Checks**:

- Syntax errors
- Type errors
- Import resolution
- Unused code
- Deprecated API usage

**Expected for this project**: `21 issues found (0 ERRORS)` ✅

```powershell
flutter analyze
# Output: "Analyzing Login page..."
# Then shows warnings and info messages
# Should NOT show any "error" level issues
```

---

### `flutter build web`

**What it does**: Compiles Flutter app to JavaScript/WebAssembly for browser  
**Process**:

1. Compiles Dart to JavaScript using Dart2JS
2. Links all dependencies
3. Creates `build/web/` directory
4. Generates index.html and assets

**Expected result**: `√ Built build\web`  
**Time**: 60-120 seconds (first build slower)

```powershell
flutter build web
# Output:
# Wasm dry run findings:
# Found incompatibilities with WebAssembly.
#
# Compiling lib\main.dart for the Web...                             95.9s
# √ Built build\web
```

---

## 🔍 DIAGNOSIS COMMANDS

### Check current dependency issues

```powershell
flutter analyze
```

Look for lines containing `error` - should be 0

---

### See which packages have updates available

```powershell
flutter pub outdated
```

This shows which packages could be upgraded (helpful for future maintenance)

---

### Check Flutter environment

```powershell
flutter doctor
```

Shows Flutter, Dart, Android SDK, iOS SDK, Chrome status

---

### Check specific package versions

```powershell
flutter pub deps --style=tree
```

Shows dependency tree with versions

---

## ✅ VERIFICATION STEPS

After running the repair commands:

```powershell
# 1. Verify zero errors
flutter analyze
# Look for: "issues found." with 0 errors

# 2. Verify dependencies installed
ls .dart_tool
# Should show many directories and files

# 3. Verify web build works
flutter build web
# Look for: "√ Built build\web"

# 4. Check build output
ls build/web/
# Should show: index.html, main.dart.js, assets/, etc.
```

---

## 🚨 IF BUILD STILL FAILS

### Error: "Undefined name 'platformViewRegistry'"

❌ **Old Problem** - Now fixed by removing image_cropper  
**Solution**: Check your pubspec.yaml - should NOT have `image_cropper`

```yaml
# ✅ CORRECT
image_picker: ^1.0.7

# ❌ WRONG (old)
image_cropper: ^5.0.1
```

---

### Error: "Cannot find package 'xyz'"

**Cause**: `flutter pub get` didn't complete  
**Solution**: Run again

```powershell
flutter pub get
```

---

### Error: "Failed to delete .dart_tool"

**Cause**: Files locked by another process  
**Solution**: Close all Flutter processes, then try again

```powershell
# Try again after closing VS Code/IDE
flutter clean
flutter pub get
```

---

### Web build hangs on "Compiling lib\main.dart"

**Cause**: Large app, normal but slow (takes 1-3 minutes first time)  
**Solution**: Wait patiently. If >10 minutes, Ctrl+C and try again

---

## 📱 BUILD FOR DIFFERENT PLATFORMS

### Android (APK)

```powershell
flutter build apk
# Output: "✓ Built .\build\app\outputs\flutter-apk\app-release.apk"
```

### iOS (IPA)

```powershell
flutter build ios
# Requires macOS environment
```

### Web (JavaScript)

```powershell
flutter build web
# Output: "√ Built build\web"
```

### Run on specific device

```powershell
# List devices
flutter devices

# Run on Chrome web
flutter run -d chrome

# Run on Android emulator
flutter run -d emulator-5554

# Run on iOS simulator
flutter run -d ios-simulator
```

---

## 🔒 PRODUCTION CHECKLIST

Before deploying:

```powershell
# 1. Full clean build
flutter clean
flutter pub get

# 2. Verify no errors
flutter analyze
# Should show: "X issues found." with 0 ERRORS

# 3. Build for target platform
flutter build web      # For web
flutter build apk      # For Android
flutter build ios      # For iOS

# 4. Check output size
ls -la build/web/main.dart.js
ls -la build/app/outputs/flutter-apk/

# 5. Test functionality
# - Image picking works
# - Authentication works
# - Database access works
# - File upload works
```

---

## 📊 PUBSPEC.YAML CHECKLIST

Your pubspec.yaml should have:

```yaml
environment:
  sdk: ">=3.2.0 <4.0.0"

dependencies:
  flutter:
    sdk: flutter

  # ✅ CORRECT
  image_picker: ^1.0.7 # Not image_cropper!
  firebase_auth: ^4.20.0
  cloud_firestore: ^4.17.0
  firebase_storage: ^11.7.0
  go_router: ^12.1.0
  flutter_riverpod: ^2.4.0
  riverpod: ^2.4.0

  # ❌ NOT PRESENT (old)
  # image_cropper: ^5.0.1
  # image_cropper_for_web: ^3.0.0
  # image_cropper_platform_interface: ^5.0.0
```

---

## 🎯 SUMMARY

**If Web Build Fails:**

```powershell
flutter pub cache clean
flutter clean
flutter pub get
flutter build web
```

**This workflow:**

1. ✅ Removes corrupted cached packages
2. ✅ Deletes local build artifacts
3. ✅ Installs fresh dependencies
4. ✅ Rebuilds entire web app
5. ✅ Takes 2-5 minutes total

**Success indicator**: `√ Built build\web`

---

**For additional help:** See [IMAGE_CROPPER_FIX_COMPLETE.md](IMAGE_CROPPER_FIX_COMPLETE.md) for detailed analysis and troubleshooting.
