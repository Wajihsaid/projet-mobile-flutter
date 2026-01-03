import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../services/api_service.dart';
import '../../services/auth_service.dart';
import '../../models/annonce.dart';
import '../../utils/constants.dart';

class AnnonceDetailAcheteurScreen extends StatefulWidget {
  final int annonceId;

  const AnnonceDetailAcheteurScreen({super.key, required this.annonceId});

  @override
  State<AnnonceDetailAcheteurScreen> createState() => _AnnonceDetailAcheteurScreenState();
}

class _AnnonceDetailAcheteurScreenState extends State<AnnonceDetailAcheteurScreen> {
  Annonce? _annonce;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAnnonce();
  }

  Future<void> _loadAnnonce() async {
    setState(() => _isLoading = true);

    try {
      final annonce = await ApiService.getAnnonceById(widget.annonceId);
      setState(() => _annonce = annonce);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur: ${e.toString().replaceAll('Exception: ', '')}'),
            backgroundColor: AppColors.error,
          ),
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

  void _showOffreDialog() {
    final montantController = TextEditingController();
    final messageController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.cardBackground,
        title: Row(
          children: [
            Icon(Icons.local_offer, color: AppColors.primary),
            const SizedBox(width: 8),
            const Text('Faire une offre'),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Text('Prix demandé: ', style: TextStyle(color: AppColors.textSecondary)),
                    Text(
                      _formatPrice(_annonce!.prix),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: montantController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Votre offre (€) *',
                  prefixIcon: Icon(Icons.euro),
                  hintText: 'Ex: 15000',
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: messageController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Message (optionnel)',
                  alignLabelWithHint: true,
                  hintText: 'Présentez-vous ou ajoutez des informations...',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () async {
              final montant = double.tryParse(montantController.text);
              if (montant == null || montant <= 0) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Veuillez entrer un montant valide'),
                    backgroundColor: AppColors.error,
                  ),
                );
                return;
              }

              try {
                final user = await AuthService.getUser();
                if (user == null) throw Exception('Utilisateur non connecté');

                await ApiService.createOffre(
                  widget.annonceId,
                  montant,
                  messageController.text,
                  user.id,
                );

                if (mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Row(
                        children: [
                          Icon(Icons.check_circle, color: Colors.white),
                          SizedBox(width: 8),
                          Text('Offre envoyée avec succès!'),
                        ],
                      ),
                      backgroundColor: AppColors.success,
                    ),
                  );
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Erreur: ${e.toString().replaceAll('Exception: ', '')}'),
                      backgroundColor: AppColors.error,
                    ),
                  );
                }
              }
            },
            child: const Text('Envoyer l\'offre'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Chargement...'),
            ],
          ),
        ),
      );
    }

    if (_annonce == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Annonce')),
        body: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 60, color: AppColors.error),
              SizedBox(height: 16),
              Text('Annonce non trouvée'),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // AppBar avec image
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Image.network(
                _annonce!.photoPrincipale,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    color: AppColors.surface,
                    child: const Center(
                      child: Icon(Icons.directions_car, size: 100, color: AppColors.primary),
                    ),
                  );
                },
              ),
            ),
          ),

          // Contenu
          SliverToBoxAdapter(
            child: Padding(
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

                  // Titre
                  Text(
                    '${_annonce!.marque} ${_annonce!.modele}',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Année ${_annonce!.annee}',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Chips d'information
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _buildChip(Icons.speed, '${NumberFormat('#,###', 'fr_FR').format(_annonce!.kilometrage)} km'),
                      if (_annonce!.carburant != null)
                        _buildChip(Icons.local_gas_station, _annonce!.carburant!),
                      if (_annonce!.transmission != null)
                        _buildChip(Icons.settings, _annonce!.transmission!),
                      if (_annonce!.etat != null)
                        _buildChip(Icons.info, _annonce!.etat!),
                    ],
                  ),

                  // Caractéristiques
                  _buildSection('Caractéristiques', [
                    _buildInfoRow('Marque', _annonce!.marque),
                    _buildInfoRow('Modèle', _annonce!.modele),
                    _buildInfoRow('Année', '${_annonce!.annee}'),
                    _buildInfoRow('Kilométrage', '${NumberFormat('#,###', 'fr_FR').format(_annonce!.kilometrage)} km'),
                    if (_annonce!.carburant != null)
                      _buildInfoRow('Carburant', _annonce!.carburant!),
                    if (_annonce!.transmission != null)
                      _buildInfoRow('Transmission', _annonce!.transmission!),
                    if (_annonce!.couleur != null)
                      _buildInfoRow('Couleur', _annonce!.couleur!),
                    if (_annonce!.nombrePortes != null)
                      _buildInfoRow('Nombre de portes', '${_annonce!.nombrePortes}'),
                    if (_annonce!.nombrePlaces != null)
                      _buildInfoRow('Nombre de places', '${_annonce!.nombrePlaces}'),
                  ]),

                  // Localisation
                  if (_annonce!.ville != null || _annonce!.codePostal != null)
                    _buildSection('Localisation', [
                      Row(
                        children: [
                          const Icon(Icons.location_on, color: AppColors.primary, size: 20),
                          const SizedBox(width: 8),
                          Text(
                            '${_annonce!.ville ?? ''} ${_annonce!.codePostal ?? ''}',
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                        ],
                      ),
                    ]),

                  // Description
                  if (_annonce!.description != null && _annonce!.description!.isNotEmpty)
                    _buildSection('Description', [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          _annonce!.description!,
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                      ),
                    ]),

                  // Vendeur
                  if (_annonce!.vendeur != null)
                    _buildSection('Vendeur', [
                      Card(
                        color: AppColors.cardBackground,
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 30,
                                backgroundColor: AppColors.primary.withOpacity(0.2),
                                child: Text(
                                  _annonce!.vendeur!.prenom.isNotEmpty
                                      ? _annonce!.vendeur!.prenom[0].toUpperCase()
                                      : '?',
                                  style: const TextStyle(
                                    fontSize: 24,
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _annonce!.vendeur!.nomComplet,
                                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      children: [
                                        const Icon(Icons.email, size: 14, color: AppColors.textSecondary),
                                        const SizedBox(width: 4),
                                        Expanded(
                                          child: Text(
                                            _annonce!.vendeur!.email,
                                            style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    ),
                                    if (_annonce!.vendeur!.telephone != null) ...[
                                      const SizedBox(height: 4),
                                      Row(
                                        children: [
                                          const Icon(Icons.phone, size: 14, color: AppColors.textSecondary),
                                          const SizedBox(width: 4),
                                          Text(
                                            _annonce!.vendeur!.telephone!,
                                            style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ]),

                  const SizedBox(height: 100), // Espace pour le bouton
                ],
              ),
            ),
          ),
        ],
      ),
      // Barre d'action en bas
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 10,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: SafeArea(
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Prix',
                      style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                    ),
                    Text(
                      _formatPrice(_annonce!.prix),
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: SizedBox(
                  height: 50,
                  child: ElevatedButton.icon(
                    onPressed: _showOffreDialog,
                    icon: const Icon(Icons.local_offer),
                    label: const Text('Faire une offre'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: AppColors.primary),
          const SizedBox(width: 6),
          Text(label, style: const TextStyle(fontSize: 13)),
        ],
      ),
    );
  }

  Widget _buildSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 24),
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: 12),
        ...children,
      ],
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppColors.textSecondary)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}