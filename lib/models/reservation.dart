// =====================================================
// Modèle : Reservation
// =====================================================

class Reservation {
  final int id;
  final int userId;
  final int restaurantId;
  final String dateReservation;
  final String heureReservation;
  final int nombrePersonnes;
  final String statut;
  final String? commentaire;
  final String? createdAt;
  // Données jointes du restaurant
  final String? restaurantNom;
  final String? restaurantAdresse;
  final String? restaurantImage;
  final String? restaurantTelephone;
  // Données jointes de l'utilisateur (pour Admin)
  final String? userNom;
  final String? userPrenom;
  final String? userEmail;
  final String? userTelephone;

  Reservation({
    required this.id,
    required this.userId,
    required this.restaurantId,
    required this.dateReservation,
    required this.heureReservation,
    required this.nombrePersonnes,
    this.statut = 'en_attente',
    this.commentaire,
    this.createdAt,
    this.restaurantNom,
    this.restaurantAdresse,
    this.restaurantImage,
    this.restaurantTelephone,
    this.userNom,
    this.userPrenom,
    this.userEmail,
    this.userTelephone,
  });

  factory Reservation.fromJson(Map<String, dynamic> json) {
    return Reservation(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      userId: json['user_id'] is int ? json['user_id'] : int.parse(json['user_id'].toString()),
      restaurantId: json['restaurant_id'] is int ? json['restaurant_id'] : int.parse(json['restaurant_id'].toString()),
      dateReservation: json['date_reservation'] ?? '',
      heureReservation: json['heure_reservation'] ?? '',
      nombrePersonnes: json['nombre_personnes'] is int ? json['nombre_personnes'] : int.parse(json['nombre_personnes'].toString()),
      statut: json['statut'] ?? 'en_attente',
      commentaire: json['commentaire'],
      createdAt: json['created_at'],
      restaurantNom: json['restaurant_nom'],
      restaurantAdresse: json['restaurant_adresse'],
      restaurantImage: json['restaurant_image'],
      restaurantTelephone: json['restaurant_telephone'],
      userNom: json['user_nom'],
      userPrenom: json['user_prenom'],
      userEmail: json['user_email'],
      userTelephone: json['user_telephone'],
    );
  }

  String get statutLabel {
    switch (statut) {
      case 'en_attente':
        return 'En attente';
      case 'confirmee':
        return 'Confirmée';
      case 'annulee':
        return 'Annulée';
      case 'terminee':
        return 'Terminée';
      default:
        return statut;
    }
  }

  bool get isActive => statut == 'en_attente' || statut == 'confirmee';

  String get userFullName => '${userPrenom ?? ''} ${userNom ?? ''}'.trim();
}
