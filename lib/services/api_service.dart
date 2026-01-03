import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/annonce.dart';
import '../models/offre.dart';

class ApiService {
  // IMPORTANT: Pour l'émulateur Android, utilisez 10.0.2.2
  // Pour un vrai téléphone, utilisez l'IP de votre PC (ex: 192.168.1.100)
  static const String baseUrl = 'http://10.0.2.2:8080/api';

  // ==================== AUTHENTIFICATION ====================

  static Future<Map<String, dynamic>> register({
    required String email,
    required String password,
    required String nom,
    required String prenom,
    required String telephone,
    required String role,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/register'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email,
          'password': password,
          'nom': nom,
          'prenom': prenom,
          'telephone': telephone,
          'role': role,
        }),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Erreur lors de l\'inscription');
      }
    } catch (e) {
      throw Exception('Erreur de connexion au serveur: $e');
    }
  }

  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email,
          'password': password,
        }),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Email ou mot de passe incorrect');
      }
    } catch (e) {
      throw Exception('Erreur de connexion au serveur: $e');
    }
  }

  // ==================== ANNONCES ====================

  static Future<List<Annonce>> getAllAnnonces() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/annonces'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => Annonce.fromJson(json)).toList();
      } else {
        throw Exception('Erreur lors du chargement des annonces');
      }
    } catch (e) {
      throw Exception('Erreur de connexion: $e');
    }
  }

  static Future<List<Annonce>> getAnnoncesByVendeur(int vendeurId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/annonces/vendeur/$vendeurId'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => Annonce.fromJson(json)).toList();
      } else {
        throw Exception('Erreur lors du chargement des annonces');
      }
    } catch (e) {
      throw Exception('Erreur de connexion: $e');
    }
  }

  static Future<Annonce> getAnnonceById(int id) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/annonces/$id'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        return Annonce.fromJson(jsonDecode(response.body));
      } else {
        throw Exception('Annonce non trouvée');
      }
    } catch (e) {
      throw Exception('Erreur de connexion: $e');
    }
  }

  static Future<Annonce> createAnnonce(Annonce annonce, int vendeurId) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/annonces'),
        headers: {
          'Content-Type': 'application/json',
          'User-Id': vendeurId.toString(),
        },
        body: jsonEncode(annonce.toJson()),
      );

      if (response.statusCode == 200) {
        return Annonce.fromJson(jsonDecode(response.body));
      } else {
        throw Exception('Erreur lors de la création de l\'annonce');
      }
    } catch (e) {
      throw Exception('Erreur de connexion: $e');
    }
  }

  static Future<Annonce> updateAnnonce(int id, Annonce annonce, int vendeurId) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/annonces/$id'),
        headers: {
          'Content-Type': 'application/json',
          'User-Id': vendeurId.toString(),
        },
        body: jsonEncode(annonce.toJson()),
      );

      if (response.statusCode == 200) {
        return Annonce.fromJson(jsonDecode(response.body));
      } else {
        throw Exception('Erreur lors de la modification');
      }
    } catch (e) {
      throw Exception('Erreur de connexion: $e');
    }
  }

  static Future<void> deleteAnnonce(int id, int vendeurId) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/annonces/$id'),
        headers: {
          'Content-Type': 'application/json',
          'User-Id': vendeurId.toString(),
        },
      );

      if (response.statusCode != 200) {
        throw Exception('Erreur lors de la suppression');
      }
    } catch (e) {
      throw Exception('Erreur de connexion: $e');
    }
  }

  static Future<List<Annonce>> searchAnnonces({
    String? marque,
    String? modele,
    double? prixMin,
    double? prixMax,
    int? anneeMin,
    int? anneeMax,
    String? carburant,
  }) async {
    try {
      Map<String, String> queryParams = {};
      if (marque != null && marque.isNotEmpty) queryParams['marque'] = marque;
      if (modele != null && modele.isNotEmpty) queryParams['modele'] = modele;
      if (prixMin != null) queryParams['prixMin'] = prixMin.toString();
      if (prixMax != null) queryParams['prixMax'] = prixMax.toString();
      if (anneeMin != null) queryParams['anneeMin'] = anneeMin.toString();
      if (anneeMax != null) queryParams['anneeMax'] = anneeMax.toString();
      if (carburant != null && carburant.isNotEmpty) queryParams['carburant'] = carburant;

      final uri = Uri.parse('$baseUrl/annonces/search').replace(queryParameters: queryParams);
      final response = await http.get(uri);

      if (response.statusCode == 200) {
        List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => Annonce.fromJson(json)).toList();
      } else {
        throw Exception('Erreur lors de la recherche');
      }
    } catch (e) {
      throw Exception('Erreur de connexion: $e');
    }
  }
  // ===== CHAT =====

  static Future<Map<String, dynamic>> getConversationByOffre(int offreId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/chat/conversation/offre/$offreId'),
      headers: {'Content-Type': 'application/json'},
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Erreur conversation: ${response.statusCode} ${response.body}');
    }
  }

  static Future<List<dynamic>> getMessages(int conversationId, int userId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/chat/messages/$conversationId'),
      headers: {
        'Content-Type': 'application/json',
        'User-Id': userId.toString(),
      },
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body) as List<dynamic>;
    } else {
      throw Exception('Erreur messages: ${response.statusCode} ${response.body}');
    }
  }

  static Future<Map<String, dynamic>> sendMessage({
    required int conversationId,
    required int userId,
    required String content,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/chat/messages'),
      headers: {
        'Content-Type': 'application/json',
        'User-Id': userId.toString(),
      },
      body: jsonEncode({
        'conversationId': conversationId,
        'content': content,
      }),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Erreur envoi message: ${response.statusCode} ${response.body}');
    }
  }

  // ==================== OFFRES ====================

  static Future<Offre> createOffre(int annonceId, double montant, String message, int acheteurId) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/offres'),
        headers: {
          'Content-Type': 'application/json',
          'User-Id': acheteurId.toString(),
        },
        body: jsonEncode({
          'annonceId': annonceId,
          'montant': montant,
          'message': message,
        }),
      );

      if (response.statusCode == 200) {
        return Offre.fromJson(jsonDecode(response.body));
      } else {
        throw Exception('Erreur lors de la création de l\'offre');
      }
    } catch (e) {
      throw Exception('Erreur de connexion: $e');
    }
  }
  static Future<List<Offre>> getOffresByAcheteur(int acheteurId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/offres/acheteur/$acheteurId'),
      headers: {'Content-Type': 'application/json'},
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((e) => Offre.fromJson(e)).toList();
    } else {
      throw Exception('Erreur chargement offres: ${response.statusCode} ${response.body}');
    }
  }
  static Future<List<Offre>> getOffresByAnnonce(int annonceId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/offres/annonce/$annonceId'),
      );

      if (response.statusCode == 200) {
        List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => Offre.fromJson(json)).toList();
      } else {
        throw Exception('Erreur lors du chargement des offres');
      }
    } catch (e) {
      throw Exception('Erreur de connexion: $e');
    }
  }
  static Future<void> repondreOffre({
    required int offreId,
    required String reponse,
    required int vendeurId,
  }) async {
    final response = await http.put(
      Uri.parse('$baseUrl/offres/$offreId/reponse'),
      headers: {
        'Content-Type': 'application/json',
        'User-Id': vendeurId.toString(),
      },
      body: jsonEncode({'reponse': reponse}),
    );

    if (response.statusCode != 200) {
      throw Exception('Erreur réponse offre: ${response.statusCode} ${response.body}');
    }
  }
}