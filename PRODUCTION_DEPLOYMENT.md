# Swami Astro — Production Deployment Guide

This repository contains three synchronized applications:
1. **`laravel_backend/`** — Shared Laravel API, Sanctum Auth, RBAC, Wallet Billing & WebRTC Signaling Server (`https://swamiastroserver.swamiwebcraft.com`).
2. **`flutter_app/`** — Customer Mobile App (`com.swamiastro.swami_astro`).
3. **`astrologer_app/`** — Acharya Partner & RBAC Admin Mobile App (`com.swamiastro.swami_astro_acharya`).

---

## 1. Laravel Production Server (`laravel_backend/`)

1. Copy `.env.production.example` to `.env` on the production server and fill in database credentials, TURN credentials, and CORS origins:
   - `APP_ENV=production`
   - `APP_DEBUG=false`
   - `OTP_DEMO_ENABLED=false` (disables hardcoded `1234` demo OTP & hides `demo_otp` in JSON responses; wire your SMS provider inside `AuthController::sendOtp` & `AstrologerAuthController::sendOtp`)
   - `SIGNUP_WALLET_BONUS=0` (set promotional bonus if desired)
   - `WEBRTC_TURN_URL`, `WEBRTC_TURN_USERNAME`, `WEBRTC_TURN_CREDENTIAL`, `WS_SIGNALING_URL`
2. Run setup and optimization commands:
   ```bash
   composer install --no-dev --optimize-autoloader
   php artisan key:generate --force
   php artisan migrate --force
   php artisan db:seed --force
   php artisan storage:link
   php artisan config:cache
   php artisan route:cache
   php artisan view:cache
   ```
3. Verify server health via `GET https://swamiastroserver.swamiwebcraft.com/api/v1/health` (`status: ok`, `database: connected`).
4. Immediately rotate default seeded admin & astrologer passwords (`9000000001`, `9000000002`, `9876540001`) after initial login.

---

## 2. Android Release Signing (`flutter_app/` & `astrologer_app/`)

Both `flutter_app/android/app/build.gradle.kts` and `astrologer_app/android/app/build.gradle.kts` automatically use `android/key.properties` for release signing when present:

```properties
storePassword=<keystore-password>
keyPassword=<key-password>
keyAlias=<key-alias>
storeFile=<path-to-upload-keystore.jks>
```

> Release builds (`--release`) automatically hide dev/demo quick-login shortcuts (`!kReleaseMode`) unless explicitly built with `--dart-define=ENABLE_DEMO_MODE=true`, and set `android:allowBackup="false"`.

Build release APK / App Bundles:
```bash
# Customer App
cd flutter_app
flutter build appbundle --release

# Astrologer + Admin App
cd ../astrologer_app
flutter build appbundle --release
```
