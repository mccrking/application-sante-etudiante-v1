import 'package:cloud_firestore/cloud_firestore.dart';

class Rappel {
  final String? id;
  final String titre;
  final String type; // 'medicament', 'hydratation', 'sommeil', 'autre'
  final DateTime heureRappel;
  final List<int> joursSemaine; // 1-7 (lundi-dimanche)
  final bool actif;
  final String? notes;
  final String soundId; // ID du son de notification
  final String? customSoundPath; // Chemin du fichier audio personnalisé

  Rappel({
    this.id,
    required this.titre,
    required this.type,
    required this.heureRappel,
    this.joursSemaine = const [1, 2, 3, 4, 5, 6, 7],
    this.actif = true,
    this.notes,
    this.soundId = 'default',
    this.customSoundPath,
  });

  factory Rappel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return Rappel(
      id: doc.id,
      titre: data['titre'] ?? '',
      type: data['type'] ?? 'autre',
      heureRappel: (data['heureRappel'] as Timestamp).toDate(),
      joursSemaine: List<int>.from(
        data['joursSemaine'] ?? [1, 2, 3, 4, 5, 6, 7],
      ),
      actif: data['actif'] ?? true,
      notes: data['notes'],
      soundId: data['soundId'] ?? 'default',
      customSoundPath: data['customSoundPath'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'titre': titre,
      'type': type,
      'heureRappel': Timestamp.fromDate(heureRappel),
      'joursSemaine': joursSemaine,
      'actif': actif,
      'notes': notes,
      'soundId': soundId,
      'customSoundPath': customSoundPath,
    };
  }

  Rappel copyWith({
    String? id,
    String? titre,
    String? type,
    DateTime? heureRappel,
    List<int>? joursSemaine,
    bool? actif,
    String? notes,
  }) {
    return Rappel(
      id: id ?? this.id,
      titre: titre ?? this.titre,
      type: type ?? this.type,
      heureRappel: heureRappel ?? this.heureRappel,
      joursSemaine: joursSemaine ?? this.joursSemaine,
      actif: actif ?? this.actif,
      notes: notes ?? this.notes,
    );
  }
}
