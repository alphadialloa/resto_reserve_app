// =====================================================
// Constantes de l'application
// =====================================================

class AppConstants {
  // URL de base de l'API
  // URL de base de l'API (Locale - Adress IP pour réseau WiFi)
  static const String baseUrl = 'http://192.168.100.72/projet%20memoire/api';
  // Note : Pour tester sur téléphone en WiFi, remplacez localhost par votre IP (ex: 192.168.x.x)

  // Nom de l'application
  static const String appName = 'RestoReserve';

  // Clés SharedPreferences
  static const String userKey = 'user_data';
  static const String isLoggedInKey = 'is_logged_in';
}
