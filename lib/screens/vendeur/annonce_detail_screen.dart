import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../services/api_service.dart';
import '../../services/auth_service.dart';
import '../../models/annonce.dart';
import '../../models/offre.dart';
import '../../utils/constants.dart';

// ✅ Chat screen
import '../chat/chat_screen.dart';

class AnnonceDetailScreen extends StatefulWidget {
  final int annonceId;

  const AnnonceDetailScreen({super.key, required this.annonceId});

  @override
  State<AnnonceDetailScreen> createState() => _AnnonceDetailScreenState();
}

class _AnnonceDetailScreenState extends State<AnnonceDetailScreen> {
  Annonce? _annonce;
  List<Offre> _offres = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);

    try {
      final annonce = await ApiService.getAnnonceById(widget.annonceId);
      final offres = await ApiService.getOffresByAnnonce(widget.annonceId);

      setState(() {
        _annonce = annonce;
        _offres = offres;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: $e'), backgroundColor: AppColors.error),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  String _formatPrice(double price) {
    final formatter = NumberFormat.currency(locale: 'fr_FR', symbol: '€', decimalDigits: 0);
    return formatter.format(price);
  }

  Future<void> _replyToOffre(Offre offre) async {
    if (offre.id == null) return;

    final controller = TextEditingController(text: offre.reponseVendeur ?? '');

    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.cardBackground,
        title: const Text('Répondre à l\'offre'),
        content: TextField(
          controller: controller,
          maxLines: 4,
          decoration: const InputDecoration(
            labelText: 'Votre réponse',
            hintText: 'Ex: Merci pour votre offre, je suis disponible demain...',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Envoyer'),
          ),
        ],
      ),
    );

    if (ok != true) return;

    final reponse = controller.text.trim();
    if (reponse.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Réponse vide'), backgroundColor: AppColors.error),
      );
      return;
    }

    try {
      final user = await AuthService.getUser();
      if (user == null) throw Exception('Utilisateur non connecté');

      await ApiService.repondreOffre(
        offreId: offre.id!,
        reponse: reponse,
        vendeurId: user.id,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Réponse envoyée'), backgroundColor: AppColors.success),
      );

      _loadData();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur: $e'), backgroundColor: AppColors.error),
      );
    }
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
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_annonce == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Annonce')),
        body: const Center(child: Text('Annonce non trouvée')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('${_annonce!.marque} ${_annonce!.modele}'),
      ),
      body: RefreshIndicator(
        onRefresh: _loadData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image
              Image.network(
                _annonce!.photoPrincipale,
                width: double.infinity,
                height: 250,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    height: 250,
                    color: AppColors.surface,
                    child: const Center(
                      child: Icon(Icons.directions_car, size: 80, color: AppColors.primary),
                    ),
                  );
                },
              ),

              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Prix
                    Text(
                      _formatPrice(_annonce!.prix),
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),

                    Text(
                      '${_annonce!.marque} ${_annonce!.modele} - ${_annonce!.annee}',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 24),

                    // Offres reçues
                    Row(
                      children: [
                        const Icon(Icons.local_offer, color: AppColors.primary),
                        const SizedBox(width: 8),
                        Text(
                          'Offres reçues (${_offres.length})',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    if (_offres.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Center(
                          child: Text('Aucune offre pour le moment'),
                        ),
                      )
                    else
                      ..._offres.map((offre) => _buildOffreCard(offre)).toList(),

                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOffreCard(Offre offre) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Montant + statut
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _formatPrice(offre.montant),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: AppColors.primary,
                  ),
                ),
                _buildStatutChip(offre.statut),
              ],
            ),

            // Message acheteur
            if (offre.message != null && offre.message!.isNotEmpty) ...[
              const SizedBox(height: 10),
              const Text('Message acheteur:', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(offre.message!),
            ],

            // Réponse vendeur
            if (offre.reponseVendeur != null && offre.reponseVendeur!.isNotEmpty) ...[
              const SizedBox(height: 10),
              const Text('Votre réponse:', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(offre.reponseVendeur!),
            ],

            const SizedBox(height: 12),

            // ✅ Boutons (Chat + Répondre)
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                // Chat
                ElevatedButton.icon(
                  onPressed: () => _openChat(offre),
                  icon: const Icon(Icons.chat),
                  label: const Text('Chat'),
                ),
                const SizedBox(width: 10),

                // Répondre
                ElevatedButton.icon(
                  onPressed: () => _replyToOffre(offre),
                  icon: const Icon(Icons.reply),
                  label: Text(
                    (offre.reponseVendeur == null || offre.reponseVendeur!.isEmpty)
                        ? 'Répondre'
                        : 'Modifier',
                  ),
                ),
              ],
            ),
          ],
        ),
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
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        statut,
        style: TextStyle(fontSize: 12, color: color, fontWeight: FontWeight.bold),
      ),
    );
  }
}