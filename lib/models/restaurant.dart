// =====================================================
// Modèle : Restaurant
// =====================================================

class Restaurant {
  final int id;
  final String nom;
  final String? description;
  final String adresse;
  final String? telephone;
  final String? email;
  final String? image;
  final double? latitude;
  final double? longitude;
  final String? horairesOuverture;
  final String? horairesFermeture;
  final String categorie;
  final double prixMoyen;
  final double noteMoyenne;
  final int nombreAvis;
  final int capaciteMax;

  Restaurant({
    required this.id,
    required this.nom,
    this.description,
    required this.adresse,
    this.telephone,
    this.email,
    this.image,
    this.latitude,
    this.longitude,
    this.horairesOuverture,
    this.horairesFermeture,
    this.categorie = 'Général',
    this.prixMoyen = 0,
    this.noteMoyenne = 0,
    this.nombreAvis = 0,
    this.capaciteMax = 50,
  });

  factory Restaurant.fromJson(Map<String, dynamic> json) {
    return Restaurant(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      nom: json['nom'] ?? '',
      description: json['description'],
      adresse: json['adresse'] ?? '',
      telephone: json['telephone'],
      email: json['email'],
      image: json['image'],
      latitude: json['latitude'] != null ? double.tryParse(json['latitude'].toString()) : null,
      longitude: json['longitude'] != null ? double.tryParse(json['longitude'].toString()) : null,
      horairesOuverture: json['horaires_ouverture'],
      horairesFermeture: json['horaires_fermeture'],
      categorie: json['categorie'] ?? 'Général',
      prixMoyen: json['prix_moyen'] != null ? double.tryParse(json['prix_moyen'].toString()) ?? 0 : 0,
      noteMoyenne: json['note_moyenne'] != null ? double.tryParse(json['note_moyenne'].toString()) ?? 0 : 0,
      nombreAvis: json['nombre_avis'] is int ? json['nombre_avis'] : int.tryParse(json['nombre_avis'].toString()) ?? 0,
      capaciteMax: json['capacite_max'] is int ? json['capacite_max'] : int.tryParse(json['capacite_max'].toString()) ?? 50,
    );
  }

  String get formattedPrice => '${prixMoyen.toStringAsFixed(0)} FCFA';
  String get horaires => '${horairesOuverture ?? "08:00"} - ${horairesFermeture ?? "22:00"}';
}
