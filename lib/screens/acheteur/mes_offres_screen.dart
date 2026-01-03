import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../models/offre.dart';
import '../../services/api_service.dart';
import '../../services/auth_service.dart';
import '../../utils/constants.dart';

// ✅ Chat screen (chemin correct depuis acheteur/)
import '../chat/chat_screen.dart';

class MesOffresScreen extends StatefulWidget {
  const MesOffresScreen({super.key});

  @override
  State<MesOffresScreen> createState() => _MesOffresScreenState();
}

class _MesOffresScreenState extends State<MesOffresScreen> {
  bool _isLoading = true;
  String? _error;
  List<Offre> _offres = [];

  @override
  void initState() {
    super.initState();
    _loadOffres();
  }

  Future<void> _loadOffres() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final user = await AuthService.getUser();
      if (user == null) throw Exception('Utilisateur non connecté');

      final offres = await ApiService.getOffresByAcheteur(user.id);

      setState(() {
        _offres = offres;
      });
    } catch (e) {
      setState(() => _error = e.toString().replaceAll('Exception: ', ''));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  String _formatPrice(double price) {
    final formatter = NumberFormat.currency(
      locale: 'fr_FR',
      symbol: '€',
      decimalDigits: 0,
    );
    return formatter.format(price);
  }

  void _openChat(Offre offre) {
    if (offre.id == null) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChatScreen(
          offreId: offre.id!,
          title: 'Chat (Offre #${offre.id})',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes Offres'),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 60, color: AppColors.error),
              const SizedBox(height: 12),
              Text('Erreur: $_error', textAlign: TextAlign.center),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: _loadOffres,
                icon: const Icon(Icons.refresh),
                label: const Text('Réessayer'),
              ),
            ],
          ),
        ),
      );
    }

    if (_offres.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.inbox, size: 80, color: AppColors.textSecondary.withOpacity(0.6)),
              const SizedBox(height: 12),
              const Text('Aucune offre envoyée'),
              const SizedBox(height: 6),
              const Text(
                'Quand vous ferez une offre sur une annonce, elle apparaîtra ici.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadOffres,
      child: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: _offres.length,
        itemBuilder: (context, index) {
          final offre = _offres[index];

          return Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Montant + statut
                  Row(
                    children: [
                      const Icon(Icons.local_offer, color: AppColors.primary),
                      const SizedBox(width: 8),
                      Text(
                        _formatPrice(offre.montant),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                      const Spacer(),
                      _buildStatutChip(offre.statut),
                    ],
                  ),

                  // Votre message
                  if (offre.message != null && offre.message!.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    const Text('Votre message:', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text(offre.message!),
                  ],

                  const SizedBox(height: 10),
                  const Divider(color: AppColors.divider),

                  // Réponse vendeur
                  const SizedBox(height: 6),
                  const Text('Réponse du vendeur:', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),

                  if (offre.reponseVendeur != null && offre.reponseVendeur!.isNotEmpty)
                    Text(offre.reponseVendeur!)
                  else
                    const Text(
                      'Pas de réponse pour le moment.',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),

                  const SizedBox(height: 12),

                  // ✅ Bouton Chat
                  if (offre.id != null)
                    Align(
                      alignment: Alignment.centerRight,
                      child: ElevatedButton.icon(
                        onPressed: () => _openChat(offre),
                        icon: const Icon(Icons.chat),
                        label: const Text('Ouvrir chat'),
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

  Widget _buildStatutChip(String statut) {
    Color color;
    switch (statut) {
      case 'ACCEPTEE':
        color = AppColors.success;
        break;
      case 'REFUSEE':
        color = AppColors.error;
        break;
      default:
        color = AppColors.accent;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        statut,
        style: TextStyle(
          fontSize: 12,
          color: color,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}