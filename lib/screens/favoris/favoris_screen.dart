// =====================================================
// Écran : Favoris (PREMIUM UI)
// =====================================================

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/restaurant.dart';
import '../../models/user.dart';
import '../../services/api_service.dart';
import '../../services/auth_service.dart';
import '../restaurant/restaurant_detail_screen.dart';

class FavorisScreen extends StatefulWidget {
  const FavorisScreen({super.key});

  @override
  State<FavorisScreen> createState() => _FavorisScreenState();
}

class _FavorisScreenState extends State<FavorisScreen> {
  List<Restaurant> _favoris = [];
  bool _isLoading = true;
  User? _user;

  @override
  void initState() {
    super.initState();
    _loadFavoris();
  }

  Future<void> _loadFavoris() async {
    _user = await AuthService.getUser();
    if (_user == null) return;
    final favoris = await ApiService.getFavoris(_user!.id);
    if (mounted) {
      setState(() {
        _favoris = favoris;
        _isLoading = false;
      });
    }
  }

  Future<void> _retirerFavori(Restaurant r) async {
    if (_user == null) return;
    await ApiService.toggleFavori(_user!.id, r.id);
    _loadFavoris();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${r.nom} retiré des favoris'),
          backgroundColor: const Color(0xFF2D3142),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  String _getHighQualityImage(int id) {
    return 'assets/images/resto_${id % 6}.jpg';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        title: Text('Mes Favoris', style: GoogleFonts.poppins(color: const Color(0xFF2D3142), fontSize: 24, fontWeight: FontWeight.bold)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 20),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(color: const Color(0xFFFF6B35).withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
                child: Text('${_favoris.length} lieux', style: GoogleFonts.poppins(color: const Color(0xFFFF6B35), fontWeight: FontWeight.bold, fontSize: 13)),
              ),
            ),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFFFF6B35)))
          : _favoris.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(padding: const EdgeInsets.all(24), decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle, boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20)]), child: const Icon(Icons.favorite_border_rounded, size: 60, color: Color(0xFFFF6B35))),
                      const SizedBox(height: 24),
                      Text('Aucun coup de cœur ?', style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold, color: const Color(0xFF2D3142))),
                      const SizedBox(height: 8),
                      Text('Explorez et ajoutez vos\nrestaurants préférés ici.', textAlign: TextAlign.center, style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey.shade500, height: 1.5)),
                    ],
                  ),
                )
              : RefreshIndicator(
                  color: const Color(0xFFFF6B35),
                  onRefresh: _loadFavoris,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(20),
                    itemCount: _favoris.length,
                    itemBuilder: (context, i) {
                      final r = _favoris[i];
                      final imageUrl = _getHighQualityImage(r.id);
                      
                      return Dismissible(
                        key: Key(r.id.toString()),
                        direction: DismissDirection.endToStart,
                        onDismissed: (_) => _retirerFavori(r),
                        background: Container(
                          alignment: Alignment.centerRight, padding: const EdgeInsets.only(right: 24), margin: const EdgeInsets.only(bottom: 16),
                          decoration: BoxDecoration(color: Colors.redAccent, borderRadius: BorderRadius.circular(20)),
                          child: const Icon(Icons.delete_outline_rounded, color: Colors.white, size: 28),
                        ),
                        child: GestureDetector(
                          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => RestaurantDetailScreen(restaurant: r, imageUrl: imageUrl))).then((_) => _loadFavoris()),
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 16), padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 15, offset: const Offset(0, 5))]),
                            child: Row(
                              children: [
                                Hero(
                                  tag: 'resto_img_${r.id}',
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(16),
                                    child: Image.asset(imageUrl, height: 80, width: 80, fit: BoxFit.cover, errorBuilder: (context, error, stackTrace) => Container(color: Colors.grey.shade200, height: 80, width: 80)),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(r.nom, style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 16, color: const Color(0xFF2D3142))),
                                      const SizedBox(height: 4),
                                      Row(
                                        children: [
                                          const Icon(Icons.star_rounded, color: Colors.amber, size: 16),
                                          const SizedBox(width: 4),
                                          Text('${r.noteMoyenne.toStringAsFixed(1)} ', style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.bold)),
                                          Text('(${r.nombreAvis})', style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey)),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                      Text(r.categorie, style: GoogleFonts.poppins(color: const Color(0xFFFF6B35), fontSize: 12, fontWeight: FontWeight.w600)),
                                    ],
                                  ),
                                ),
                                IconButton(onPressed: () => _retirerFavori(r), icon: const Icon(Icons.favorite_rounded, color: Colors.redAccent, size: 28)),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}
