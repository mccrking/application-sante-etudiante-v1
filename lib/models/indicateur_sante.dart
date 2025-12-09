import 'package:cloud_firestore/cloud_firestore.dart';

class IndicateurSante {
  final String? id;
  final DateTime date;
  final int? heuresSommeil;
  final int? verresEau;
  final int? minutesActivite;
  final String? humeur; // 'excellent', 'bien', 'moyen', 'mauvais'
  final String? notes;

  IndicateurSante({
    this.id,
    required this.date,
    this.heuresSommeil,
    this.verresEau,
    this.minutesActivite,
    this.humeur,
    this.notes,
  });

  factory IndicateurSante.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return IndicateurSante(
      id: doc.id,
      date: (data['date'] as Timestamp).toDate(),
      heuresSommeil: data['heuresSommeil'],
      verresEau: data['verresEau'],
      minutesActivite: data['minutesActivite'],
      humeur: data['humeur'],
      notes: data['notes'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'date': Timestamp.fromDate(date),
      'heuresSommeil': heuresSommeil,
      'verresEau': verresEau,
      'minutesActivite': minutesActivite,
      'humeur': humeur,
      'notes': notes,
    };
  }

  IndicateurSante copyWith({
    String? id,
    DateTime? date,
    int? heuresSommeil,
    int? verresEau,
    int? minutesActivite,
    String? humeur,
    String? notes,
  }) {
    return IndicateurSante(
      id: id ?? this.id,
      date: date ?? this.date,
      heuresSommeil: heuresSommeil ?? this.heuresSommeil,
      verresEau: verresEau ?? this.verresEau,
      minutesActivite: minutesActivite ?? this.minutesActivite,
      humeur: humeur ?? this.humeur,
      notes: notes ?? this.notes,
    );
  }
}
