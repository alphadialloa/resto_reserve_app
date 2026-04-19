// =====================================================
// Écran : Accueil (Home) - Style ACCOR / Web Premium
// =====================================================

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:intl/intl.dart';
import 'dart:ui';
import '../../models/restaurant.dart';
import '../../models/user.dart';
import '../../services/api_service.dart';
import '../../services/auth_service.dart';
import '../restaurant/restaurant_detail_screen.dart';
import '../profil/profil_screen.dart';
import '../auth/login_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Restaurant> _restaurants = [];
  List<Restaurant> _filteredRestaurants = [];
  bool _isLoading = true;
  User? _user;
  bool _showPrivacyBanner = false;

  // Variables Premium de Recherche
  final TextEditingController _searchCtrl = TextEditingController();
  DateTime _selectedDate = DateTime.now();
  int _selectedGuests = 2;
  
  // Clé pour le défilement automatique
  final GlobalKey _gridKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _searchCtrl.addListener(_filterRestaurants);
    _loadData();
    _checkPrivacyConsent();
  }

  Future<void> _checkPrivacyConsent() async {
    final prefs = await SharedPreferences.getInstance();
    final accepted = prefs.getBool('privacy_accepted') ?? false;
    if (mounted && !accepted) {
      setState(() => _showPrivacyBanner = true);
    }
  }

  Future<void> _acceptPrivacy() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('privacy_accepted', true);
    if (mounted) setState(() => _showPrivacyBanner = false);
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    _user = await AuthService.getUser();
    final restaurants = await ApiService.getRestaurants(limit: 20);
    if (mounted) {
      setState(() {
        _restaurants = restaurants;
        _filteredRestaurants = restaurants;
        _isLoading = false;
      });
    }
  }

  void _filterRestaurants() {
    final query = _searchCtrl.text.toLowerCase();
    setState(() {
      if (query.isEmpty) {
        _filteredRestaurants = _restaurants;
      } else {
        _filteredRestaurants = _restaurants.where((r) => 
          r.nom.toLowerCase().contains(query) || 
          r.categorie.toLowerCase().contains(query) || 
          r.adresse.toLowerCase().contains(query)
        ).toList();
      }
    });
  }

  void _showInspirations(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            const Icon(Icons.explore, color: Color(0xFFFF6B35)),
            const SizedBox(width: 8),
            Expanded(child: Text('Inspirations', style: GoogleFonts.poppins(fontWeight: FontWeight.bold))),
          ],
        ),
        content: Text("Découvrez bientôt notre blog gastronomique et nos sélections des meilleurs spots d'Abidjan pour vos soirées, déjeuners d'affaires et rendez-vous romantiques !", style: GoogleFonts.poppins(height: 1.5)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text('Fermer', style: GoogleFonts.poppins(color: const Color(0xFFFF6B35), fontWeight: FontWeight.bold))),
        ],
      ),
    );
  }

  void _showLoyalty(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            const Icon(Icons.card_giftcard, color: Color(0xFF383896)),
            const SizedBox(width: 8),
            Expanded(child: Text('Programme ALL', style: GoogleFonts.playfairDisplay(fontWeight: FontWeight.bold, fontStyle: FontStyle.italic))),
          ],
        ),
        content: Text('Le programme de fidélité est en cours de déploiement.\n\nPréparez-vous à cumuler des points à chaque repas et profitez d\'expériences gastronomiques exclusives !', style: GoogleFonts.poppins(height: 1.5)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text('Fermer', style: GoogleFonts.poppins(color: const Color(0xFF383896), fontWeight: FontWeight.bold))),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Responsive : vérifier si on est sur un grand écran (Web/Desktop) ou Mobile
    final isDesktop = MediaQuery.of(context).size.width > 800;

    return Scaffold(
      backgroundColor: const Color(0xFFF9F9F9),
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              // 1. Top Navbar type Desktop
              SliverAppBar(
                backgroundColor: Colors.white,
                elevation: 1,
                pinned: true,
                titleSpacing: isDesktop ? 100 : 20,
                toolbarHeight: 80,
                title: Row(
                  children: [
                    // Logo & Titre
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'RESTO',
                          style: GoogleFonts.montserrat(
                            color: const Color(0xFF1E1E1E),
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 2,
                          ),
                        ),
                        Text(
                          'RESERVE',
                          style: GoogleFonts.montserrat(
                            color: const Color(0xFF555555),
                            fontSize: 12,
                            letterSpacing: 1,
                          ),
                        ),
                      ],
                    ),
                    if (isDesktop) ...[
                      const SizedBox(width: 40),
                      Container(height: 40, width: 1, color: Colors.grey.shade300),
                      const SizedBox(width: 40),
                      Flexible(
                        child: Text(
                          'RESTAURANTS & BARS', 
                          style: GoogleFonts.poppins(color: const Color(0xFF1E1E1E), fontSize: 18),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                    const Spacer(),
                    if (isDesktop) ...[
                      LayoutBuilder(
                        builder: (context, constraints) {
                          // Ne pas afficher tous les boutons si l'écran est trop étroit même en mode "desktop"
                          final width = MediaQuery.of(context).size.width;
                          return Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (width > 1100) ...[
                                TextButton(
                                  onPressed: () => _showInspirations(context),
                                  child: Text('Inspirations', style: GoogleFonts.poppins(color: const Color(0xFF1E1E1E)))
                                ),
                                const SizedBox(width: 20),
                                TextButton(
                                  onPressed: () => _showLoyalty(context),
                                  child: Text('Programme de fidélité', style: GoogleFonts.poppins(color: const Color(0xFF1E1E1E)))
                                ),
                                const SizedBox(width: 20),
                              ],
                            ],
                          );
                        }
                      ),
                    ],
                    Flexible(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          if (_user != null) {
                            Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfilScreen()));
                          } else {
                            Navigator.push(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
                          }
                        },
                        icon: const Icon(Icons.person_outline, size: 18),
                        label: Text(
                          _user?.prenom != null ? 'Mon compte' : 'Me connecter / S\'inscrire', 
                          style: GoogleFonts.poppins(),
                          overflow: TextOverflow.ellipsis,
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF23254C),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // 2. Body de la page
              SliverToBoxAdapter(
                child: Column(
                  children: [
                    _buildHeroSection(isDesktop),
                    _buildLoyaltyBanner(isDesktop),
                    const SizedBox(height: 60),
                    Padding(
                      key: _gridKey,
                      padding: EdgeInsets.symmetric(horizontal: isDesktop ? 100 : 20),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Restaurants favoris du moment',
                          style: GoogleFonts.poppins(
                            fontSize: isDesktop ? 28 : 22,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF1E1E1E),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),
                    if (_isLoading)
                      const Padding(
                        padding: EdgeInsets.all(50.0),
                        child: Center(child: CircularProgressIndicator(color: Color(0xFF23254C))),
                      )
                    else if (_filteredRestaurants.isEmpty)
                      Padding(
                        padding: const EdgeInsets.all(50.0),
                        child: Center(child: Text('Aucun restaurant ne correspond à votre recherche.', style: GoogleFonts.poppins(fontSize: 16))),
                      )
                    else
                      _buildRestaurantGrid(isDesktop),
                    const SizedBox(height: 60),
                    _buildFooter(isDesktop),
                  ],
                ),
              ),
            ],
          ),

          // Bandeau de consentement RGPD
          if (_showPrivacyBanner) _buildPrivacyBanner(isDesktop),
        ],
      ),
    );
  }

  // ============================================
  // HERO SECTION ET BARRE DE RECHERCHE
  // ============================================
  Widget _buildHeroSection(bool isDesktop) {
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.bottomCenter,
      children: [
        // Image de fond
        Container(
          height: isDesktop ? 500 : 350,
          width: double.infinity,
          margin: EdgeInsets.symmetric(horizontal: isDesktop ? 40 : 10, vertical: 20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            image: const DecorationImage(
              image: AssetImage('assets/images/hero.jpg'),
              fit: BoxFit.cover,
            ),
          ),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              color: Colors.black.withOpacity(0.4), // Overlay sombre pour faire ressortir le texte
            ),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Réservez les meilleurs',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: isDesktop ? 48 : 28,
                      fontWeight: FontWeight.w800,
                      height: 1.1,
                    ),
                  ),
                  Text(
                    'restaurants',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: isDesktop ? 48 : 28,
                      fontWeight: FontWeight.w800,
                      height: 1.1,
                    ),
                  ),
                  const SizedBox(height: 80), // Espace pour la barre de recherche
                ],
              ),
            ),
          ),
        ),

        // Barre de recherche superposée (le "Search Box")
        Positioned(
          bottom: -30,
          left: isDesktop ? 100 : 20,
          right: isDesktop ? 100 : 20,
          child: Container(
            height: 90,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(45),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 20, offset: const Offset(0, 10)),
              ],
            ),
            child: Row(
              children: [
                const SizedBox(width: 30),
                // Section OÙ
                Expanded(
                  flex: 3,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('OÙ', style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey.shade600)),
                      TextField(
                        controller: _searchCtrl,
                        decoration: InputDecoration(
                          hintText: 'Lieu, nom du restaurant',
                          hintStyle: GoogleFonts.poppins(color: Colors.grey.shade400, fontSize: 16),
                          border: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          errorBorder: InputBorder.none,
                          disabledBorder: InputBorder.none,
                          isDense: true,
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(height: 40, width: 1, color: Colors.grey.shade300),
                const SizedBox(width: 20),
                // Section QUAND (Interactive)
                Expanded(
                  flex: 2,
                  child: GestureDetector(
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _selectedDate,
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(const Duration(days: 365)),
                        builder: (context, child) => Theme(
                          data: ThemeData.light().copyWith(colorScheme: const ColorScheme.light(primary: Color(0xFF0C9388))),
                          child: child!,
                        ),
                      );
                      if (picked != null) setState(() => _selectedDate = picked);
                    },
                    child: Container(
                      color: Colors.transparent, // Clé pour capturer le clic partout
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('QUAND', style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey.shade600)),
                          Text(DateFormat('dd MMM.').format(_selectedDate), style: GoogleFonts.poppins(fontSize: 16, color: Colors.black87)),
                        ],
                      ),
                    ),
                  ),
                ),
                Container(height: 40, width: 1, color: Colors.grey.shade300),
                const SizedBox(width: 20),
                // Section QUI (Interactive)
                Expanded(
                  flex: 2,
                  child: GestureDetector(
                    onTap: () {
                      showModalBottomSheet(
                        context: context,
                        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
                        builder: (ctx) => Container(
                          padding: const EdgeInsets.all(24),
                          height: 250,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Pour combien de personnes ?', style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 10),
                              Expanded(
                                child: ListView.builder(
                                  itemCount: 10,
                                  itemBuilder: (context, i) => ListTile(
                                    title: Text('${i + 1} personne(s)', style: GoogleFonts.poppins(fontSize: 16)),
                                    trailing: _selectedGuests == (i + 1) ? const Icon(Icons.check, color: Color(0xFF0C9388)) : null,
                                    onTap: () {
                                      setState(() => _selectedGuests = (i + 1));
                                      Navigator.pop(ctx);
                                    },
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                    child: Container(
                      color: Colors.transparent,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('QUI', style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey.shade600)),
                          Text('$_selectedGuests personnes', style: GoogleFonts.poppins(fontSize: 16, color: Colors.black87)),
                        ],
                      ),
                    ),
                  ),
                ),
                // Bouton Recherche
                Padding(
                  padding: const EdgeInsets.all(10.0),
                  child: ElevatedButton(
                    onPressed: () {
                      FocusScope.of(context).unfocus(); // Ferme le clavier sur mobile
                      
                      if (_gridKey.currentContext != null) {
                        Scrollable.ensureVisible(
                          _gridKey.currentContext!,
                          duration: const Duration(milliseconds: 800),
                          curve: Curves.easeInOut,
                        );
                      }
                      
                      if (_searchCtrl.text.isNotEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Recherche appliquée : ${_searchCtrl.text}', style: GoogleFonts.poppins()), 
                            backgroundColor: const Color(0xFF0C9388),
                            duration: const Duration(seconds: 2),
                          ),
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0C9388), // Couleur Teal (vert/bleu genre accor)
                      shape: const CircleBorder(),
                      padding: const EdgeInsets.all(20),
                      elevation: 0,
                    ),
                    child: const Icon(Icons.search, color: Colors.white, size: 24),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ============================================
  // BANNIÈRE FIDÉLITÉ
  // ============================================
  Widget _buildLoyaltyBanner(bool isDesktop) {
    return Container(
      margin: EdgeInsets.only(top: 50, left: isDesktop ? 60 : 10, right: isDesktop ? 60 : 10),
      padding: EdgeInsets.symmetric(horizontal: isDesktop ? 40 : 20, vertical: 30),
      decoration: BoxDecoration(
        color: const Color(0xFF383896), // Bleu profond All Accor
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          // Logo fidélité Fake
          Text('ALL', style: GoogleFonts.playfairDisplay(color: Colors.white, fontSize: 36, fontWeight: FontWeight.bold, fontStyle: FontStyle.italic)),
          const SizedBox(width: 30),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Soyez récompensé grâce au programme de fidélité',
                  style: GoogleFonts.poppins(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  '1€ dépensé dans les restaurants participants = 1 point Reward gagné',
                  style: GoogleFonts.poppins(color: Colors.white70, fontSize: 14),
                ),
              ],
            ),
          ),
          if (isDesktop)
            ElevatedButton(
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    title: Row(
                      children: [
                        const Icon(Icons.card_giftcard, color: Color(0xFF383896)),
                        const SizedBox(width: 8),
                        Text('Programme ALL', style: GoogleFonts.playfairDisplay(fontWeight: FontWeight.bold, fontStyle: FontStyle.italic)),
                      ],
                    ),
                    content: Text(
                      'Le programme de fidélité est en cours de développement. Bientôt, vous pourrez cumuler des points sur toutes vos réservations à Abidjan !',
                      style: GoogleFonts.poppins(height: 1.5),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: Text('Fermer', style: GoogleFonts.poppins(color: const Color(0xFF383896), fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xFF383896),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
              ),
              child: Text('Liste des restaurants participants', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
            ),
        ],
      ),
    );
  }

  // ============================================
  // GRILLE DES RESTAURANTS (4 colonnes PC, 2 Mobile)
  // ============================================
  Widget _buildRestaurantGrid(bool isDesktop) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final screenWidth = constraints.maxWidth;
        // Calculer le nombre de colonnes de manière plus fluide
        int crossAxisCount = 2;
        if (screenWidth > 1200) {
          crossAxisCount = 4;
        } else if (screenWidth > 800) {
          crossAxisCount = 3;
        }

        // Ajuster le ratio pour éviter l'overflow vertical (Ratio = Largeur / Hauteur)
        // Si on réduit le ratio, on augmente la hauteur relative à la largeur.
        double ratio = 0.60; // Ratio plus petit sur mobile pour éviter le débordement
        if (screenWidth > 1200) {
          ratio = 0.72;
        } else if (screenWidth > 800) {
          ratio = 0.7;
        }

        return Padding(
          padding: EdgeInsets.symmetric(horizontal: isDesktop ? 100 : 20),
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossAxisCount,
              crossAxisSpacing: 24,
              mainAxisSpacing: 24,
              childAspectRatio: ratio,
            ),
            itemCount: _filteredRestaurants.length,
            itemBuilder: (context, index) {
              final r = _filteredRestaurants[index];
              final imgUrl = _getHighQualityImage(r.id);

              return GestureDetector(
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => RestaurantDetailScreen(restaurant: r, imageUrl: imgUrl))),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade200),
                    boxShadow: [
                      BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 5)),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Image Flexible
                      Expanded(
                        flex: 5,
                        child: Hero(
                          tag: 'resto_img_${r.id}',
                          child: ClipRRect(
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                            child: Image.asset(
                              imgUrl,
                              width: double.infinity,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) => Container(color: Colors.grey.shade200),
                            ),
                          ),
                        ),
                      ),
                      
                      // Contenu de la carte
                      Expanded(
                        flex: 7, // On donne un peu plus de flex au contenu
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                r.nom,
                                style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold, color: const Color(0xFF1E1E1E)),
                                maxLines: 1, overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  Icon(Icons.location_on_outlined, size: 14, color: Colors.grey.shade600),
                                  const SizedBox(width: 4),
                                  Expanded(child: Text(r.adresse, style: GoogleFonts.poppins(color: Colors.grey.shade600, fontSize: 12), maxLines: 1, overflow: TextOverflow.ellipsis)),
                                ],
                              ),
                              const Spacer(),
                              Row(
                                children: [
                                  Text(r.noteMoyenne.toStringAsFixed(1), style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 12)),
                                  const Icon(Icons.star, size: 12, color: Color(0xFF23254C)),
                                  Text(' (${r.nombreAvis})', style: GoogleFonts.poppins(color: Colors.grey.shade500, fontSize: 11)),
                                  const Spacer(),
                                  Flexible(
                                    child: Text(
                                      r.formattedPrice, 
                                      style: GoogleFonts.poppins(color: Colors.grey.shade800, fontSize: 13, fontWeight: FontWeight.w600),
                                      overflow: TextOverflow.ellipsis,
                                    )
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(vertical: 8),
                                decoration: BoxDecoration(color: const Color(0xFFF5F5F5), borderRadius: BorderRadius.circular(8)),
                                child: Center(
                                  child: Text(
                                    'Réserver',
                                    style: GoogleFonts.poppins(color: const Color(0xFF383896), fontSize: 13, fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      }
    );
  }

  // Images HD locales
  String _getHighQualityImage(int id) {
    return 'assets/images/resto_${id % 6}.jpg';
  }

  // ============================================
  // BANDEAU DE CONFIDENTIALITÉ (RGPD) - CENTRÉ
  // ============================================
  Widget _buildPrivacyBanner(bool isDesktop) {
    return Positioned.fill(
      child: Container(
        color: Colors.black.withOpacity(0.7), // Fond sombre stable sans flou (plus léger)
        child: Center(
            child: Container(
              width: isDesktop ? 600 : MediaQuery.of(context).size.width * 0.9,
              padding: const EdgeInsets.all(40),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 30,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFF23254C).withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.security_outlined, color: Color(0xFF23254C), size: 50),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    "Politique de Confidentialité",
                    style: GoogleFonts.poppins(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF1E1E1E),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    "Nous accordons une importance capitale à la sécurité de vos informations. En utilisant RestoReserve, vous consentez à notre politique de gestion des données personnelles pour vos réservations de restaurants à Abidjan.",
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      color: Colors.grey.shade700,
                      height: 1.6,
                    ),
                  ),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _acceptPrivacy,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF23254C),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        elevation: 0,
                      ),
                      child: Text(
                        "J'AI COMPRIS ET J'ACCEPTE",
                        style: GoogleFonts.poppins(fontWeight: FontWeight.w700, letterSpacing: 1),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: () {},
                    child: Text(
                      "Lire la politique complète",
                      style: GoogleFonts.poppins(
                        color: Colors.grey.shade500,
                        decoration: TextDecoration.underline,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ),
    );
  }

  // ============================================
  // FOOTER PROFESSIONNEL
  // ============================================
  Widget _buildFooter(bool isDesktop) {
    return Container(
      color: const Color(0xFFF5F5F5),
      padding: EdgeInsets.symmetric(horizontal: isDesktop ? MediaQuery.of(context).size.width * 0.1 : 30, vertical: 40),
      child: Column(
        children: [
          isDesktop
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: _buildFooterColumn('Entreprise', ['RestoReserve.ci', 'À propos de nous', 'Nos partenaires', 'Carrières', 'Développement durable'])),
                  Expanded(child: _buildFooterColumn('Solutions Pro', ['Voyages d\'affaires', 'Réunions & Évènements', 'Professionnels du voyage'])),
                  Expanded(child: _buildFooterColumn('Application Mobile', ['Services mobile', 'iOS App', 'Android App'])),
                  Expanded(child: _buildFooterColumn('Besoin d\'aide ?', ['Assistance', 'Plan du site', 'Mentions légales'])),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildFooterColumn('Entreprise', ['RestoReserve.ci', 'À propos de nous', 'Nos partenaires', 'Carrières', 'Développement durable']),
                  const SizedBox(height: 24),
                  _buildFooterColumn('Solutions Pro', ['Voyages d\'affaires', 'Réunions & Évènements', 'Professionnels du voyage']),
                  const SizedBox(height: 24),
                  _buildFooterColumn('Application Mobile', ['Services mobile', 'iOS App', 'Android App']),
                  const SizedBox(height: 24),
                  _buildFooterColumn('Besoin d\'aide ?', ['Assistance', 'Plan du site', 'Mentions légales']),
                ],
              ),
          const SizedBox(height: 30),
          Divider(color: Colors.grey.shade300),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('© 2026 RestoReserve. Tous droits réservés.', style: GoogleFonts.poppins(color: Colors.grey.shade500, fontSize: 12)),
              Row(
                children: [
                  _buildSocialIcon(Icons.language, 'https://restoreserve.ci'),
                  _buildSocialIcon(Icons.facebook_rounded, 'https://facebook.com/restoreserve'),
                  _buildSocialIcon(Icons.camera_alt_rounded, 'https://instagram.com/restoreserve'),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFooterColumn(String title, List<String> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 15, color: const Color(0xFF1E152A))),
        const SizedBox(height: 16),
        ...items.map((item) => _HomeFooterLink(text: item)),
      ],
    );
  }

  Widget _buildSocialIcon(IconData icon, String url) {
    return Padding(
      padding: const EdgeInsets.only(left: 12),
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: () async {
            final uri = Uri.parse(url);
            if (await canLaunchUrl(uri)) {
              await launchUrl(uri, mode: LaunchMode.externalApplication);
            }
          },
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: Colors.grey.shade200, shape: BoxShape.circle),
            child: Icon(icon, color: Colors.grey.shade600, size: 18),
          ),
        ),
      ),
    );
  }
}

// Widget de lien de footer avec hover
class _HomeFooterLink extends StatefulWidget {
  final String text;
  const _HomeFooterLink({required this.text});

  @override
  State<_HomeFooterLink> createState() => _HomeFooterLinkState();
}

class _HomeFooterLinkState extends State<_HomeFooterLink> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        child: GestureDetector(
          onTap: () {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('${widget.text} \u2014 Page bient\u00f4t disponible !'),
                duration: const Duration(seconds: 2),
              ),
            );
          },
          child: Text(
            widget.text,
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: _isHovered ? const Color(0xFF4A3193) : Colors.grey.shade600,
              decoration: _isHovered ? TextDecoration.underline : TextDecoration.none,
              decorationColor: const Color(0xFF4A3193),
            ),
          ),
        ),
      ),
    );
  }
}
