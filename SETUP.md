# EZ Bank Setup Guide

## Quick Setup Instructions

After cloning this project, follow these steps to fix configuration issues:

### 1. Update Flutter SDK Path

Replace `<FLUTTER_SDK_PATH>` with your actual Flutter installation path in:

**android/local.properties:**
```
flutter.sdk=/path/to/your/flutter
```

**Example:**
- macOS: `flutter.sdk=/Users/yourname/flutter`
- Windows: `flutter.sdk=C:\flutter`
- Linux: `flutter.sdk=/home/yourname/flutter`

### 2. Clean and Regenerate Flutter Files

Run these commands in the project root:

```bash
flutter clean
flutter pub get
```

This will regenerate:
- `.dart_tool/` directory
- `.flutter-plugins` file
- `.flutter-plugins-dependencies` file
- Platform-specific generated files

### 3. IDE Configuration (Optional)

**For IntelliJ/Android Studio:**
- Open the project
- Go to File → Project Structure → SDKs
- Add/update Flutter SDK path

**For VS Code:**
- The `${workspaceFolder}` variable should work automatically
- If issues persist, update Flutter extension

### 4. Platform-Specific Setup

**Android:**
- Ensure Android SDK is installed
- Update SDK paths in `android/local.properties` if needed

**iOS (macOS only):**
- Run `cd ios && pod install`

### 5. Verify Setup

```bash
flutter doctor
flutter run
```

## Common Issues

- **Build errors:** Run `flutter clean && flutter pub get`
- **Plugin errors:** Delete `pubspec.lock` and run `flutter pub get`
- **Path issues:** Ensure all paths use forward slashes, even on Windows

## Demo Credentials

- Username: `johndoe`
- Password: `Password1`

Additional demo users available in `assets/data/users.json`