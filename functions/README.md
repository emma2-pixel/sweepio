# Cloud Functions — Sweepio

Fonctions fournies :
- **onTaskEvent** : déclenchée sur `households/{hid}/task_events/{eid}`
  - Crédite des **coins**, met à jour la **streak** et les **classements** (semaine/mois).
- **rcWebhook** : HTTP — à configurer dans **RevenueCat** (webhook)
  - Met à jour `households/{hid}.premium` et `premiumExpirationAt`.

## Développement
```
cd functions
npm install
npm run build
firebase emulators:start --only functions
```
