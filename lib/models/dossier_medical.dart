import 'package:cloud_firestore/cloud_firestore.dart';

class DossierMedical {
  final String? groupeSanguin;
  final List<String> allergies;
  final List<String> antecedents;
  final List<ContactUrgence> contactsUrgence;
  final List<Traitement> traitements;

  DossierMedical({
    this.groupeSanguin,
    this.allergies = const [],
    this.antecedents = const [],
    this.contactsUrgence = const [],
    this.traitements = const [],
  });

  factory DossierMedical.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic>? data = doc.data() as Map<String, dynamic>?;
    if (data == null) {
      return DossierMedical();
    }

    return DossierMedical(
      groupeSanguin: data['groupeSanguin'],
      allergies: List<String>.from(data['allergies'] ?? []),
      antecedents: List<String>.from(data['antecedents'] ?? []),
      contactsUrgence:
          (data['contactsUrgence'] as List<dynamic>?)
              ?.map((e) => ContactUrgence.fromMap(e))
              .toList() ??
          [],
      traitements:
          (data['traitements'] as List<dynamic>?)
              ?.map((e) => Traitement.fromMap(e))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'groupeSanguin': groupeSanguin,
      'allergies': allergies,
      'antecedents': antecedents,
      'contactsUrgence': contactsUrgence.map((e) => e.toMap()).toList(),
      'traitements': traitements.map((e) => e.toMap()).toList(),
    };
  }
}

class ContactUrgence {
  final String nom;
  final String telephone;
  final String relation;

  ContactUrgence({
    required this.nom,
    required this.telephone,
    required this.relation,
  });

  factory ContactUrgence.fromMap(Map<String, dynamic> map) {
    return ContactUrgence(
      nom: map['nom'] ?? '',
      telephone: map['telephone'] ?? '',
      relation: map['relation'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {'nom': nom, 'telephone': telephone, 'relation': relation};
  }
}

class Traitement {
  final String nom;
  final String dosage;
  final String frequence;
  final DateTime dateDebut;
  final DateTime? dateFin;

  Traitement({
    required this.nom,
    required this.dosage,
    required this.frequence,
    required this.dateDebut,
    this.dateFin,
  });

  factory Traitement.fromMap(Map<String, dynamic> map) {
    return Traitement(
      nom: map['nom'] ?? '',
      dosage: map['dosage'] ?? '',
      frequence: map['frequence'] ?? '',
      dateDebut: (map['dateDebut'] as Timestamp).toDate(),
      dateFin: map['dateFin'] != null
          ? (map['dateFin'] as Timestamp).toDate()
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'nom': nom,
      'dosage': dosage,
      'frequence': frequence,
      'dateDebut': Timestamp.fromDate(dateDebut),
      'dateFin': dateFin != null ? Timestamp.fromDate(dateFin!) : null,
    };
  }
}
