# Application Santé Étudiant

Application mobile Flutter pour le suivi de la santé des étudiants.

## Fonctionnalités

✅ **Authentification**
- Inscription avec email et mot de passe
- Connexion
- Réinitialisation de mot de passe

✅ **Tableau de bord**
- Suivi des indicateurs quotidiens (sommeil, hydratation, activité, humeur)
- Affichage des statistiques

✅ **Dossier Médical**
- Groupe sanguin
- Allergies
- Antécédents médicaux
- Contacts d'urgence
- Traitements en cours

✅ **Rendez-vous**
- Liste des rendez-vous à venir
- Ajout/modification/suppression de rendez-vous
- Notifications de rappel

✅ **Rappels Santé**
- Rappels personnalisables (médicaments, hydratation, etc.)
- Activation/désactivation des rappels
- Configuration des horaires

✅ **Ressources**
- Conseils santé
- Contacts utiles d'urgence
- Liens vers ressources santé

## Configuration Firebase

### 1. Créer un projet Firebase

1. Allez sur https://console.firebase.google.com/
2. Créez un nouveau projet "sante-etudiant"
3. Activez Firebase Authentication (Email/Password)
4. Créez une base de données Cloud Firestore en mode test

### 2. Configuration Android

1. Dans la console Firebase, ajoutez une application Android
2. Package name: `com.example.sante_etudiant`
3. Téléchargez le fichier `google-services.json`
4. Placez-le dans `android/app/`

### 3. Configuration Web

1. Dans Firebase Console, créez une application Web
2. Copiez la configuration et ajoutez-la dans le code

### 4. Règles Firestore

Dans la console Firebase > Firestore Database > Règles, utilisez:

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
      
      match /{document=**} {
        allow read, write: if request.auth != null && request.auth.uid == userId;
      }
    }
  }
}
```

## Installation et lancement

```powershell
cd sante_etudiant
flutter pub get
flutter run -d chrome
```

## Technologies utilisées

- **Flutter** - Framework UI
- **Firebase Authentication** - Authentification
- **Cloud Firestore** - Base de données
- **Provider** - Gestion d'état
- **intl** - Internationalisation

## Auteur

Mehdi Chmiti - Projet de développement mobile
