import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../services/api_service.dart';
import '../../services/auth_service.dart';
import '../../models/annonce.dart';
import '../../utils/constants.dart';
import '../../widgets/custom_button.dart';

class CreateAnnonceScreen extends StatefulWidget {
  final Annonce? annonce;

  const CreateAnnonceScreen({super.key, this.annonce});

  @override
  State<CreateAnnonceScreen> createState() => _CreateAnnonceScreenState();
}

class _CreateAnnonceScreenState extends State<CreateAnnonceScreen> {
  final _formKey = GlobalKey<FormState>();

  final _marqueController = TextEditingController();
  final _modeleController = TextEditingController();
  final _anneeController = TextEditingController();
  final _kilometrageController = TextEditingController();
  final _prixController = TextEditingController();
  final _couleurController = TextEditingController();
  final _villeController = TextEditingController();
  final _codePostalController = TextEditingController();
  final _nombrePortesController = TextEditingController();
  final _nombrePlacesController = TextEditingController();
  final _descriptionController = TextEditingController();

  // ✅ Photos urls
  final _photoUrlController = TextEditingController();
  final List<String> _photoUrls = [];

  String? _carburantSelected;
  String? _transmissionSelected;
  String? _etatSelected;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.annonce != null) {
      _loadAnnonceData();
    }
  }

  void _loadAnnonceData() {
    final annonce = widget.annonce!;
    _marqueController.text = annonce.marque;
    _modeleController.text = annonce.modele;
    _anneeController.text = annonce.annee.toString();
    _kilometrageController.text = annonce.kilometrage.toString();
    _prixController.text = annonce.prix.toStringAsFixed(0);
    _couleurController.text = annonce.couleur ?? '';
    _villeController.text = annonce.ville ?? '';
    _codePostalController.text = annonce.codePostal ?? '';
    _nombrePortesController.text = annonce.nombrePortes?.toString() ?? '';
    _nombrePlacesController.text = annonce.nombrePlaces?.toString() ?? '';
    _descriptionController.text = annonce.description ?? '';
    _carburantSelected = annonce.carburant;
    _transmissionSelected = annonce.transmission;
    _etatSelected = annonce.etat;

    // charger photos existantes
    _photoUrls.clear();
    if (annonce.photos != null) {
      for (final p in annonce.photos!) {
        _photoUrls.add(p.url);
      }
    }
  }

  @override
  void dispose() {
    _marqueController.dispose();
    _modeleController.dispose();
    _anneeController.dispose();
    _kilometrageController.dispose();
    _prixController.dispose();
    _couleurController.dispose();
    _villeController.dispose();
    _codePostalController.dispose();
    _nombrePortesController.dispose();
    _nombrePlacesController.dispose();
    _descriptionController.dispose();
    _photoUrlController.dispose();
    super.dispose();
  }

  Future<void> _saveAnnonce() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final user = await AuthService.getUser();
      if (user == null) throw Exception('Utilisateur non connecté');

      final annonce = Annonce(
        marque: _marqueController.text.trim(),
        modele: _modeleController.text.trim(),
        annee: int.parse(_anneeController.text),
        kilometrage: int.parse(_kilometrageController.text),
        prix: double.parse(_prixController.text),
        carburant: _carburantSelected,
        transmission: _transmissionSelected,
        couleur: _couleurController.text.trim().isEmpty ? null : _couleurController.text.trim(),
        description: _descriptionController.text.trim().isEmpty ? null : _descriptionController.text.trim(),
        ville: _villeController.text.trim().isEmpty ? null : _villeController.text.trim(),
        codePostal: _codePostalController.text.trim().isEmpty ? null : _codePostalController.text.trim(),
        nombrePortes: int.tryParse(_nombrePortesController.text),
        nombrePlaces: int.tryParse(_nombrePlacesController.text),
        etat: _etatSelected,
        photosUrls: _photoUrls, // ✅ IMPORTANT
      );

      if (widget.annonce != null) {
        await ApiService.updateAnnonce(widget.annonce!.id!, annonce, user.id);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Annonce modifiée'), backgroundColor: AppColors.success),
          );
        }
      } else {
        await ApiService.createAnnonce(annonce, user.id);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Annonce créée'), backgroundColor: AppColors.success),
          );
        }
      }

      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: $e'), backgroundColor: AppColors.error),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _addPhotoUrl() {
    final url = _photoUrlController.text.trim();
    if (url.isEmpty) return;

    setState(() {
      _photoUrls.add(url);
      _photoUrlController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.annonce != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Modifier l\'annonce' : 'Nouvelle annonce'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildSectionTitle('Informations principales'),
            const SizedBox(height: 12),

            Autocomplete<String>(
              initialValue: TextEditingValue(text: _marqueController.text),
              optionsBuilder: (textEditingValue) {
                if (textEditingValue.text.isEmpty) return AppConstants.marques;
                return AppConstants.marques.where((m) =>
                    m.toLowerCase().contains(textEditingValue.text.toLowerCase()));
              },
              onSelected: (selection) => _marqueController.text = selection,
              fieldViewBuilder: (context, controller, focusNode, onFieldSubmitted) {
                if (_marqueController.text.isNotEmpty && controller.text.isEmpty) {
                  controller.text = _marqueController.text;
                }
                return TextFormField(
                  controller: controller,
                  focusNode: focusNode,
                  decoration: const InputDecoration(
                    labelText: 'Marque *',
                    prefixIcon: Icon(Icons.directions_car),
                  ),
                  onChanged: (value) => _marqueController.text = value,
                  validator: (value) =>
                  (value == null || value.isEmpty) ? 'Marque requise' : null,
                );
              },
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: _modeleController,
              decoration: const InputDecoration(
                labelText: 'Modèle *',
                prefixIcon: Icon(Icons.car_rental),
              ),
              validator: (value) =>
              (value == null || value.isEmpty) ? 'Modèle requis' : null,
            ),
            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _anneeController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: const InputDecoration(
                      labelText: 'Année *',
                      prefixIcon: Icon(Icons.calendar_today),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) return 'Requis';
                      final annee = int.tryParse(value);
                      if (annee == null || annee < 1900 || annee > DateTime.now().year + 1) {
                        return 'Année invalide';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextFormField(
                    controller: _kilometrageController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: const InputDecoration(
                      labelText: 'Km *',
                      prefixIcon: Icon(Icons.speed),
                    ),
                    validator: (value) =>
                    (value == null || value.isEmpty) ? 'Requis' : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: _prixController,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(
                labelText: 'Prix (€) *',
                prefixIcon: Icon(Icons.euro),
              ),
              validator: (value) =>
              (value == null || value.isEmpty) ? 'Prix requis' : null,
            ),
            const SizedBox(height: 24),

            _buildSectionTitle('Caractéristiques'),
            const SizedBox(height: 12),

            DropdownButtonFormField<String>(
              value: _carburantSelected,
              decoration: const InputDecoration(
                labelText: 'Carburant',
                prefixIcon: Icon(Icons.local_gas_station),
              ),
              items: AppConstants.carburants
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (value) => setState(() => _carburantSelected = value),
            ),
            const SizedBox(height: 16),

            DropdownButtonFormField<String>(
              value: _transmissionSelected,
              decoration: const InputDecoration(
                labelText: 'Transmission',
                prefixIcon: Icon(Icons.settings),
              ),
              items: AppConstants.transmissions
                  .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                  .toList(),
              onChanged: (value) => setState(() => _transmissionSelected = value),
            ),
            const SizedBox(height: 16),

            DropdownButtonFormField<String>(
              value: _etatSelected,
              decoration: const InputDecoration(
                labelText: 'État',
                prefixIcon: Icon(Icons.info),
              ),
              items: AppConstants.etats
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: (value) => setState(() => _etatSelected = value),
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: _couleurController,
              decoration: const InputDecoration(
                labelText: 'Couleur',
                prefixIcon: Icon(Icons.palette),
              ),
            ),
            const SizedBox(height: 24),

            _buildSectionTitle('Localisation'),
            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: TextFormField(
                    controller: _villeController,
                    decoration: const InputDecoration(
                      labelText: 'Ville',
                      prefixIcon: Icon(Icons.location_city),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextFormField(
                    controller: _codePostalController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: const InputDecoration(
                      labelText: 'Code postal',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            _buildSectionTitle('Description'),
            const SizedBox(height: 12),

            TextFormField(
              controller: _descriptionController,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Description',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 24),

            // ✅ Photos section
            _buildSectionTitle('Photos (URLs)'),
            const SizedBox(height: 12),

            TextField(
              controller: _photoUrlController,
              decoration: const InputDecoration(
                labelText: 'URL de la photo',
                prefixIcon: Icon(Icons.link),
                hintText: 'https://...',
              ),
            ),
            const SizedBox(height: 8),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _addPhotoUrl,
                icon: const Icon(Icons.add),
                label: const Text('Ajouter une photo'),
              ),
            ),
            const SizedBox(height: 12),

            if (_photoUrls.isNotEmpty)
              Column(
                children: List.generate(_photoUrls.length, (index) {
                  final url = _photoUrls[index];
                  return Card(
                    child: ListTile(
                      leading: const Icon(Icons.image, color: AppColors.primary),
                      title: Text(
                        url,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete, color: AppColors.error),
                        onPressed: () => setState(() => _photoUrls.removeAt(index)),
                      ),
                    ),
                  );
                }),
              )
            else
              const Text('Aucune photo ajoutée.', style: TextStyle(color: AppColors.textSecondary)),

            const SizedBox(height: 32),

            CustomButton(
              text: isEdit ? 'MODIFIER' : 'CRÉER',
              onPressed: _saveAnnonce,
              isLoading: _isLoading,
              icon: isEdit ? Icons.edit : Icons.add,
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: AppColors.primary,
      ),
    );
  }
}