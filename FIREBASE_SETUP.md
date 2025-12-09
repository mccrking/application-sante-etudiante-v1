# Configuration Firebase - Guide Étape par Étape

## 1. Créer un Projet Firebase

1. Allez sur https://console.firebase.google.com/
2. Cliquez sur "Ajouter un projet"
3. Nom du projet: `sante-etudiant` (ou autre nom de votre choix)
4. Acceptez les conditions et créez le projet

## 2. Activer l'Authentification

1. Dans la console Firebase, allez dans "Authentication"
2. Cliquez sur "Commencer"
3. Dans l'onglet "Sign-in method", activez "E-mail/Mot de passe"
4. Cliquez sur "Enregistrer"

## 3. Créer la Base de Données Firestore

1. Dans la console Firebase, allez dans "Firestore Database"
2. Cliquez sur "Créer une base de données"
3. Choisissez "Démarrer en mode test" (pour le développement)
4. Sélectionnez une région (par exemple: europe-west)
5. Cliquez sur "Activer"

## 4. Configuration Web (Recommandé pour tester rapidement)

1. Dans la console Firebase, allez dans les paramètres du projet (icône engrenage)
2. Faites défiler jusqu'à "Vos applications"
3. Cliquez sur l'icône Web `</>`
4. Nom de l'application: `sante-etudiant-web`
5. Copiez la configuration Firebase qui s'affiche

6. Ouvrez le fichier `lib/firebase_options.dart` dans votre projet
7. Remplacez les valeurs dans `web` avec vos valeurs:

```dart
static const FirebaseOptions web = FirebaseOptions(
  apiKey: 'VOTRE_API_KEY_ICI',
  authDomain: 'votre-projet.firebaseapp.com',
  projectId: 'votre-projet-id',
  storageBucket: 'votre-projet.appspot.com',
  messagingSenderId: '123456789',
  appId: '1:123456789:web:abcdef',
);
```

## 5. Configuration Android (Optionnel)

1. Dans la console Firebase, cliquez sur "Ajouter une application"
2. Sélectionnez l'icône Android
3. Package Android: `com.example.sante_etudiant`
4. Téléchargez `google-services.json`
5. Placez le fichier dans `android/app/`
6. Suivez les instructions pour modifier `android/build.gradle` et `android/app/build.gradle`

## 6. Configurer les Règles Firestore

1. Dans Firestore Database, allez dans l'onglet "Règles"
2. Remplacez le contenu par:

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Règles pour les utilisateurs
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
      
      // Sous-collections accessibles uniquement par l'utilisateur
      match /dossier_medical/{document=**} {
        allow read, write: if request.auth != null && request.auth.uid == userId;
      }
      
      match /rendez_vous/{document=**} {
        allow read, write: if request.auth != null && request.auth.uid == userId;
      }
      
      match /indicateurs_sante/{document=**} {
        allow read, write: if request.auth != null && request.auth.uid == userId;
      }
      
      match /rappels/{document=**} {
        allow read, write: if request.auth != null && request.auth.uid == userId;
      }
    }
  }
}
```

3. Cliquez sur "Publier"

## 7. Tester l'Application

1. Ouvrez PowerShell dans le dossier `sante_etudiant`
2. Ajoutez Flutter au PATH (si pas déjà fait):
```powershell
$env:Path = "C:\Users\User\flutter\bin;" + $env:Path
```

3. Installez les dépendances:
```powershell
flutter pub get
```

4. Lancez l'application sur Chrome:
```powershell
flutter run -d chrome
```

## 8. Créer un Premier Utilisateur

1. L'application devrait s'ouvrir dans Chrome
2. Cliquez sur "S'inscrire"
3. Entrez un email et un mot de passe (min 6 caractères)
4. Vous serez automatiquement connecté après l'inscription

## Résolution de Problèmes

### Erreur: "No Firebase App"
- Vérifiez que vous avez bien configuré `firebase_options.dart` avec vos vraies valeurs

### Erreur: "Permission denied"
- Vérifiez que les règles Firestore sont bien configurées
- Assurez-vous d'être connecté avec un compte

### L'application ne se lance pas
- Vérifiez que Flutter est bien dans le PATH
- Essayez `flutter doctor` pour voir les problèmes éventuels
- Utilisez Chrome pour le développement web (plus rapide)

## Notes Importantes

⚠️ **Mode Test**: Les règles en mode test permettent l'accès pendant 30 jours. Après, vous devrez les mettre à jour.

⚠️ **Sécurité**: Ne partagez JAMAIS vos clés API publiquement (notamment sur GitHub). Pour la production, utilisez des règles Firestore plus strictes.

✅ **Prêt**: Une fois la configuration terminée, vous pouvez utiliser toutes les fonctionnalités de l'application!
