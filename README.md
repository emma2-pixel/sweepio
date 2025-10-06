# Sweepio — Flutter + Firebase (squelette avancé)

Ce dépôt contient une **base prête à connecter à Firebase** avec :
- Auth (email + Google), squelette de pages famille-friendly
- Foyers, pièces, tâches (Firestore)
- Invitations QR (côté consommation)
- Pages complètes : accueil, choix foyer, création, pièces, tâches, réglages

## Démarrer

1. Installer Flutter 3.24+ et Dart 3.2+
2. Créer un projet Firebase (iOS & Android) et lancer :
   ```bash
   flutterfire configure
   ```
   → Cela génère `lib/core/firebase/firebase_options.dart` (remplace le stub).
3. Activer dans Firebase Console :
   - **Authentication** → Email/Password + Google
   - **Firestore** en mode production
4. `flutter pub get && flutter run`

## (Optionnel) Règles & Emulateurs

- `firebase/firestore.rules` → déployer avec `firebase deploy --only firestore:rules`
- Utiliser `firebase emulators:start` pour tester en local.

## Prochaines étapes
- Implémenter la génération d'invitations (QR + lien) côté Chef du foyer.
- Étendre les Cloud Functions (coins, classement, notifications).
- Ajouter RevenueCat si vous ciblez un Premium.
