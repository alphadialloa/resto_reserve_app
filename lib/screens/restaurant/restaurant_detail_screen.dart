// =====================================================
// Écran : Détail d'un restaurant (PREMIUM UI)
// =====================================================

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'dart:ui';
import 'package:url_launcher/url_launcher.dart';
import 'dart:html' as html;
import 'dart:ui_web' as ui_web;
import '../../models/restaurant.dart';
import '../../models/avis.dart';
import '../../models/user.dart';
import '../../services/api_service.dart';
import '../../services/auth_service.dart';
import '../auth/login_screen.dart';
import '../reservation/reservation_screen.dart';

class RestaurantDetailScreen extends StatefulWidget {
  final Restaurant restaurant;
  final String imageUrl; // Image passée via Hero animation
  const RestaurantDetailScreen({super.key, required this.restaurant, required this.imageUrl});

  @override
  State<RestaurantDetailScreen> createState() => _RestaurantDetailScreenState();
}

class _RestaurantDetailScreenState extends State<RestaurantDetailScreen> {
  List<Avis> _avis = [];
  bool _isLoadingAvis = true;
  bool _isFavori = false;
  User? _user;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    _user = await AuthService.getUser();
    final data = await ApiService.getAvis(widget.restaurant.id);
    if (mounted) {
      setState(() {
        if (data['success'] == true) {
          _avis = (data['avis'] as List).map((j) => Avis.fromJson(j)).toList();
        }
        _isLoadingAvis = false;
      });
    }
  }

  void _requireAuth(VoidCallback onAuthenticated) {
    if (_user != null) {
      onAuthenticated();
    } else {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text('Connexion requise', style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: const Color(0xFF1E152A))),
          content: Text('Vous devez vous connecter pour effectuer cette action. Souhaitez-vous vous connecter ou créer un compte ?', style: GoogleFonts.poppins()),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text('Plus tard', style: GoogleFonts.poppins(color: Colors.grey.shade600, fontWeight: FontWeight.bold)),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(ctx);
                Navigator.push(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
              },
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF4A3193), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)), elevation: 0),
              child: Text('Se connecter', style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      );
    }
  }

  Future<void> _toggleFavori() async {
    _requireAuth(() async {
      setState(() => _isFavori = !_isFavori); // Optimistic UI
      final result = await ApiService.toggleFavori(_user!.id, widget.restaurant.id);
      if (!mounted) return;
      if (result['success'] == true) {
        setState(() => _isFavori = result['is_favori']);
      } else {
        setState(() => _isFavori = !_isFavori); // Rollback
      }
    });
  }

  Future<void> _montrerDialogAjoutAvis() async {
    _requireAuth(() {
      double _note = 5.0;
      final _commentController = TextEditingController();
      bool _isSubmitting = false;

      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.white,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
        builder: (ctx) {
          return StatefulBuilder(
            builder: (BuildContext context, StateSetter setModalState) {
              return Padding(
                padding: EdgeInsets.only(
                  bottom: MediaQuery.of(ctx).viewInsets.bottom,
                  left: 24,
                  right: 24,
                  top: 24,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Donner votre avis', style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold, color: const Color(0xFF1E152A))),
                    const SizedBox(height: 20),
                    Text('Votre note', style: GoogleFonts.poppins(fontSize: 16)),
                    const SizedBox(height: 10),
                    Center(
                      child: RatingBar.builder(
                        initialRating: 5,
                        minRating: 1,
                        direction: Axis.horizontal,
                        allowHalfRating: false,
                        itemCount: 5,
                        itemPadding: const EdgeInsets.symmetric(horizontal: 4.0),
                        itemBuilder: (context, _) => const Icon(
                          Icons.star_rounded,
                          color: Colors.amber,
                        ),
                        onRatingUpdate: (rating) {
                          _note = rating;
                        },
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text('Votre commentaire', style: GoogleFonts.poppins(fontSize: 16)),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _commentController,
                      maxLines: 3,
                      decoration: InputDecoration(
                        hintText: 'Partagez votre expérience...',
                        hintStyle: GoogleFonts.poppins(color: Colors.grey),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Colors.grey.shade300),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: Color(0xFF4A3193)),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: _isSubmitting ? null : () async {
                          setModalState(() => _isSubmitting = true);
                          final result = await ApiService.ajouterAvis(
                            userId: _user!.id,
                            restaurantId: widget.restaurant.id,
                            note: _note.toInt(),
                            commentaire: _commentController.text,
                          );
                          if (mounted) {
                            if (result['success'] == true) {
                              Navigator.pop(ctx);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Avis ajouté avec succès !')),
                              );
                              _loadData();
                            } else {
                              setModalState(() => _isSubmitting = false);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Erreur : ${result['message']}')),
                              );
                            }
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF4A3193),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          elevation: 0,
                        ),
                        child: _isSubmitting 
                          ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                          : Text('Publier mon avis', style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.bold)),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              );
            }
          );
        }
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.restaurant;
    final screenWidth = MediaQuery.of(context).size.width;
    final isDesktop = screenWidth > 800;

    // Récupérer des images de plats dynamiques pour la galerie !
    final menuItems = _getSampleMenu(r.categorie);
    final String img2 = menuItems.isNotEmpty ? menuItems[0]['img']! : 'assets/images/menu_1.jpg';
    final String img3 = menuItems.length > 1 ? menuItems[1]['img']! : 'assets/images/menu_2.jpg';

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF1E152A)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Restaurants à Abidjan', style: GoogleFonts.poppins(color: const Color(0xFF1E152A), fontSize: 15)),
        titleSpacing: 0,
        actions: [
          IconButton(
            icon: Icon(_isFavori ? Icons.favorite_rounded : Icons.favorite_border_rounded, color: _isFavori ? Colors.redAccent : const Color(0xFF1E152A)),
            onPressed: _toggleFavori,
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. Galerie d'images
            LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth;
                final height = isDesktop ? 350.0 : (width > 600 ? 250.0 : 200.0);
                
                return SizedBox(
                  height: height,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        flex: 2, // L'image principale est plus large
                        child: Hero(
                          tag: 'resto_img_${r.id}',
                          child: Image.asset(widget.imageUrl, fit: BoxFit.cover, errorBuilder: (_,__,___) => Container(color: Colors.grey.shade200)),
                        ),
                      ),
                      if (width > 600) ...[
                        const SizedBox(width: 2),
                        Expanded(
                          flex: 1,
                          child: Image.asset(img2, fit: BoxFit.cover, errorBuilder: (_,__,___) => Container(color: Colors.grey.shade100)),
                        ),
                      ],
                      if (isDesktop) ...[
                        const SizedBox(width: 2),
                        Expanded(
                          flex: 1,
                          child: Image.asset(img3, fit: BoxFit.cover, errorBuilder: (_,__,___) => Container(color: Colors.grey.shade100)),
                        ),
                      ],
                    ],
                  ),
                );
              }
            ),
            
            // 2. Contenu principal
            Padding(
              padding: EdgeInsets.symmetric(horizontal: isDesktop ? MediaQuery.of(context).size.width * 0.1 : 20, vertical: 30),
              child: isDesktop 
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 7, child: _buildLeftColumn(r)),
                      const SizedBox(width: 40),
                      Expanded(flex: 4, child: _buildRightCard(r)),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildLeftColumn(r),
                      const SizedBox(height: 30),
                      _buildRightCard(r),
                    ],
                  ),
            ),

            // 3. Carte de Localisation
            _buildMapSection(r),

            // 4. Footer Professionnel
            _buildFooter(),
          ],
        ),
      ),
    );
  }

  Widget _buildLeftColumn(Restaurant r) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(r.nom, style: GoogleFonts.poppins(fontSize: 32, fontWeight: FontWeight.bold, color: const Color(0xFF1E152A))),
        const SizedBox(height: 8),
        Text('${r.categorie}, Terrasse', style: GoogleFonts.poppins(fontSize: 16, color: Colors.grey.shade600)),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(color: const Color(0xFF4A3193), borderRadius: BorderRadius.circular(6)),
          child: Text('Gagnez des points', style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
        ),
        const SizedBox(height: 16),
        Text('${r.formattedPrice}*', style: GoogleFonts.poppins(fontSize: 15, color: Colors.grey.shade700)),
        
        const SizedBox(height: 40),
        
        // Description
        Text('À propos', style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold, color: const Color(0xFF1E152A))),
        const SizedBox(height: 12),
        Text(
          r.description != null && r.description!.isNotEmpty 
            ? r.description! 
            : 'Un lieu exceptionnel pour déguster les meilleurs plats de notre sélection. Venez découvrir notre carte riche et savoureuse dans une ambiance chaleureuse et moderne.',
          style: GoogleFonts.poppins(color: Colors.grey.shade700, fontSize: 15, height: 1.6),
        ),
        
        const SizedBox(height: 40),
                        
        // Menu Populaire / Spécialités
        Text('Spécialités du Chef', style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold, color: const Color(0xFF1E152A))),
        const SizedBox(height: 16),
        ..._getSampleMenu(r.categorie).map((plat) => _buildMenuTile(plat['nom']!, plat['desc']!, plat['prix']!, plat['img']!)),
                        
        const SizedBox(height: 40),

        // Avis Clients
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Avis Clients', style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold, color: const Color(0xFF1E152A))),
            TextButton(
              onPressed: _montrerDialogAjoutAvis,
              child: Text('+ Ajouter', style: GoogleFonts.poppins(color: const Color(0xFF4A3193), fontWeight: FontWeight.bold)),
            ),
          ],
        ),
        const SizedBox(height: 16),
        
        if (_isLoadingAvis)
           const Center(child: Padding(padding: EdgeInsets.all(20), child: CircularProgressIndicator(color: Color(0xFF4A3193))))
        else if (_avis.isEmpty)
          Container(
            width: double.infinity, padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(color: Colors.grey.shade50, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey.shade200)),
            child: Column(
              children: [
                Icon(Icons.forum_rounded, color: Colors.grey.shade300, size: 40),
                const SizedBox(height: 10),
                Text('Soyez le premier à donner votre avis !', style: GoogleFonts.poppins(color: Colors.grey.shade600)),
              ],
            ),
          )
        else
           ..._avis.take(3).map((a) => _PremiumAvisCard(avis: a)),
           
        const SizedBox(height: 40),
      ],
    );
  }

  Widget _buildRightCard(Restaurant r) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFF4A3193).withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Contacter le restaurant', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold, color: const Color(0xFF1E152A))),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            decoration: BoxDecoration(color: const Color(0xFF1E152A).withOpacity(0.04), borderRadius: BorderRadius.circular(40)),
            child: Row(
               mainAxisSize: MainAxisSize.min,
               children: [
                 Flexible(
                   child: Text(
                     'Réservation au ', 
                     style: GoogleFonts.poppins(color: Colors.grey.shade700, fontSize: 13),
                     overflow: TextOverflow.ellipsis,
                   ),
                 ),
                 Flexible(
                   child: Text(
                     '+225 2722482590', 
                     style: GoogleFonts.poppins(color: const Color(0xFF4D92DE), fontWeight: FontWeight.w600, fontSize: 13),
                     overflow: TextOverflow.ellipsis,
                   ),
                 ),
               ],
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: () {
                _requireAuth(() {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => ReservationScreen(restaurant: r)));
                });
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4A3193),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                elevation: 0,
              ),
              child: Text('Réserver une Table', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const Icon(Icons.star_rounded, color: Colors.amber, size: 20),
              const SizedBox(width: 4),
              Text('${r.noteMoyenne.toStringAsFixed(1)} ', style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: const Color(0xFF1E152A))),
              Text('(${r.nombreAvis} avis)', style: GoogleFonts.poppins(color: Colors.grey.shade500, fontSize: 13)),
            ],
          ),
          const SizedBox(height: 16),
          _buildInfoTile(Icons.location_on_rounded, 'Lieu', r.adresse),
          if (r.telephone != null) _buildInfoTile(Icons.phone_rounded, 'Téléphone', r.telephone!),
          _buildInfoTile(Icons.access_time_rounded, 'Ouvert', r.horaires),
        ],
      ),
    );
  }

  Widget _buildInfoTile(IconData icon, String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: const Color(0xFFF8F9FA), borderRadius: BorderRadius.circular(16)), child: Icon(icon, color: const Color(0xFFFF6B35), size: 22)),
          const SizedBox(width: 16),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: GoogleFonts.poppins(color: Colors.grey.shade500, fontSize: 13)), const SizedBox(height: 4), Text(subtitle, style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600, color: const Color(0xFF2D3142)))])),
        ],
      ),
    );
  }

  // --- NOUVELLES FONCTIONS MENU ---
  List<Map<String, String>> _getSampleMenu(String category) {
    switch (category.toLowerCase()) {
      case 'africain':
      case 'ivoirien':
        return [
          {'nom': 'Choukouya rôtie au feu de bois', 'prix': '12 000 FCFA', 'desc': 'Viande braisée aux épices locales, servie avec alloco.', 'img': 'assets/images/menu_1.jpg'},
          {'nom': 'Poisson Braisé & Attiéké', 'prix': '8 000 FCFA', 'desc': 'Carpe fraîche marinée puis grillée au charbon.', 'img': 'assets/images/menu_2.jpg'},
          {'nom': 'Sauce Graine Foutou', 'prix': '8 500 FCFA', 'desc': 'La célèbre sauce ivoirienne aux escargots.', 'img': 'assets/images/menu_3.jpg'},
        ];
      case 'français':
      case 'gastronomique':
        return [
          {'nom': 'Foie Gras de Canard Maison', 'prix': '18 000 FCFA', 'desc': 'Servi avec son chutney de figues et brioche.', 'img': 'assets/images/menu_5.jpg'},
          {'nom': 'Entrecôte Béarnaise', 'prix': '25 000 FCFA', 'desc': 'Viande maturée, sauce maison et frites.', 'img': 'assets/images/menu_6.jpg'},
          {'nom': 'Fondant au Chocolat Noir', 'prix': '8 000 FCFA', 'desc': 'Cœur coulant chocolat grand cru.', 'img': 'assets/images/menu_7.jpg'},
        ];
      case 'italien':
      case 'pizza':
        return [
          {'nom': 'Pizza Truffe & Burrata', 'prix': '15 000 FCFA', 'desc': 'Crème truffe, mozzarella et burrata.', 'img': 'assets/images/menu_8.jpg'},
          {'nom': 'Pappardelle au Ragù', 'prix': '12 500 FCFA', 'desc': 'Pâtes maison et mijoté de bœuf.', 'img': 'assets/images/menu_9.jpg'},
          {'nom': 'Tiramisu Classico', 'prix': '7 000 FCFA', 'desc': 'Recette traditionnelle italienne.', 'img': 'assets/images/menu_10.jpg'},
        ];
      case 'japonais':
      case 'asiatique':
      case 'fusion':
        return [
          {'nom': 'Plateau Sushis Premium (18p)', 'prix': '22 000 FCFA', 'desc': 'Assortiment : Nigiris, Sashimis et Makis.', 'img': 'assets/images/menu_11.jpg'},
          {'nom': 'Ramen au Porc Chashu', 'prix': '14 000 FCFA', 'desc': 'Bouillon riche, nouilles, œuf mariné.', 'img': 'assets/images/menu_12.jpg'},
          {'nom': 'Gyozas Grillés', 'prix': '6 500 FCFA', 'desc': 'Raviolis farcis au poulet et légumes.', 'img': 'assets/images/menu_13.jpg'},
        ];
      case 'fruit de mer':
        return [
          {'nom': 'Grand Plateau de Fruits de Mer', 'prix': '35 000 FCFA', 'desc': 'Huîtres, crevettes, crabes et langoustines.', 'img': 'assets/images/menu_14.jpg'},
          {'nom': 'Lotte rôtie au beurre', 'prix': '18 000 FCFA', 'desc': 'Poisson noble et sauce au beurre blanc.', 'img': 'assets/images/menu_15.jpg'},
        ];
      case 'steakhouse':
      case 'grillade':
        return [
          {'nom': 'Tomahawk XXL à partager', 'prix': '60 000 FCFA', 'desc': 'Pièce (1kg) cuite au barbecue.', 'img': 'assets/images/menu_16.jpg'},
          {'nom': 'Burger Epicurien & Frites', 'prix': '16 000 FCFA', 'desc': 'Double steak, cheddar, sauce maison.', 'img': 'assets/images/menu_17.jpg'},
        ];
      default:
        return [
          {'nom': 'Suggestion du Chef', 'prix': '15 000 FCFA', 'desc': 'Le plat incontournable de la maison.', 'img': 'assets/images/menu_18.jpg'},
          {'nom': 'Plat Découverte', 'prix': '12 500 FCFA', 'desc': 'Une explosion de saveurs.', 'img': 'assets/images/menu_1.jpg'},
          {'nom': 'Dessert Maison Gourmand', 'prix': '6 000 FCFA', 'desc': 'La touche sucrée incontournable.', 'img': 'assets/images/menu_2.jpg'},
        ];
    }
  }

  // --- SECTION CARTE DE LOCALISATION (LAYOUT CÔTE À CÔTE) ---
  Widget _buildMapSection(Restaurant r) {
    final lat = r.latitude ?? 5.3600;
    final lng = r.longitude ?? -4.0083;
    final viewId = 'osm-map-${r.id}';
    final screenWidth = MediaQuery.of(context).size.width;
    final isDesktop = screenWidth > 800;

    // Enregistrer l'iframe OpenStreetMap
    // ignore: undefined_prefixed_name
    ui_web.platformViewRegistry.registerViewFactory(
      viewId,
      (int id) {
        final iframe = html.IFrameElement()
          ..src = 'https://www.openstreetmap.org/export/embed.html?bbox=${lng - 0.01},${lat - 0.005},${lng + 0.01},${lat + 0.005}&layer=mapnik&marker=$lat,$lng'
          ..style.border = 'none'
          ..style.width = '100%'
          ..style.height = '100%';
        return iframe;
      },
    );

    // Panneau d'informations (côté gauche)
    final infoPanel = Container(
      padding: const EdgeInsets.all(32),
      color: const Color(0xFF1E152A),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Icône + titre
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFFF6B35).withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.location_on_rounded, color: Color(0xFFFF6B35), size: 26),
              ),
              const SizedBox(width: 14),
              Text(
                'Localisation',
                style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
              ),
            ],
          ),
          const SizedBox(height: 28),

          // Adresse
          _buildMapInfoRow(Icons.place_rounded, 'Adresse', r.adresse),
          const SizedBox(height: 16),

          // Téléphone
          if (r.telephone != null)
            _buildMapInfoRow(Icons.phone_rounded, 'Téléphone', r.telephone!),
          if (r.telephone != null) const SizedBox(height: 16),

          // Horaires
          _buildMapInfoRow(Icons.access_time_rounded, 'Horaires', r.horaires),
          const SizedBox(height: 32),

          // Bouton ouvrir dans Google Maps
          MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              onTap: () async {
                final url = Uri.parse('https://www.google.com/maps/search/?api=1&query=$lat,$lng');
                if (await canLaunchUrl(url)) {
                  await launchUrl(url, mode: LaunchMode.externalApplication);
                }
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                decoration: BoxDecoration(
                  color: const Color(0xFFFF6B35),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.map_rounded, color: Colors.white, size: 18),
                    const SizedBox(width: 8),
                    Text(
                      'Ouvrir dans Google Maps',
                      style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );

    // Panneau carte (côté droit)
    final mapPanel = SizedBox(
      height: isDesktop ? 400 : 280,
      child: HtmlElementView(viewType: viewId),
    );

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? MediaQuery.of(context).size.width * 0.1 : 0,
        vertical: 20,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(isDesktop ? 16 : 0),
        child: isDesktop
            ? IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(flex: 4, child: infoPanel),
                    Expanded(flex: 6, child: mapPanel),
                  ],
                ),
              )
            : Column(
                children: [
                  infoPanel,
                  mapPanel,
                ],
              ),
      ),
    );
  }

  Widget _buildMapInfoRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: const Color(0xFFFF6B35), size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: GoogleFonts.poppins(color: Colors.white.withOpacity(0.5), fontSize: 12)),
              const SizedBox(height: 2),
              Text(value, style: GoogleFonts.poppins(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w500)),
            ],
          ),
        ),
      ],
    );
  }


  // --- FOOTER PROFESSIONNEL ---
  Widget _buildFooter() {
    final isDesktop = MediaQuery.of(context).size.width > 800;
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
        ...items.map((item) => _FooterLink(text: item)),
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

  Widget _buildMenuTile(String nom, String desc, String prix, String imgUrl) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // L'image du plat (Le fameux WOW effect, 0 latence)
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.asset(
              imgUrl, 
              width: 80, 
              height: 80, 
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(
                width: 80, height: 80, color: Colors.grey.shade100,
                child: const Icon(Icons.restaurant, color: Colors.grey),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(nom, style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600, color: const Color(0xFF2D3142))),
                const SizedBox(height: 4),
                Text(desc, style: GoogleFonts.poppins(fontSize: 13, color: Colors.grey.shade500)),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(prix, style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.bold, color: const Color(0xFFFF6B35))),
        ],
      ),
    );
  }
}

class _PremiumAvisCard extends StatelessWidget {
  final Avis avis;
  const _PremiumAvisCard({required this.avis});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.grey.shade100), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))]),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(backgroundColor: const Color(0xFFFF6B35).withOpacity(0.1), child: Text(avis.authorName.isNotEmpty ? avis.authorName[0].toUpperCase() : '?', style: const TextStyle(color: Color(0xFFFF6B35), fontWeight: FontWeight.bold))),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(avis.authorName, style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 15)), RatingBarIndicator(rating: avis.note.toDouble(), itemSize: 14, itemBuilder: (context, _) => const Icon(Icons.star_rounded, color: Colors.amber))])),
            ],
          ),
          if (avis.commentaire != null && avis.commentaire!.isNotEmpty) ...[const SizedBox(height: 12), Text(avis.commentaire!, style: GoogleFonts.poppins(color: Colors.grey.shade600, fontSize: 14, height: 1.5))],
        ],
      ),
    );
  }
}

class _FooterLink extends StatefulWidget {
  final String text;
  const _FooterLink({required this.text});

  @override
  State<_FooterLink> createState() => _FooterLinkState();
}

class _FooterLinkState extends State<_FooterLink> {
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
                content: Text('${widget.text} — Page bientôt disponible !'),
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
