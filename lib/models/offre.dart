class Offre {
  final int? id;
  final double montant;
  final String? message;
  final String? reponseVendeur; // ✅ nouveau
  final String statut;
  final DateTime? createdAt;

  Offre({
    this.id,
    required this.montant,
    this.message,
    this.reponseVendeur,
    required this.statut,
    this.createdAt,
  });

  factory Offre.fromJson(Map<String, dynamic> json) {
    return Offre(
      id: json['id'],
      montant: (json['montant'] as num).toDouble(),
      message: json['message'],
      reponseVendeur: json['reponseVendeur'], // ✅ nouveau
      statut: json['statut'] ?? 'EN_ATTENTE',
      createdAt: json['createdAt'] != null ? DateTime.tryParse(json['createdAt']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'montant': montant,
      'message': message,
    };
  }
}