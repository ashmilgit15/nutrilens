# Quick SHA-1 Fingerprint Guide for Google Sign-In

## Problem
You're getting a Gradle error due to Java 25 compatibility issues when trying to run `./gradlew signingReport`.

## Solution Options

### Option 1: Use Flutter Command (Recommended)
```bash
flutter build apk --debug
```
This will trigger a Gradle build and you can find the SHA-1 in the build output.

### Option 2: Use Android Studio
1. Open the `android` folder in Android Studio
2. Click on **Gradle** tab (right side)
3. Navigate to: `android` → `Tasks` → `android` → `signingReport`
4. Double-click `signingReport`
5. Look for SHA-1 in the output

### Option 3: Manual keytool Command
If you have Java JDK installed, find the keytool executable and run:

**Windows:**
```bash
"C:\Program Files\Java\jdk-XX\bin\keytool.exe" -list -v -keystore "%USERPROFILE%\.android\debug.keystore" -alias androiddebugkey -storepass android -keypass android
```

Replace `jdk-XX` with your actual JDK version folder.

### Option 4: Downgrade Java (If needed)
If you want to use Gradle commands directly:
1. Install Java 17 or Java 11 (LTS versions)
2. Set JAVA_HOME to point to the older version
3. Run `./gradlew signingReport` again

## What to Look For

The output will contain something like:
```
Certificate fingerprints:
     SHA1: AA:BB:CC:DD:EE:FF:00:11:22:33:44:55:66:77:88:99:AA:BB:CC:DD
     SHA256: ...
```

Copy the **SHA1** value (the part after "SHA1:").

## Adding SHA-1 to Firebase

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Select project: **ashmils-food-app-auth-12345**
3. Go to **Project Settings** (gear icon)
4. Scroll to **Your apps** section
5. Click on your Android app
6. Click **Add fingerprint**
7. Paste the SHA-1 value
8. Click **Save**

## Testing Without SHA-1

You can test **Email/Password authentication** without the SHA-1 fingerprint. Only **Google Sign-In** requires it.

To test Email/Password:
1. Enable Email/Password in Firebase Console
2. Run your app
3. Try signing up with any email/password
4. It should work immediately!

## Current Status

✅ Firebase project created
✅ Android app registered
✅ google-services.json added
✅ Gradle plugins configured
⏳ SHA-1 fingerprint needed (for Google Sign-In only)

## Quick Test Command

Try this to build and potentially see SHA-1 in output:
```bash
cd c:\Zerowaste mobile app
flutter build apk --debug --verbose
```

Look for "SHA1" or "Certificate fingerprints" in the output.
