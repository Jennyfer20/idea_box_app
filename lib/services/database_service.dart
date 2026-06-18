import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/idea.dart';

// 🔥 SERVICE QUI GÈRE TOUTES LES INTERACTIONS AVEC FIREBASE
class DatabaseService {
  static final DatabaseService instance = DatabaseService._init();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  DatabaseService._init();

  // 📂 RÉFÉRENCE À LA COLLECTION "ideas" dans Firestore
  CollectionReference get _ideasCollection => _firestore.collection('ideas');

  // ➕ CRÉER UNE NOUVELLE IDÉE
  Future<Idea> createIdea(Idea idea) async {
    debugPrint('🔥 Envoi vers Firestore : ${idea.title}');
    final docRef = await _ideasCollection.add(idea.toMap());
    debugPrint('✅ Idée créée avec ID : ${docRef.id}');
    return idea.copyWith(id: docRef.id);
  }

  // 📖 RÉCUPÉRER TOUTES LES IDÉES (EN TEMPS RÉEL)
  Stream<List<Idea>> getAllIdeas() {
    debugPrint('🔥 Écoute des changements dans Firestore...');
    return _ideasCollection
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      debugPrint('📥 Reçu ${snapshot.docs.length} idées de Firestore');
      return snapshot.docs.map((doc) => Idea.fromFirestore(doc)).toList();
    });
  }

  // ✏️ METTRE À JOUR UNE IDÉE
  Future<void> updateIdea(Idea idea) async {
    debugPrint('🔥 Mise à jour de l\'idée ${idea.id}');
    await _ideasCollection.doc(idea.id).update(idea.toMap());
    debugPrint('✅ Idée mise à jour dans Firestore');
  }

  // 🗑️ SUPPRIMER UNE IDÉE
  Future<void> deleteIdea(String id) async {
    debugPrint('🔥 Suppression de l\'idée $id');
    await _ideasCollection.doc(id).delete();
    debugPrint('✅ Idée supprimée de Firestore');
  }

  // ❤️ LIKER / UNLIKER UNE IDÉE (avec suivi par utilisateur)
  // Utilise une transaction pour éviter les conflits simultanés
  // - Si l'utilisateur a déjà liké → retire le like
  // - Sinon → ajoute le like
  Future<void> toggleLike(String ideaId, String userId) async {
    debugPrint('🔥 Toggle like pour idée $ideaId par utilisateur $userId');

    final docRef = _ideasCollection.doc(ideaId);

    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(docRef);
      if (!snapshot.exists) return;

      final likedBy = List<String>.from(snapshot.get('likedBy') ?? []);
      final currentVotes = (snapshot.get('votes') as num?)?.toInt() ?? 0;

      if (likedBy.contains(userId)) {
        // Déjà liké → retirer le like
        likedBy.remove(userId);
        transaction.update(docRef, {
          'likedBy': likedBy,
          'votes': currentVotes - 1,
        });
        debugPrint('💔 Like retiré. Nouveau total: ${currentVotes - 1}');
      } else {
        // Pas encore liké → ajouter le like
        likedBy.add(userId);
        transaction.update(docRef, {
          'likedBy': likedBy,
          'votes': currentVotes + 1,
        });
        debugPrint('❤️ Like ajouté. Nouveau total: ${currentVotes + 1}');
      }
    });
  }

  // 🛠️ METTRE À JOUR LES CHAMPS ADMIN (statut, priorité, notes)
  Future<void> updateAdminFields(
    String ideaId, {
    required String status,
    required String prioriteAdmin,
    required String notesAdmin,
  }) async {
    debugPrint('🔥 Mise à jour admin pour idée $ideaId');
    await _ideasCollection.doc(ideaId).update({
      'status': status,
      'prioriteAdmin': prioriteAdmin,
      'notesAdmin': notesAdmin,
    });
    debugPrint('✅ Champs admin mis à jour');
  }
}
