# ⚡ Configuration Firebase Express (5 minutes)

## Étape 1: Créer le Projet (2 min)

1. Allez sur https://console.firebase.google.com/
2. Cliquez "Ajouter un projet"
3. Nom: `sante-etudiant`
4. Désactivez Google Analytics (pas nécessaire)
5. Créez le projet

## Étape 2: Activer l'Authentification (30 sec)

1. Menu gauche → "Authentication"
2. Bouton "Commencer"
3. Onglet "Sign-in method"
4. Cliquez sur "E-mail/Mot de passe"
5. Activez le premier toggle (pas le deuxième)
6. "Enregistrer"

## Étape 3: Créer Firestore (1 min)

1. Menu gauche → "Firestore Database"
2. "Créer une base de données"
3. Choisir "Démarrer en mode test"
4. Région: "europe-west" (ou la plus proche)
5. "Activer"

## Étape 4: Configurer l'App Web (1 min)

1. Dans Paramètres projet (⚙️) → "Vos applications"
2. Cliquez sur l'icône Web `</>`
3. Nom: `sante-etudiant-web`
4. NE PAS cocher Firebase Hosting
5. "Enregistrer l'application"

## Étape 5: Copier la Config (1 min)

Vous verrez un code comme celui-ci:

```javascript
const firebaseConfig = {
  apiKey: "AIzaSyABC123...",
  authDomain: "sante-etudiant-abc.firebaseapp.com",
  projectId: "sante-etudiant-abc",
  storageBucket: "sante-etudiant-abc.appspot.com",
  messagingSenderId: "123456789",
  appId: "1:123456789:web:abc123"
};
```

**Ouvrez:** `lib/firebase_options.dart`

**Remplacez les valeurs dans `web` ET `android`:**

```dart
static const FirebaseOptions web = FirebaseOptions(
  apiKey: 'AIzaSyABC123...',  // ← Votre apiKey
  authDomain: 'sante-etudiant-abc.firebaseapp.com',  // ← Votre authDomain
  projectId: 'sante-etudiant-abc',  // ← Votre projectId
  storageBucket: 'sante-etudiant-abc.appspot.com',  // ← Votre storageBucket
  messagingSenderId: '123456789',  // ← Votre messagingSenderId
  appId: '1:123456789:web:abc123',  // ← Votre appId
);

static const FirebaseOptions android = FirebaseOptions(
  apiKey: 'AIzaSyABC123...',  // ← MÊMES valeurs
  appId: '1:123456789:web:abc123',
  messagingSenderId: '123456789',
  projectId: 'sante-etudiant-abc',
  storageBucket: 'sante-etudiant-abc.appspot.com',
);
```

**Sauvegardez le fichier!**

## Étape 6: Règles Firestore (30 sec)

1. Dans Firestore Database → onglet "Règles"
2. Remplacez TOUT le contenu par:

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId}/{document=**} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
  }
}
```

3. "Publier"

## ✅ C'EST TOUT!

**Lancez l'application:**

```powershell
.\run.ps1
```

OU

```powershell
flutter run -d chrome
```

## 🎉 Première Utilisation

1. L'app s'ouvre dans Chrome
2. Cliquez "S'inscrire"
3. Email: `test@test.com`
4. Mot de passe: `test123` (min 6 caractères)
5. Vous êtes connecté!

## ❓ Problèmes?

### Erreur "No Firebase App"
→ Vous avez oublié de modifier `firebase_options.dart`

### Erreur "Permission denied"
→ Vérifiez les règles Firestore (Étape 6)

### App ne démarre pas
→ Vérifiez: `flutter doctor`

## 📝 Note

Les règles en mode test expirent après 30 jours. Pour prolonger, retournez dans Règles Firestore et republiez.

---

**Temps total: 5-7 minutes** ⏱️

**Difficulté: Facile** ⭐
