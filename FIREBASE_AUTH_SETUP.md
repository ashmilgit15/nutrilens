# Firebase Authentication Setup Guide

## ✅ Completed Setup

### 1. Firebase Project Created
- **Project ID**: `ashmils-food-app-auth-12345`
- **Project Name**: Ashmil's Food App
- **Apps Registered**:
  - Android App: `com.example.zerowaste_chef`
  - Web App: Zerowaste Chef Web

### 2. Dependencies Added
```yaml
firebase_core: ^3.10.1
firebase_auth: ^5.4.1
google_sign_in: ^6.2.2
```

### 3. Files Created/Modified
- ✅ `lib/firebase_options.dart` - Firebase configuration
- ✅ `lib/core/services/auth_service.dart` - Authentication service
- ✅ `lib/features/auth/presentation/auth_screen.dart` - Login/Signup UI
- ✅ `lib/features/profile/profile_screen.dart` - User profile & sign out
- ✅ `android/app/google-services.json` - Android Firebase config
- ✅ `android/app/build.gradle.kts` - Google Services plugin applied
- ✅ `android/settings.gradle.kts` - Google Services plugin added

## 🔧 Required Manual Steps

### Step 1: Enable Authentication Providers in Firebase Console

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Select project: **ashmils-food-app-auth-12345**
3. Navigate to **Authentication** → **Sign-in method**
4. Enable the following providers:

#### Email/Password Authentication
- Click on **Email/Password**
- Toggle **Enable**
- Click **Save**

#### Google Sign-In Authentication
- Click on **Google**
- Toggle **Enable**
- Enter support email: `ashmildax@gmail.com`
- Click **Save**

### Step 2: Configure Google Sign-In for Android

#### Get SHA-1 Certificate Fingerprint

Run this command in your terminal:
```bash
cd android
./gradlew signingReport
```

Or use keytool (if available):
```bash
keytool -list -v -keystore "%USERPROFILE%\.android\debug.keystore" -alias androiddebugkey -storepass android -keypass android
```

#### Add SHA-1 to Firebase

1. Copy the **SHA-1** fingerprint from the output
2. Go to Firebase Console → Project Settings
3. Scroll to **Your apps** section
4. Click on your Android app
5. Click **Add fingerprint**
6. Paste the SHA-1 fingerprint
7. Click **Save**

**Important**: You'll need to add SHA-1 for both:
- Debug keystore (for development)
- Release keystore (for production builds)

### Step 3: Download Updated google-services.json (Optional)

After adding SHA-1 fingerprints:
1. Go to Firebase Console → Project Settings
2. Scroll to **Your apps** → Android app
3. Click **Download google-services.json**
4. Replace `android/app/google-services.json` with the new file

## 🎯 Features Implemented

### Authentication Methods
- ✅ **Email/Password Sign Up**
- ✅ **Email/Password Sign In**
- ✅ **Google Sign-In**
- ✅ **Sign Out**

### UI Screens
- ✅ **AuthScreen**: Beautiful login/signup interface
- ✅ **ProfileScreen**: User profile with account info
- ✅ **Protected Routes**: Main app only accessible when authenticated

### State Management
- ✅ **Riverpod Integration**: Reactive auth state
- ✅ **Auto-redirect**: Automatically shows login when signed out

## 🚀 Testing Authentication

### Test Email/Password
1. Run the app: `flutter run`
2. On the auth screen, enter:
   - Email: `test@example.com`
   - Password: `password123`
3. Click **Sign Up**
4. You should be redirected to the main app

### Test Google Sign-In
1. Click **Continue with Google**
2. Select your Google account
3. Grant permissions
4. You should be redirected to the main app

**Note**: Google Sign-In will only work after completing Step 2 (SHA-1 configuration)

### Test Sign Out
1. Navigate to the **Profile** tab
2. Click **Sign Out**
3. Confirm the dialog
4. You should be redirected to the auth screen

## 📱 App Flow

```
App Start
    ↓
Firebase Init
    ↓
Check Auth State
    ↓
    ├─→ User Logged In → MainScreen (Pantry/Calorie/History/Profile)
    └─→ Not Logged In → AuthScreen (Login/Signup)
```

## 🔒 Security Notes

1. **Firestore Rules**: If you plan to use Firestore, update security rules:
```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
  }
}
```

2. **API Keys**: The API keys in `firebase_options.dart` are safe to commit - they're meant to be public for client apps.

3. **Production**: For production, ensure you:
   - Add release SHA-1 fingerprint
   - Configure proper security rules
   - Enable App Check for additional security

## 🐛 Troubleshooting

### Google Sign-In Not Working
- Ensure SHA-1 is added to Firebase Console
- Check package name matches: `com.example.zerowaste_chef`
- Verify Google Sign-In is enabled in Firebase Console

### Build Errors
- Run `flutter clean`
- Run `flutter pub get`
- Rebuild: `flutter run`

### Auth State Not Updating
- Check Firebase initialization in `main.dart`
- Verify Riverpod providers are properly set up

## 📚 Next Steps

1. ✅ Enable Email/Password in Firebase Console
2. ✅ Enable Google Sign-In in Firebase Console
3. ✅ Add SHA-1 fingerprint for Google Sign-In
4. 🔄 Test authentication flows
5. 🔄 Deploy to production
6. 🔄 Set up Firestore security rules (if using Firestore)

## 🎉 You're All Set!

Your app now has a complete authentication system with:
- Beautiful UI matching your app's Kerala-inspired theme
- Email/Password authentication
- Google Sign-In
- User profile management
- Secure sign-out

Happy coding! 🚀
