import 'package:cloud_firestore/cloud_firestore.dart';

class RendezVous {
  final String? id;
  final String titre;
  final String? description;
  final DateTime dateTime;
  final String? lieu;
  final String? medecin;
  final bool rappelActif;

  RendezVous({
    this.id,
    required this.titre,
    this.description,
    required this.dateTime,
    this.lieu,
    this.medecin,
    this.rappelActif = true,
  });

  factory RendezVous.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return RendezVous(
      id: doc.id,
      titre: data['titre'] ?? '',
      description: data['description'],
      dateTime: (data['dateTime'] as Timestamp).toDate(),
      lieu: data['lieu'],
      medecin: data['medecin'],
      rappelActif: data['rappelActif'] ?? true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'titre': titre,
      'description': description,
      'dateTime': Timestamp.fromDate(dateTime),
      'lieu': lieu,
      'medecin': medecin,
      'rappelActif': rappelActif,
    };
  }

  RendezVous copyWith({
    String? id,
    String? titre,
    String? description,
    DateTime? dateTime,
    String? lieu,
    String? medecin,
    bool? rappelActif,
  }) {
    return RendezVous(
      id: id ?? this.id,
      titre: titre ?? this.titre,
      description: description ?? this.description,
      dateTime: dateTime ?? this.dateTime,
      lieu: lieu ?? this.lieu,
      medecin: medecin ?? this.medecin,
      rappelActif: rappelActif ?? this.rappelActif,
    );
  }
}
