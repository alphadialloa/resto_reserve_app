// =====================================================
// Écran : Profil Utilisateur (PREMIUM UI)
// =====================================================

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/services.dart';
import '../../models/user.dart';
import '../../services/api_service.dart';
import '../../services/auth_service.dart';
import '../auth/login_screen.dart';
import '../reservation/reservation_history_screen.dart';
import '../restaurant/admin_dashboard_screen.dart';
import 'edit_profil_screen.dart';

class ProfilScreen extends StatefulWidget {
  const ProfilScreen({super.key});

  @override
  State<ProfilScreen> createState() => _ProfilScreenState();
}

class _ProfilScreenState extends State<ProfilScreen> {
  User? _user;
  Map<String, dynamic>? _stats;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProfil();
  }

  Future<void> _loadProfil() async {
    _user = await AuthService.getUser();
    if (_user == null) return;
    final result = await ApiService.getProfil(_user!.id);
    if (mounted) {
      setState(() {
        if (result['success'] == true) {
          _user = User.fromJson(result['user']);
          _stats = result['user']['statistiques'];
        }
        _isLoading = false;
      });
    }
  }

  Future<void> _deconnecter() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        backgroundColor: Colors.white,
        title: Text('Déconnexion', style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 20)),
        content: Text('Voulez-vous vraiment vous déconnecter ?', style: GoogleFonts.poppins(color: Colors.grey.shade600)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text('Annuler', style: GoogleFonts.poppins(color: Colors.grey, fontWeight: FontWeight.bold))),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), elevation: 0),
            child: Text('Déconnecter', style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await AuthService.logout();
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const LoginScreen()), (route) => false);
    }
  }

  Future<void> _showAdminRestaurantPicker() async {
    setState(() => _isLoading = true);
    final restaurants = await ApiService.getRestaurants(limit: 50);
    setState(() => _isLoading = false);
    
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Choisir un restaurant', style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 18)),
        content: SizedBox(
          width: double.maxFinite,
          height: 300,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: restaurants.length,
            itemBuilder: (c, i) => ListTile(
              leading: const Icon(Icons.restaurant, color: Color(0xFF4A3193)),
              title: Text(restaurants[i].nom, style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
              subtitle: Text(restaurants[i].adresse, style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey)),
              onTap: () {
                Navigator.pop(ctx);
                Navigator.push(context, MaterialPageRoute(builder: (_) => AdminDashboardScreen(restaurantId: restaurants[i].id)));
              },
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text('Fermer', style: GoogleFonts.poppins(color: Colors.grey, fontWeight: FontWeight.bold))),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFFFF6B35)))
          : CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                SliverAppBar(
                  expandedHeight: 280,
                  pinned: true,
                  backgroundColor: const Color(0xFFFF6B35),
                  systemOverlayStyle: SystemUiOverlayStyle.light,
                  elevation: 0,
                  flexibleSpace: FlexibleSpaceBar(
                    background: Stack(
                      fit: StackFit.expand,
                      children: [
                        // Décoration header
                        Positioned(top: -50, right: -50, child: Container(width: 200, height: 200, decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withOpacity(0.1)))),
                        Positioned(bottom: -20, left: -30, child: Container(width: 140, height: 140, decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withOpacity(0.1)))),
                        
                        SafeArea(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                width: 100, height: 100,
                                margin: const EdgeInsets.only(bottom: 16),
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.2),
                                  shape: BoxShape.circle,
                                ),
                                child: Container(
                                  decoration: const BoxDecoration(
                                    shape: BoxShape.circle,
                                    image: DecorationImage(image: AssetImage('assets/images/avatar.png'), fit: BoxFit.cover),
                                  ),
                                ),
                              ),
                              Text(_user?.fullName ?? '', style: GoogleFonts.poppins(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                              Text(_user?.email ?? '', style: GoogleFonts.poppins(color: Colors.white.withOpacity(0.8), fontSize: 14)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                
                SliverToBoxAdapter(
                  child: Container(
                    transform: Matrix4.translationValues(0.0, -20.0, 0.0),
                    decoration: const BoxDecoration(color: const Color(0xFFF8F9FA), borderRadius: BorderRadius.vertical(top: Radius.circular(30))),
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Mon Activité', style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold, color: const Color(0xFF2D3142))),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(child: _buildPremiumStatCard('Total', '${_stats?['total_reservations'] ?? 0}', Icons.restaurant_rounded, const Color(0xFFFF6B35))),
                              const SizedBox(width: 16),
                              Expanded(child: _buildPremiumStatCard('Favoris', '${_stats?['total_favoris'] ?? 0}', Icons.favorite_rounded, Colors.redAccent)),
                            ],
                          ),
                          const SizedBox(height: 30),
                          
                          Text('Paramètres', style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold, color: const Color(0xFF2D3142))),
                          const SizedBox(height: 16),
                          _buildPremiumMenuTile(Icons.calendar_month_rounded, 'Mes Réservations', () {
                            Navigator.push(context, MaterialPageRoute(builder: (_) => const ReservationHistoryScreen()));
                          }, const Color(0xFF23254C)),
                          _buildPremiumMenuTile(Icons.person_outline_rounded, 'Éditer mon profil', () async {
                            final changed = await Navigator.push(context, MaterialPageRoute(builder: (_) => EditProfilScreen(user: _user!)));
                            if (changed == true) _loadProfil();
                          }, const Color(0xFF2D3142)),
                          _buildPremiumMenuTile(Icons.notifications_outlined, 'Notifications', () {
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Paramètres de notifications bientôt disponibles.')));
                          }, const Color(0xFF2D3142)),
                          _buildPremiumMenuTile(Icons.lock_outline_rounded, 'Sécurité', () {
                             ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Paramètres de sécurité bientôt disponibles.')));
                          }, const Color(0xFF2D3142)),
                          _buildPremiumMenuTile(Icons.schema_rounded, 'Mode Restaurateur (Démo)', () {
                            _showAdminRestaurantPicker();
                          }, const Color(0xFF4A3193)),
                          _buildPremiumMenuTile(Icons.help_outline_rounded, 'Aide et support', () {}, const Color(0xFF2D3142)),
                          
                          const SizedBox(height: 30),
                          _buildPremiumMenuTile(Icons.logout_rounded, 'Se déconnecter', _deconnecter, Colors.redAccent, hideArrow: true),
                          const SizedBox(height: 50),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildPremiumStatCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 20, offset: const Offset(0, 10))]),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle), child: Icon(icon, color: color, size: 24)),
          const SizedBox(height: 16),
          Text(value, style: GoogleFonts.poppins(fontSize: 28, fontWeight: FontWeight.w800, color: const Color(0xFF2D3142), height: 1.1)),
          Text(label, style: GoogleFonts.poppins(fontSize: 13, color: Colors.grey.shade500, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _buildPremiumMenuTile(IconData icon, String title, VoidCallback onTap, Color color, {bool hideArrow = false}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 15, offset: const Offset(0, 5))]),
        child: Row(
          children: [
            Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: color.withOpacity(0.08), borderRadius: BorderRadius.circular(14)), child: Icon(icon, color: color, size: 22)),
            const SizedBox(width: 16),
            Expanded(child: Text(title, style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600, color: color))),
            if (!hideArrow) Icon(Icons.arrow_forward_ios_rounded, color: Colors.grey.shade300, size: 18),
          ],
        ),
      ),
    );
  }
}
