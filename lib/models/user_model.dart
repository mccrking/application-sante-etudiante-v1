import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String email;
  final String? nom;
  final String? prenom;
  final DateTime createdAt;

  UserModel({
    required this.uid,
    required this.email,
    this.nom,
    this.prenom,
    required this.createdAt,
  });

  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return UserModel(
      uid: doc.id,
      email: data['email'] ?? '',
      nom: data['nom'],
      prenom: data['prenom'],
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'email': email,
      'nom': nom,
      'prenom': prenom,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
