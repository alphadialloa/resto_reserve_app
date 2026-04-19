// =====================================================
// Service API : Gestion des appels HTTP vers le backend
// =====================================================

import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants.dart';
import '../models/restaurant.dart';
import '../models/reservation.dart';

class ApiService {
  static const String baseUrl = AppConstants.baseUrl;

  // ==================== AUTHENTIFICATION ====================

  /// Inscription d'un nouvel utilisateur
  static Future<Map<String, dynamic>> inscription({
    required String nom,
    required String prenom,
    required String email,
    required String password,
    String? telephone,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/inscription.php'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'nom': nom,
        'prenom': prenom,
        'email': email,
        'password': password,
        'telephone': telephone,
      }),
    );
    return jsonDecode(response.body);
  }

  /// Connexion d'un utilisateur
  static Future<Map<String, dynamic>> connexion({
    required String email,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/connexion.php'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );
    return jsonDecode(response.body);
  }

  /// Réinitialisation du mot de passe
  static Future<Map<String, dynamic>> resetPassword(String email) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/reset_password.php'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email}),
    );
    return jsonDecode(response.body);
  }

  /// Vérification de l'e-mail par OTP
  static Future<Map<String, dynamic>> verifierEmail({
    required String email,
    required String code,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/verifier_email.php'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'code': code}),
    );
    return jsonDecode(response.body);
  }

  // ==================== RESTAURANTS ====================

  /// Récupérer la liste des restaurants
  static Future<List<Restaurant>> getRestaurants({
    int page = 1,
    int limit = 10,
    String? categorie,
  }) async {
    String url = '$baseUrl/restaurants/liste.php?page=$page&limit=$limit';
    if (categorie != null && categorie.isNotEmpty) {
      url += '&categorie=$categorie';
    }
    final response = await http.get(Uri.parse(url));
    final data = jsonDecode(response.body);
    if (data['success'] == true) {
      return (data['restaurants'] as List)
          .map((json) => Restaurant.fromJson(json))
          .toList();
    }
    return [];
  }

  /// Récupérer le détail d'un restaurant
  static Future<Map<String, dynamic>> getRestaurantDetail(int id) async {
    final response = await http.get(
      Uri.parse('$baseUrl/restaurants/detail.php?id=$id'),
    );
    return jsonDecode(response.body);
  }

  /// Rechercher des restaurants
  static Future<List<Restaurant>> rechercherRestaurants(String query) async {
    final response = await http.get(
      Uri.parse('$baseUrl/restaurants/recherche.php?q=$query'),
    );
    final data = jsonDecode(response.body);
    if (data['success'] == true) {
      return (data['restaurants'] as List)
          .map((json) => Restaurant.fromJson(json))
          .toList();
    }
    return [];
  }

  // ==================== RESERVATIONS ====================

  /// Créer une réservation
  static Future<Map<String, dynamic>> creerReservation({
    required int userId,
    required int restaurantId,
    required String date,
    required String heure,
    required int nombrePersonnes,
    String? commentaire,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/reservations/creer.php'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'user_id': userId,
        'restaurant_id': restaurantId,
        'date_reservation': date,
        'heure_reservation': heure,
        'nombre_personnes': nombrePersonnes,
        'commentaire': commentaire,
      }),
    );
    return jsonDecode(response.body);
  }

  /// Récupérer les réservations d'un utilisateur
  static Future<List<Reservation>> getReservations(int userId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/reservations/liste.php?user_id=$userId'),
    );
    final data = jsonDecode(response.body);
    if (data['success'] == true) {
      return (data['reservations'] as List)
          .map((json) => Reservation.fromJson(json))
          .toList();
    }
    return [];
  }

  /// Annuler une réservation
  static Future<Map<String, dynamic>> annulerReservation(
    int id,
    int userId,
  ) async {
    final response = await http.put(
      Uri.parse('$baseUrl/reservations/annuler.php'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'id': id, 'user_id': userId}),
    );
    return jsonDecode(response.body);
  }

  // ==================== ADMIN / RESTAURANT ====================

  /// Récupérer les réservations pour un restaurant (Mode Admin)
  static Future<List<Reservation>> getAdminReservations(
    int restaurantId,
  ) async {
    final response = await http.get(
      Uri.parse(
        '$baseUrl/reservations/admin_liste.php?restaurant_id=$restaurantId',
      ),
    );
    final data = jsonDecode(response.body);
    if (data['success'] == true) {
      return (data['reservations'] as List)
          .map((json) => Reservation.fromJson(json))
          .toList();
    }
    return [];
  }

  /// Modifier le statut d'une réservation (Mode Admin)
  static Future<Map<String, dynamic>> modifierStatutReservation(
    int id,
    String statut,
  ) async {
    final response = await http.put(
      Uri.parse('$baseUrl/reservations/modifier_statut.php'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'id': id, 'statut': statut}),
    );
    return jsonDecode(response.body);
  }

  // ==================== AVIS ====================

  /// Ajouter un avis
  static Future<Map<String, dynamic>> ajouterAvis({
    required int userId,
    required int restaurantId,
    required int note,
    String? commentaire,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/avis/ajouter.php'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'user_id': userId,
        'restaurant_id': restaurantId,
        'note': note,
        'commentaire': commentaire,
      }),
    );
    return jsonDecode(response.body);
  }

  /// Récupérer les avis d'un restaurant
  static Future<Map<String, dynamic>> getAvis(int restaurantId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/avis/liste.php?restaurant_id=$restaurantId'),
    );
    return jsonDecode(response.body);
  }

  // ==================== FAVORIS ====================

  /// Toggle favori (ajouter/supprimer)
  static Future<Map<String, dynamic>> toggleFavori(
    int userId,
    int restaurantId,
  ) async {
    final response = await http.post(
      Uri.parse('$baseUrl/favoris/toggle.php'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'user_id': userId, 'restaurant_id': restaurantId}),
    );
    return jsonDecode(response.body);
  }

  /// Récupérer les favoris
  static Future<List<Restaurant>> getFavoris(int userId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/favoris/liste.php?user_id=$userId'),
    );
    final data = jsonDecode(response.body);
    if (data['success'] == true) {
      return (data['favoris'] as List)
          .map((json) => Restaurant.fromJson(json))
          .toList();
    }
    return [];
  }

  // ==================== PROFIL ====================

  /// Récupérer le profil
  static Future<Map<String, dynamic>> getProfil(int userId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/profil/voir.php?user_id=$userId'),
    );
    return jsonDecode(response.body);
  }

  /// Modifier le profil
  static Future<Map<String, dynamic>> modifierProfil({
    required int userId,
    String? nom,
    String? prenom,
    String? email,
    String? telephone,
    String? password,
  }) async {
    final body = <String, dynamic>{'user_id': userId};
    if (nom != null) body['nom'] = nom;
    if (prenom != null) body['prenom'] = prenom;
    if (email != null) body['email'] = email;
    if (telephone != null) body['telephone'] = telephone;
    if (password != null) body['password'] = password;

    final response = await http.put(
      Uri.parse('$baseUrl/profil/modifier.php'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );
    return jsonDecode(response.body);
  }
}
