// =====================================================
// Modèle : Avis (Review)
// =====================================================

class Avis {
  final int id;
  final int userId;
  final int restaurantId;
  final int note;
  final String? commentaire;
  final String? createdAt;
  final String? nom;
  final String? prenom;
  final String? userPhoto;

  Avis({
    required this.id,
    required this.userId,
    required this.restaurantId,
    required this.note,
    this.commentaire,
    this.createdAt,
    this.nom,
    this.prenom,
    this.userPhoto,
  });

  factory Avis.fromJson(Map<String, dynamic> json) {
    return Avis(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      userId: json['user_id'] is int ? json['user_id'] : int.parse(json['user_id'].toString()),
      restaurantId: json['restaurant_id'] is int ? json['restaurant_id'] : int.parse(json['restaurant_id'].toString()),
      note: json['note'] is int ? json['note'] : int.parse(json['note'].toString()),
      commentaire: json['commentaire'],
      createdAt: json['created_at'],
      nom: json['nom'],
      prenom: json['prenom'],
      userPhoto: json['user_photo'],
    );
  }

  String get authorName => '${prenom ?? ''} ${nom ?? ''}'.trim();
}
