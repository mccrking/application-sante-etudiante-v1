# 🏥 Application Santé Étudiant - GUIDE DE DÉMARRAGE RAPIDE

## ✅ Ce qui a été créé

L'application Flutter complète avec toutes les fonctionnalités demandées dans le cahier des charges :

### 📱 Fonctionnalités implémentées

1. **Authentification** ✅
   - Inscription avec email/mot de passe
   - Connexion
   - Réinitialisation de mot de passe
   - Déconnexion

2. **Tableau de bord** ✅
   - Suivi quotidien du sommeil (heures)
   - Suivi de l'hydratation (verres d'eau)
   - Suivi de l'activité physique (minutes)
   - Suivi de l'humeur (excellent/bien/moyen/mauvais)
   - Interface intuitive avec sliders

3. **Dossier Médical** ✅
   - Groupe sanguin
   - Liste des allergies
   - Antécédents médicaux
   - Contacts d'urgence (nom, téléphone, relation)
   - Traitements en cours (médicament, dosage, fréquence)

4. **Rendez-vous** ✅
   - Ajout de rendez-vous médicaux
   - Liste des rendez-vous à venir
   - Informations détaillées (date, heure, lieu, médecin)
   - Suppression de rendez-vous

5. **Rappels Santé** ✅
   - Création de rappels personnalisés
   - Types : médicament, hydratation, sommeil, autre
   - Configuration de l'heure
   - Activation/désactivation
   - Suppression

6. **Ressources** ✅
   - Conseils santé
   - Contacts d'urgence (SAMU, pompiers, etc.)
   - Liens utiles

## 🚀 DÉMARRAGE RAPIDE

### Option 1: Utiliser le script automatique (RECOMMANDÉ)

1. Ouvrez PowerShell dans le dossier `sante_etudiant`
2. Exécutez:
```powershell
.\run.ps1
```
3. Suivez les instructions à l'écran

### Option 2: Manuel

1. Ajoutez Flutter au PATH:
```powershell
$env:Path = "C:\Users\User\flutter\bin;" + $env:Path
```

2. Installez les dépendances:
```powershell
flutter pub get
```

3. Lancez sur Chrome:
```powershell
flutter run -d chrome
```

## ⚙️ CONFIGURATION FIREBASE (IMPORTANT!)

**⚠️ L'application NE FONCTIONNERA PAS sans Firebase configuré!**

### Étapes essentielles:

1. **Lisez le fichier `FIREBASE_SETUP.md`** - Il contient toutes les étapes détaillées

2. **En résumé:**
   - Créez un projet sur https://console.firebase.google.com/
   - Activez "Authentication" (Email/Password)
   - Créez une base de données "Firestore" (mode test)
   - Créez une application Web dans Firebase
   - Copiez la configuration dans `lib/firebase_options.dart`
   - Configurez les règles Firestore (voir FIREBASE_SETUP.md)

3. **Temps estimé:** 10-15 minutes

## 📁 Structure du Projet

```
sante_etudiant/
├── lib/
│   ├── models/              # Modèles de données
│   ├── services/            # Services Firebase (CRUD)
│   ├── providers/           # Gestion d'état (Provider)
│   ├── screens/            # Toutes les pages de l'app
│   │   ├── auth/           # Login, Register, Reset
│   │   ├── dashboard/      # Tableau de bord
│   │   ├── dossier_medical/
│   │   ├── rendez_vous/
│   │   ├── rappels/
│   │   └── ressources/
│   ├── firebase_options.dart  # ⚠️ À CONFIGURER
│   └── main.dart           # Point d'entrée
├── pubspec.yaml            # Dépendances
├── README.md              # Documentation générale
├── FIREBASE_SETUP.md      # Guide Firebase détaillé
└── run.ps1               # Script de lancement

```

## 🛠️ Technologies Utilisées

- **Flutter 3.38.4** - Framework UI
- **Firebase Authentication** - Gestion des utilisateurs
- **Cloud Firestore** - Base de données NoSQL
- **Provider** - Gestion d'état
- **intl** - Formatage des dates (français)
- **fl_chart** - Pour graphiques futurs
- **flutter_local_notifications** - Notifications (base)

## 📝 Utilisation de l'Application

### Première utilisation

1. Lancez l'application
2. Cliquez sur "S'inscrire"
3. Entrez votre email et mot de passe (min 6 caractères)
4. Vous êtes automatiquement connecté!

### Navigation

L'application utilise une barre de navigation en bas avec 5 sections:
- 📊 Tableau de bord
- 🏥 Dossier médical
- 📅 Rendez-vous
- 🔔 Rappels
- ℹ️ Ressources

### Saisie des données

- **Dashboard**: Cliquez sur chaque carte pour saisir vos données
- **Dossier médical**: Utilisez les boutons "+" pour ajouter des informations
- **Rendez-vous**: Bouton "+" flottant en bas à droite
- **Rappels**: Bouton "+" flottant en bas à droite

## 🐛 Résolution de Problèmes

### "No Firebase App has been created"
➜ Configurez Firebase (voir FIREBASE_SETUP.md)

### "Permission denied" sur Firestore
➜ Vérifiez les règles Firestore dans la console Firebase

### L'application ne se lance pas
➜ Vérifiez que Flutter est installé: `flutter doctor`

### Erreur sur Chrome
➜ Assurez-vous que Chrome est installé et à jour

## 📊 Données Stockées

Toutes les données sont stockées dans Firestore:
- `/users/{userId}` - Profil utilisateur
- `/users/{userId}/dossier_medical/info` - Dossier médical
- `/users/{userId}/rendez_vous/{id}` - Rendez-vous
- `/users/{userId}/indicateurs_sante/{date}` - Indicateurs quotidiens
- `/users/{userId}/rappels/{id}` - Rappels

## 🔐 Sécurité

- Les données sont protégées par Firebase Authentication
- Chaque utilisateur ne peut accéder qu'à SES données
- Les règles Firestore empêchent l'accès non autorisé
- Les mots de passe sont hashés par Firebase

## 🎯 Prochaines Étapes Possibles

- [ ] Graphiques d'évolution (avec fl_chart)
- [ ] Notifications push réelles
- [ ] Mode hors ligne
- [ ] Export PDF du dossier médical
- [ ] Thème sombre
- [ ] Rappels récurrents avancés

## 📞 Support

Pour toute question sur le code:
- Consultez les commentaires dans les fichiers
- Vérifiez la documentation Firebase
- Consultez la documentation Flutter

## ✨ Félicitations!

Vous avez maintenant une application complète de gestion de santé étudiante! 

**Prochaine action:** Configurez Firebase et testez l'application! 🚀
