# Play Store Deployment Guide

## 1. Deploy the Flask Backend First

The Android app must call a public HTTPS backend, not `127.0.0.1`.

Deploy the backend using the existing files:

```powershell
pip install -r requirements.txt
gunicorn app:app
```

On Render, use:

```text
Build command: pip install -r requirements.txt
Start command: gunicorn app:app
Health check: /health
```

Copy your backend URL, for example:

```text
https://career-guidance-api.onrender.com
```

## 2. Change the Android Package Name

Before publishing, change this in `android/app/build.gradle.kts`:

```kotlin
applicationId = "com.example.career_guidance"
namespace = "com.example.career_guidance"
```

Use a unique permanent package name, for example:

```kotlin
applicationId = "com.yourname.careerai"
namespace = "com.yourname.careerai"
```

Important: Google Play package names are permanent after upload.

## 3. Create a Release Upload Key

Run this in PowerShell:

```powershell
keytool -genkey -v -keystore "$env:USERPROFILE\upload-keystore.jks" -storetype JKS -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

Keep the password safe. You need it for future app updates.

## 4. Create `android/key.properties`

Create this file:

```text
android/key.properties
```

Put your real passwords in it:

```properties
storePassword=YOUR_STORE_PASSWORD
keyPassword=YOUR_KEY_PASSWORD
keyAlias=upload
storeFile=C:\\Users\\shahu\\upload-keystore.jks
```

Do not upload `key.properties` or `.jks` files to GitHub.

## 5. Build the Play Store App Bundle

Use your deployed backend URL:

```powershell
flutter clean
flutter pub get
flutter build appbundle --release --dart-define=API_BASE_URL=https://career-guidance-api.onrender.com
```

The file to upload is:

```text
build/app/outputs/bundle/release/app-release.aab
```

## 6. Create the App in Google Play Console

1. Open Google Play Console.
2. Create app.
3. Enter app name: `CareerAI`.
4. Choose app, not game.
5. Choose free or paid.
6. Accept Play App Signing.
7. Complete dashboard tasks:
   - Store listing
   - App category
   - Contact details
   - Privacy policy
   - Data safety
   - Content rating
   - Target audience
   - Testing track or production release

## 7. Upload the AAB

Go to:

```text
Test and release > Production > Create new release
```

Upload:

```text
app-release.aab
```

Add release notes and submit for review.

## Before Upload Checklist

- Backend URL is public HTTPS.
- Android internet permission exists.
- App label is `CareerAI`.
- Package name is not `com.example...`.
- App bundle is release-signed.
- Privacy policy is ready.
- Screenshots are ready.
- Version number is correct in `pubspec.yaml`.
