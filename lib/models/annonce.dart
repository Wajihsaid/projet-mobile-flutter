class Annonce {
  final int? id;
  final String marque;
  final String modele;
  final int annee;
  final int kilometrage;
  final double prix;
  final String? carburant;
  final String? transmission;
  final String? couleur;
  final String? description;
  final String? ville;
  final String? codePostal;
  final int? nombrePortes;
  final int? nombrePlaces;
  final String? etat;

  final Vendeur? vendeur;
  final List<Photo>? photos;

  // ✅ pour envoyer au backend
  final List<String>? photosUrls;

  final DateTime? createdAt;

  Annonce({
    this.id,
    required this.marque,
    required this.modele,
    required this.annee,
    required this.kilometrage,
    required this.prix,
    this.carburant,
    this.transmission,
    this.couleur,
    this.description,
    this.ville,
    this.codePostal,
    this.nombrePortes,
    this.nombrePlaces,
    this.etat,
    this.vendeur,
    this.photos,
    this.photosUrls,
    this.createdAt,
  });

  factory Annonce.fromJson(Map<String, dynamic> json) {
    return Annonce(
      id: json['id'],
      marque: json['marque'] ?? '',
      modele: json['modele'] ?? '',
      annee: json['annee'] ?? 0,
      kilometrage: json['kilometrage'] ?? 0,
      prix: (json['prix'] as num?)?.toDouble() ?? 0.0,
      carburant: json['carburant'],
      transmission: json['transmission'],
      couleur: json['couleur'],
      description: json['description'],
      ville: json['ville'],
      codePostal: json['codePostal'],
      nombrePortes: json['nombrePortes'],
      nombrePlaces: json['nombrePlaces'],
      etat: json['etat'],
      vendeur: json['vendeur'] != null ? Vendeur.fromJson(json['vendeur']) : null,
      photos: json['photos'] != null
          ? (json['photos'] as List).map((p) => Photo.fromJson(p)).toList()
          : null,
      createdAt: json['createdAt'] != null ? DateTime.tryParse(json['createdAt']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'marque': marque,
      'modele': modele,
      'annee': annee,
      'kilometrage': kilometrage,
      'prix': prix,
      'carburant': carburant,
      'transmission': transmission,
      'couleur': couleur,
      'description': description,
      'ville': ville,
      'codePostal': codePostal,
      'nombrePortes': nombrePortes,
      'nombrePlaces': nombrePlaces,
      'etat': etat,
      'photosUrls': photosUrls, // ✅ IMPORTANT
    };
  }

  String get photoPrincipale {
    if (photos != null && photos!.isNotEmpty) {
      final principale = photos!.firstWhere(
            (p) => p.isPrincipale,
        orElse: () => photos!.first,
      );
      return principale.url;
    }
    return 'https://via.placeholder.com/400x300/1E1E1E/00BCD4?text=OccazCar';
  }
}

class Vendeur {
  final int id;
  final String nom;
  final String prenom;
  final String? telephone;
  final String email;

  Vendeur({
    required this.id,
    required this.nom,
    required this.prenom,
    this.telephone,
    required this.email,
  });

  factory Vendeur.fromJson(Map<String, dynamic> json) {
    return Vendeur(
      id: json['id'],
      nom: json['nom'] ?? '',
      prenom: json['prenom'] ?? '',
      telephone: json['telephone'],
      email: json['email'] ?? '',
    );
  }

  String get nomComplet => '$prenom $nom';
}

class Photo {
  final int? id;
  final String url;
  final bool isPrincipale;

  Photo({
    this.id,
    required this.url,
    this.isPrincipale = false,
  });

  factory Photo.fromJson(Map<String, dynamic> json) {
    return Photo(
      id: json['id'],
      url: json['url'] ?? '',
      isPrincipale: json['isPrincipale'] ?? false,
    );
  }
}