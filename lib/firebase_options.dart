import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:firebase_core/firebase_core.dart';

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    // Pour Android
    return android;
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyBRJ4j5b-WxhJw8oo4kWg37oJTwYXDZz4c',
    authDomain: 'sante-etudiant.firebaseapp.com',
    projectId: 'sante-etudiant',
    storageBucket: 'sante-etudiant.firebasestorage.app',
    messagingSenderId: '928993366746',
    appId: '1:928993366746:web:0392b80f663a35af28cbe3',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBRJ4j5b-WxhJw8oo4kWg37oJTwYXDZz4c',
    appId: '1:928993366746:web:0392b80f663a35af28cbe3',
    messagingSenderId: '928993366746',
    projectId: 'sante-etudiant',
    storageBucket: 'sante-etudiant.firebasestorage.app',
  );
}
