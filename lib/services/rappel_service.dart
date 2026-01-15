import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/rappel.dart';
import 'notification_service.dart';

class RappelService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final NotificationService _notificationService = NotificationService();

  // Ajouter un rappel
  Future<String> ajouterRappel(String userId, Rappel rappel) async {
    try {
      DocumentReference doc = await _firestore
          .collection('users')
          .doc(userId)
          .collection('rappels')
          .add(rappel.toMap());
      
      // Programmer la notification
      final rappelAvecId = Rappel(
        id: doc.id,
        titre: rappel.titre,
        type: rappel.type,
        heureRappel: rappel.heureRappel,
        joursSemaine: rappel.joursSemaine,
        actif: rappel.actif,
      );
      await _notificationService.scheduleRappel(rappelAvecId);
      
      return doc.id;
    } catch (e) {
      rethrow;
    }
  }

  // Modifier un rappel
  Future<void> modifierRappel(
    String userId,
    String rappelId,
    Rappel rappel,
  ) async {
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('rappels')
          .doc(rappelId)
          .update(rappel.toMap());
      
      // Reprogrammer la notification
      final rappelAvecId = Rappel(
        id: rappelId,
        titre: rappel.titre,
        type: rappel.type,
        heureRappel: rappel.heureRappel,
        joursSemaine: rappel.joursSemaine,
        actif: rappel.actif,
      );
      await _notificationService.scheduleRappel(rappelAvecId);
    } catch (e) {
      rethrow;
    }
  }

  // Supprimer un rappel
  Future<void> supprimerRappel(String userId, String rappelId) async {
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('rappels')
          .doc(rappelId)
          .delete();
      
      // Annuler les notifications
      await _notificationService.cancelRappel(rappelId);
    } catch (e) {
      rethrow;
    }
  }

  // Activer/désactiver un rappel
  Future<void> toggleRappel(String userId, String rappelId, bool actif) async {
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('rappels')
          .doc(rappelId)
          .update({'actif': actif});
      
      // Récupérer le rappel complet pour reprogrammer
      final rappel = await getRappel(userId, rappelId);
      if (rappel != null) {
        await _notificationService.scheduleRappel(rappel);
      }
    } catch (e) {
      rethrow;
    }
  }

  // Récupérer tous les rappels
  Stream<List<Rappel>> streamRappels(String userId) {
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('rappels')
        .orderBy('heureRappel')
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map((doc) => Rappel.fromFirestore(doc)).toList(),
        );
  }

  // Récupérer les rappels actifs
  Stream<List<Rappel>> streamRappelsActifs(String userId) {
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('rappels')
        .where('actif', isEqualTo: true)
        .orderBy('heureRappel')
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map((doc) => Rappel.fromFirestore(doc)).toList(),
        );
  }

  // Récupérer un rappel spécifique
  Future<Rappel?> getRappel(String userId, String rappelId) async {
    try {
      DocumentSnapshot doc = await _firestore
          .collection('users')
          .doc(userId)
          .collection('rappels')
          .doc(rappelId)
          .get();

      if (doc.exists) {
        return Rappel.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      rethrow;
    }
  }
}
