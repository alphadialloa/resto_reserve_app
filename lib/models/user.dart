// =====================================================
// Modèle : User (Utilisateur)
// =====================================================

class User {
  final int id;
  final String nom;
  final String prenom;
  final String email;
  final String? telephone;
  final String? photo;
  final String? createdAt;

  User({
    required this.id,
    required this.nom,
    required this.prenom,
    required this.email,
    this.telephone,
    this.photo,
    this.createdAt,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      nom: json['nom'] ?? '',
      prenom: json['prenom'] ?? '',
      email: json['email'] ?? '',
      telephone: json['telephone'],
      photo: json['photo'],
      createdAt: json['created_at'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nom': nom,
      'prenom': prenom,
      'email': email,
      'telephone': telephone,
      'photo': photo,
      'created_at': createdAt,
    };
  }

  String get fullName => '$prenom $nom';
}
