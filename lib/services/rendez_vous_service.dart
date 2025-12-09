import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/rendez_vous.dart';

class RendezVousService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Ajouter un rendez-vous
  Future<String> ajouterRendezVous(String userId, RendezVous rendezVous) async {
    try {
      DocumentReference doc = await _firestore
          .collection('users')
          .doc(userId)
          .collection('rendez_vous')
          .add(rendezVous.toMap());
      return doc.id;
    } catch (e) {
      rethrow;
    }
  }

  // Modifier un rendez-vous
  Future<void> modifierRendezVous(
    String userId,
    String rendezVousId,
    RendezVous rendezVous,
  ) async {
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('rendez_vous')
          .doc(rendezVousId)
          .update(rendezVous.toMap());
    } catch (e) {
      rethrow;
    }
  }

  // Supprimer un rendez-vous
  Future<void> supprimerRendezVous(String userId, String rendezVousId) async {
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('rendez_vous')
          .doc(rendezVousId)
          .delete();
    } catch (e) {
      rethrow;
    }
  }

  // Récupérer tous les rendez-vous
  Stream<List<RendezVous>> streamRendezVous(String userId) {
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('rendez_vous')
        .orderBy('dateTime')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => RendezVous.fromFirestore(doc))
              .toList(),
        );
  }

  // Récupérer les rendez-vous à venir
  Stream<List<RendezVous>> streamRendezVousAvenir(String userId) {
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('rendez_vous')
        .where('dateTime', isGreaterThanOrEqualTo: Timestamp.now())
        .orderBy('dateTime')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => RendezVous.fromFirestore(doc))
              .toList(),
        );
  }

  // Récupérer un rendez-vous spécifique
  Future<RendezVous?> getRendezVous(String userId, String rendezVousId) async {
    try {
      DocumentSnapshot doc = await _firestore
          .collection('users')
          .doc(userId)
          .collection('rendez_vous')
          .doc(rendezVousId)
          .get();

      if (doc.exists) {
        return RendezVous.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      rethrow;
    }
  }
}
