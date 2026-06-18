import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/idea.dart';
import '../services/database_service.dart';

class IdeaProvider with ChangeNotifier {
  List<Idea> _ideas = [];
  String _selectedCategory = 'Tous';
  String _selectedStatus = 'Tous';
  bool _isLoading = false;
  String _userId = ''; // ID unique de l'appareil pour suivre les likes

  List<Idea> get ideas => _ideas;
  String get selectedCategory => _selectedCategory;
  String get selectedStatus => _selectedStatus;
  bool get isLoading => _isLoading;
  String get userId => _userId;

  // Statuts en français (conforme au guide)
  final List<String> statuses = [
    'Tous',
    'Nouvelle',
    'Lu',
    'En cours d\'étude',
    'Archivée',
  ];

  final List<String> categories = [
    'Tous',
    'Innovation',
    'Amélioration',
    'Produit',
    'Service',
    'Process',
    'Autre',
  ];

  final List<String> priorites = ['', 'Intéressant', 'Prioritaire'];

  List<Idea> get filteredIdeas {
    List<Idea> filtered = _ideas;

    if (_selectedCategory != 'Tous') {
      filtered =
          filtered.where((idea) => idea.category == _selectedCategory).toList();
    }

    if (_selectedStatus != 'Tous') {
      filtered =
          filtered.where((idea) => idea.status == _selectedStatus).toList();
    }

    return filtered;
  }

  // ❤️ VÉRIFIE SI L'UTILISATEUR COURANT A LIKÉ UNE IDÉE
  bool hasUserLiked(Idea idea) {
    return idea.likedBy.contains(_userId);
  }

  // 🔑 INITIALISER L'ID UTILISATEUR (stocké en local pour persister entre sessions)
  Future<void> initUserId() async {
    final prefs = await SharedPreferences.getInstance();
    String? storedId = prefs.getString('user_id');

    if (storedId == null || storedId.isEmpty) {
      // Générer un ID unique pseudo-aléatoire
      final random = Random.secure();
      final values = List<int>.generate(16, (_) => random.nextInt(256));
      storedId = values.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
      await prefs.setString('user_id', storedId);
      debugPrint('🔑 Nouvel ID utilisateur créé : $storedId');
    } else {
      debugPrint('🔑 ID utilisateur récupéré : $storedId');
    }

    _userId = storedId;
    notifyListeners();
  }

  void loadIdeas() {
    _isLoading = true;
    notifyListeners();

    DatabaseService.instance.getAllIdeas().listen(
      (list) {
        _ideas = list;
        _isLoading = false;
        notifyListeners();
      },
      onError: (e) {
        debugPrint('Erreur lors du chargement des idées: $e');
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  Future<void> addIdea(Idea idea) async {
    try {
      final newIdea = await DatabaseService.instance.createIdea(idea);
      _ideas.insert(0, newIdea);
      notifyListeners();
    } catch (e) {
      debugPrint('Erreur lors de l\'ajout de l\'idée: $e');
      rethrow;
    }
  }

  Future<void> updateIdea(Idea idea) async {
    try {
      await DatabaseService.instance.updateIdea(idea);
      final index = _ideas.indexWhere((i) => i.id == idea.id);
      if (index != -1) {
        _ideas[index] = idea;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Erreur lors de la mise à jour de l\'idée: $e');
      rethrow;
    }
  }

  Future<void> deleteIdea(String id) async {
    try {
      await DatabaseService.instance.deleteIdea(id);
      _ideas.removeWhere((idea) => idea.id == id);
      notifyListeners();
    } catch (e) {
      debugPrint('Erreur lors de la suppression de l\'idée: $e');
      rethrow;
    }
  }

  // ❤️ LIKER / UNLIKER UNE IDÉE
  Future<void> toggleLike(String ideaId) async {
    if (_userId.isEmpty) return;
    try {
      await DatabaseService.instance.toggleLike(ideaId, _userId);
      // La mise à jour locale se fait via le stream Firestore automatiquement
    } catch (e) {
      debugPrint('Erreur lors du like: $e');
      rethrow;
    }
  }

  // 🛠️ METTRE À JOUR LES CHAMPS ADMIN
  Future<void> updateAdminFields(
    String ideaId, {
    required String status,
    required String prioriteAdmin,
    required String notesAdmin,
  }) async {
    try {
      await DatabaseService.instance.updateAdminFields(
        ideaId,
        status: status,
        prioriteAdmin: prioriteAdmin,
        notesAdmin: notesAdmin,
      );
    } catch (e) {
      debugPrint('Erreur lors de la mise à jour admin: $e');
      rethrow;
    }
  }

  void setCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void setStatus(String status) {
    _selectedStatus = status;
    notifyListeners();
  }

  void resetFilters() {
    _selectedCategory = 'Tous';
    _selectedStatus = 'Tous';
    notifyListeners();
  }
}
