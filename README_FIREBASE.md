# Configuration Firebase & RevenueCat

## Firebase
1. `dart pub global activate flutterfire_cli`
2. `flutter pub get`
3. `flutterfire configure` → remplace `lib/firebase_options.dart` (placeholder)
4. Android : `google-services.json` • iOS : `GoogleService-Info.plist`
5. `firebase deploy --only firestore:rules`

## Cloud Functions
```
cd functions
npm install
npm run build
firebase deploy --only functions
```

## Webhook RevenueCat (signature HMAC)
- Définissez le secret :
```
firebase functions:config:set rc.webhook_secret="VOTRE_SECRET_WEBHOOK"
firebase deploy --only functions
```
- RevenueCat → Webhooks → URL : `https://<region>-<project-id>.cloudfunctions.net/rcWebhook`

## Intégration RevenueCat côté app
- `lib/core/revenuecat/rc_service.dart` → renseignez `publicSdkKey`.
- L’app se connecte avec l’`app_user_id = household_<hid>` (entitlement par foyer).
- Paywall : `lib/features/premium/paywall_page.dart`
