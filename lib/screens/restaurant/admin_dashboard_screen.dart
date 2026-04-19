// =====================================================
// Écran : Dashboard Admin (Gestion des réservations)
// =====================================================

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/reservation.dart';
import '../../services/api_service.dart';

class AdminDashboardScreen extends StatefulWidget {
  final int restaurantId;
  const AdminDashboardScreen({super.key, required this.restaurantId});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  List<Reservation> _reservations = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadReservations();
  }

  Future<void> _loadReservations() async {
    setState(() => _isLoading = true);
    final results = await ApiService.getAdminReservations(widget.restaurantId);
    if (mounted) {
      setState(() {
        _reservations = results;
        _isLoading = false;
      });
    }
  }

  Future<void> _updateStatut(int reservationId, String nouveauStatut) async {
    final result = await ApiService.modifierStatutReservation(reservationId, nouveauStatut);
    if (mounted && result['success'] == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Statut mis à jour : ${nouveauStatut.replaceAll('_', ' ')}')),
      );
      _loadReservations();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FA),
      appBar: AppBar(
        title: Text('Gestion Réservations', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF23254C),
        foregroundColor: Colors.white,
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loadReservations),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF23254C)))
          : _reservations.isEmpty
              ? Center(child: Text('Aucune réservation reçue.', style: GoogleFonts.poppins()))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _reservations.length,
                  itemBuilder: (context, index) {
                    final res = _reservations[index];
                    return _AdminReservationCard(
                      reservation: res,
                      onUpdateStatus: (s) => _updateStatut(res.id, s),
                    );
                  },
                ),
    );
  }
}

class _AdminReservationCard extends StatelessWidget {
  final Reservation reservation;
  final Function(String) onUpdateStatus;

  const _AdminReservationCard({required this.reservation, required this.onUpdateStatus});

  Color get _statutColor {
    switch (reservation.statut) {
      case 'confirmee': return Colors.green;
      case 'en_attente': return Colors.orange;
      case 'annulee': return Colors.red;
      case 'terminee': return Colors.blueGrey;
      default: return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        reservation.userFullName.isNotEmpty ? reservation.userFullName : 'Client #${reservation.userId}',
                        style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      if (reservation.userTelephone != null)
                        Text(reservation.userTelephone!, style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[600])),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: _statutColor.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                  child: Text(reservation.statutLabel, style: GoogleFonts.poppins(color: _statutColor, fontSize: 11, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            const Divider(height: 24),
            Row(
              children: [
                const Icon(Icons.calendar_today, size: 16, color: Colors.grey),
                const SizedBox(width: 8),
                Text(reservation.dateReservation, style: GoogleFonts.poppins(fontSize: 13)),
                const SizedBox(width: 20),
                const Icon(Icons.access_time, size: 16, color: Colors.grey),
                const SizedBox(width: 8),
                Text(reservation.heureReservation.substring(0, 5), style: GoogleFonts.poppins(fontSize: 13)),
                const SizedBox(width: 20),
                const Icon(Icons.people, size: 16, color: Colors.grey),
                const SizedBox(width: 8),
                Text('${reservation.nombrePersonnes}', style: GoogleFonts.poppins(fontSize: 13)),
              ],
            ),
            if (reservation.commentaire != null && reservation.commentaire!.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text('Note : ${reservation.commentaire}', style: GoogleFonts.poppins(fontSize: 12, fontStyle: FontStyle.italic, color: Colors.grey[700])),
            ],
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (reservation.statut == 'en_attente') ...[
                  TextButton(
                    onPressed: () => onUpdateStatus('annulee'),
                    child: Text('Refuser', style: GoogleFonts.poppins(color: Colors.red)),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: () => onUpdateStatus('confirmee'),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
                    child: Text('Confirmer', style: GoogleFonts.poppins()),
                  ),
                ] else if (reservation.statut == 'confirmee') ...[
                  ElevatedButton(
                    onPressed: () => onUpdateStatus('terminee'),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.blueGrey, foregroundColor: Colors.white),
                    child: Text('Marquer comme terminée', style: GoogleFonts.poppins()),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
