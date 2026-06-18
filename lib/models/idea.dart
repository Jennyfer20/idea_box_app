import 'package:cloud_firestore/cloud_firestore.dart';

// 📦 MODÈLE DE DONNÉES - Représente une idée
class Idea {
  final String? id;
  final String title;
  final String description;
  final String category;
  final DateTime createdAt;
  final String status;        // 'Nouvelle', 'Lu', 'En cours d\'étude', 'Archivée'
  final int votes;
  final bool isAnonymous;
  final String pseudoAuteur;  // Nom affiché publiquement (ou 'Anonyme')
  final String auteurReel;    // Vrai nom (visible uniquement en admin)
  final String prioriteAdmin; // '', 'Intéressant', 'Prioritaire'
  final String notesAdmin;    // Notes internes de l'admin
  final List<String> likedBy; // IDs des utilisateurs ayant liké

  Idea({
    this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.createdAt,
    this.status = 'Nouvelle',
    this.votes = 0,
    this.isAnonymous = true,
    this.pseudoAuteur = 'Anonyme',
    this.auteurReel = '',
    this.prioriteAdmin = '',
    this.notesAdmin = '',
    this.likedBy = const [],
  });

  // 🔄 CONVERTIR L'IDÉE EN MAP POUR FIREBASE
  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'category': category,
      'createdAt': Timestamp.fromDate(createdAt),
      'status': status,
      'votes': votes,
      'isAnonymous': isAnonymous,
      'pseudoAuteur': pseudoAuteur,
      'auteurReel': auteurReel,
      'prioriteAdmin': prioriteAdmin,
      'notesAdmin': notesAdmin,
      'likedBy': likedBy,
    };
  }

  // 🔄 CRÉER UNE IDÉE DEPUIS UN DOCUMENT FIRESTORE
  factory Idea.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    return Idea(
      id: doc.id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      category: data['category'] ?? '',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      status: data['status'] ?? 'Nouvelle',
      votes: data['votes'] ?? 0,
      isAnonymous: data['isAnonymous'] ?? true,
      pseudoAuteur: data['pseudoAuteur'] ?? 'Anonyme',
      auteurReel: data['auteurReel'] ?? '',
      prioriteAdmin: data['prioriteAdmin'] ?? '',
      notesAdmin: data['notesAdmin'] ?? '',
      likedBy: List<String>.from(data['likedBy'] ?? []),
    );
  }

  // 📋 CRÉER UNE COPIE MODIFIÉE DE L'IDÉE
  Idea copyWith({
    String? id,
    String? title,
    String? description,
    String? category,
    DateTime? createdAt,
    String? status,
    int? votes,
    bool? isAnonymous,
    String? pseudoAuteur,
    String? auteurReel,
    String? prioriteAdmin,
    String? notesAdmin,
    List<String>? likedBy,
  }) {
    return Idea(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      createdAt: createdAt ?? this.createdAt,
      status: status ?? this.status,
      votes: votes ?? this.votes,
      isAnonymous: isAnonymous ?? this.isAnonymous,
      pseudoAuteur: pseudoAuteur ?? this.pseudoAuteur,
      auteurReel: auteurReel ?? this.auteurReel,
      prioriteAdmin: prioriteAdmin ?? this.prioriteAdmin,
      notesAdmin: notesAdmin ?? this.notesAdmin,
      likedBy: likedBy ?? this.likedBy,
    );
  }
}
