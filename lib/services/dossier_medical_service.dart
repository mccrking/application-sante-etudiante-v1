import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/dossier_medical.dart';

class DossierMedicalService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Récupérer le dossier médical
  Future<DossierMedical> getDossierMedical(String userId) async {
    try {
      DocumentSnapshot doc = await _firestore
          .collection('users')
          .doc(userId)
          .collection('dossier_medical')
          .doc('info')
          .get();

      if (doc.exists) {
        return DossierMedical.fromFirestore(doc);
      }
      return DossierMedical();
    } catch (e) {
      rethrow;
    }
  }

  // Stream du dossier médical
  Stream<DossierMedical> streamDossierMedical(String userId) {
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('dossier_medical')
        .doc('info')
        .snapshots()
        .map((doc) {
          if (doc.exists) {
            return DossierMedical.fromFirestore(doc);
          }
          return DossierMedical();
        });
  }

  // Mettre à jour le dossier médical
  Future<void> updateDossierMedical(
    String userId,
    DossierMedical dossier,
  ) async {
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('dossier_medical')
          .doc('info')
          .set(dossier.toMap(), SetOptions(merge: true));
    } catch (e) {
      rethrow;
    }
  }

  // Ajouter une allergie
  Future<void> ajouterAllergie(String userId, String allergie) async {
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('dossier_medical')
          .doc('info')
          .update({
            'allergies': FieldValue.arrayUnion([allergie]),
          });
    } catch (e) {
      rethrow;
    }
  }

  // Supprimer une allergie
  Future<void> supprimerAllergie(String userId, String allergie) async {
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('dossier_medical')
          .doc('info')
          .update({
            'allergies': FieldValue.arrayRemove([allergie]),
          });
    } catch (e) {
      rethrow;
    }
  }

  // Ajouter un antécédent
  Future<void> ajouterAntecedent(String userId, String antecedent) async {
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('dossier_medical')
          .doc('info')
          .update({
            'antecedents': FieldValue.arrayUnion([antecedent]),
          });
    } catch (e) {
      rethrow;
    }
  }

  // Supprimer un antécédent
  Future<void> supprimerAntecedent(String userId, String antecedent) async {
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('dossier_medical')
          .doc('info')
          .update({
            'antecedents': FieldValue.arrayRemove([antecedent]),
          });
    } catch (e) {
      rethrow;
    }
  }
}
