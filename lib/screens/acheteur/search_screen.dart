import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../services/api_service.dart';
import '../../models/annonce.dart';
import '../../utils/constants.dart';
import '../../widgets/annonce_card.dart';
import 'annonce_detail_acheteur_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _marqueController = TextEditingController();
  final _modeleController = TextEditingController();
  final _prixMinController = TextEditingController();
  final _prixMaxController = TextEditingController();
  final _anneeMinController = TextEditingController();
  final _anneeMaxController = TextEditingController();

  String? _carburantSelected;
  List<Annonce> _results = [];
  bool _isLoading = false;
  bool _hasSearched = false;
  bool _showFilters = true;

  @override
  void dispose() {
    _marqueController.dispose();
    _modeleController.dispose();
    _prixMinController.dispose();
    _prixMaxController.dispose();
    _anneeMinController.dispose();
    _anneeMaxController.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    setState(() {
      _isLoading = true;
      _hasSearched = true;
    });

    try {
      final results = await ApiService.searchAnnonces(
        marque: _marqueController.text.trim().isEmpty ? null : _marqueController.text.trim(),
        modele: _modeleController.text.trim().isEmpty ? null : _modeleController.text.trim(),
        prixMin: _prixMinController.text.isEmpty ? null : double.tryParse(_prixMinController.text),
        prixMax: _prixMaxController.text.isEmpty ? null : double.tryParse(_prixMaxController.text),
        anneeMin: _anneeMinController.text.isEmpty ? null : int.tryParse(_anneeMinController.text),
        anneeMax: _anneeMaxController.text.isEmpty ? null : int.tryParse(_anneeMaxController.text),
        carburant: _carburantSelected,
      );

      setState(() {
        _results = results;
        _showFilters = false;
      });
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

  void _reset() {
    _marqueController.clear();
    _modeleController.clear();
    _prixMinController.clear();
    _prixMaxController.clear();
    _anneeMinController.clear();
    _anneeMaxController.clear();
    setState(() {
      _carburantSelected = null;
      _results = [];
      _hasSearched = false;
      _showFilters = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Rechercher'),
        actions: [
          if (_hasSearched)
            IconButton(
              icon: const Icon(Icons.filter_list),
              onPressed: () => setState(() => _showFilters = !_showFilters),
              tooltip: _showFilters ? 'Masquer les filtres' : 'Afficher les filtres',
            ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _reset,
            tooltip: 'Réinitialiser',
          ),
        ],
      ),
      body: Column(
        children: [
          // Filtres de recherche
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            height: _showFilters ? null : 0,
            child: _showFilters ? _buildFilters() : const SizedBox.shrink(),
          ),

          // Résultats
          Expanded(child: _buildResults()),
        ],
      ),
    );
  }

  Widget _buildFilters() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Marque
          Autocomplete<String>(
            optionsBuilder: (textEditingValue) {
              if (textEditingValue.text.isEmpty) {
                return AppConstants.marques;
              }
              return AppConstants.marques.where((marque) {
                return marque.toLowerCase().contains(textEditingValue.text.toLowerCase());
              });
            },
            onSelected: (selection) {
              _marqueController.text = selection;
            },
            fieldViewBuilder: (context, controller, focusNode, onFieldSubmitted) {
              return TextField(
                controller: controller,
                focusNode: focusNode,
                decoration: const InputDecoration(
                  labelText: 'Marque',
                  prefixIcon: Icon(Icons.directions_car),
                  hintText: 'Ex: Renault, Peugeot...',
                ),
                onChanged: (value) => _marqueController.text = value,
              );
            },
          ),
          const SizedBox(height: 12),

          // Modèle
          TextField(
            controller: _modeleController,
            decoration: const InputDecoration(
              labelText: 'Modèle',
              prefixIcon: Icon(Icons.car_rental),
              hintText: 'Ex: Clio, 308...',
            ),
          ),
          const SizedBox(height: 12),

          // Prix
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _prixMinController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: const InputDecoration(
                    labelText: 'Prix min (€)',
                    prefixIcon: Icon(Icons.euro),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _prixMaxController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: const InputDecoration(
                    labelText: 'Prix max (€)',
                    prefixIcon: Icon(Icons.euro),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Année
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _anneeMinController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: const InputDecoration(
                    labelText: 'Année min',
                    prefixIcon: Icon(Icons.calendar_today),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _anneeMaxController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: const InputDecoration(
                    labelText: 'Année max',
                    prefixIcon: Icon(Icons.calendar_today),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Carburant
          DropdownButtonFormField<String>(
            value: _carburantSelected,
            decoration: const InputDecoration(
              labelText: 'Carburant',
              prefixIcon: Icon(Icons.local_gas_station),
            ),
            items: [
              const DropdownMenuItem(value: null, child: Text('Tous les carburants')),
              ...AppConstants.carburants.map((carburant) {
                return DropdownMenuItem(value: carburant, child: Text(carburant));
              }),
            ],
            onChanged: (value) => setState(() => _carburantSelected = value),
          ),
          const SizedBox(height: 20),

          // Bouton de recherche
          SizedBox(
            height: 50,
            child: ElevatedButton.icon(
              onPressed: _isLoading ? null : _search,
              icon: _isLoading
                  ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
              )
                  : const Icon(Icons.search),
              label: Text(_isLoading ? 'Recherche...' : 'RECHERCHER'),
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _buildResults() {
    if (_isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Recherche en cours...'),
          ],
        ),
      );
    }

    if (!_hasSearched) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search, size: 80, color: AppColors.textSecondary.withOpacity(0.5)),
            const SizedBox(height: 16),
            Text(
              'Recherchez votre véhicule idéal',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'Utilisez les filtres ci-dessus',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      );
    }

    if (_results.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off, size: 80, color: AppColors.textSecondary.withOpacity(0.5)),
            const SizedBox(height: 16),
            Text(
              'Aucun résultat',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'Essayez d\'autres critères de recherche',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),
            OutlinedButton.icon(
              onPressed: _reset,
              icon: const Icon(Icons.refresh),
              label: const Text('Réinitialiser'),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Barre de résultats
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          color: AppColors.surface,
          child: Row(
            children: [
              Icon(Icons.check_circle, color: AppColors.success, size: 20),
              const SizedBox(width: 8),
              Text(
                '${_results.length} résultat${_results.length > 1 ? 's' : ''} trouvé${_results.length > 1 ? 's' : ''}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const Spacer(),
              TextButton(
                onPressed: () => setState(() => _showFilters = !_showFilters),
                child: Text(_showFilters ? 'Masquer filtres' : 'Modifier filtres'),
              ),
            ],
          ),
        ),

        // Liste des résultats
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.only(top: 8, bottom: 16),
            itemCount: _results.length,
            itemBuilder: (context, index) {
              final annonce = _results[index];
              return AnnonceCard(
                annonce: annonce,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => AnnonceDetailAcheteurScreen(
                        annonceId: annonce.id!,
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}