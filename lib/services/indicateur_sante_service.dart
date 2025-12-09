import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/indicateur_sante.dart';

class IndicateurSanteService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Ajouter ou mettre à jour les indicateurs du jour
  Future<void> sauvegarderIndicateurs(
    String userId,
    IndicateurSante indicateurs,
  ) async {
    try {
      // Normaliser la date à minuit pour grouper par jour
      DateTime dateNormalisee = DateTime(
        indicateurs.date.year,
        indicateurs.date.month,
        indicateurs.date.day,
      );

      String docId = dateNormalisee.toIso8601String().split('T')[0];

      await _firestore
          .collection('users')
          .doc(userId)
          .collection('indicateurs_sante')
          .doc(docId)
          .set({
            ...indicateurs.toMap(),
            'date': Timestamp.fromDate(dateNormalisee),
          }, SetOptions(merge: true));
    } catch (e) {
      rethrow;
    }
  }

  // Récupérer les indicateurs d'un jour spécifique
  Future<IndicateurSante?> getIndicateursJour(
    String userId,
    DateTime date,
  ) async {
    try {
      DateTime dateNormalisee = DateTime(date.year, date.month, date.day);
      String docId = dateNormalisee.toIso8601String().split('T')[0];

      DocumentSnapshot doc = await _firestore
          .collection('users')
          .doc(userId)
          .collection('indicateurs_sante')
          .doc(docId)
          .get();

      if (doc.exists) {
        return IndicateurSante.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      rethrow;
    }
  }

  // Stream des indicateurs du jour
  Stream<IndicateurSante?> streamIndicateursJour(String userId, DateTime date) {
    DateTime dateNormalisee = DateTime(date.year, date.month, date.day);
    String docId = dateNormalisee.toIso8601String().split('T')[0];

    return _firestore
        .collection('users')
        .doc(userId)
        .collection('indicateurs_sante')
        .doc(docId)
        .snapshots()
        .map((doc) {
          if (doc.exists) {
            return IndicateurSante.fromFirestore(doc);
          }
          return null;
        });
  }

  // Récupérer les indicateurs de la semaine
  Stream<List<IndicateurSante>> streamIndicateursSemaine(String userId) {
    DateTime now = DateTime.now();
    DateTime debutSemaine = now.subtract(Duration(days: 7));

    return _firestore
        .collection('users')
        .doc(userId)
        .collection('indicateurs_sante')
        .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(debutSemaine))
        .orderBy('date', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => IndicateurSante.fromFirestore(doc))
              .toList(),
        );
  }

  // Récupérer les indicateurs du mois
  Stream<List<IndicateurSante>> streamIndicateursMois(String userId) {
    DateTime now = DateTime.now();
    DateTime debutMois = DateTime(now.year, now.month, 1);

    return _firestore
        .collection('users')
        .doc(userId)
        .collection('indicateurs_sante')
        .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(debutMois))
        .orderBy('date', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => IndicateurSante.fromFirestore(doc))
              .toList(),
        );
  }
}
