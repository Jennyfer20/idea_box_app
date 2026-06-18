import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../main.dart';
import '../models/idea.dart';
import '../providers/idea_provider.dart';

class IdeaDetailScreen extends StatelessWidget {
  final Idea idea;

  const IdeaDetailScreen({super.key, required this.idea});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<IdeaProvider>();

    // Récupère la version à jour depuis le provider (les likes changent en temps réel)
    final currentIdea = provider.ideas.firstWhere(
      (i) => i.id == idea.id,
      orElse: () => idea,
    );
    final userHasLiked = provider.hasUserLiked(currentIdea);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Détails de l\'idée'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _showDeleteDialog(context),
            tooltip: 'Supprimer',
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildHeader(currentIdea),
            _buildContent(context, currentIdea, userHasLiked, provider),
          ],
        ),
      ),
    );
  }

  // EN-TÊTE avec dégradé bleu
  Widget _buildHeader(Idea idea) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [kPrimaryColor, kSecondaryColor],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Badges
          Wrap(
            spacing: 8,
            children: [
              _buildHeaderChip(idea.category),
              _buildStatusChip(idea.status),
              if (idea.isAnonymous)
                const Chip(
                  label: Text('Anonyme',
                      style: TextStyle(color: Colors.white, fontSize: 11)),
                  backgroundColor: Colors.black26,
                  visualDensity: VisualDensity.compact,
                ),
            ],
          ),
          const SizedBox(height: 16),
          // Titre
          Text(
            idea.title,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          // Auteur + date
          Row(
            children: [
              const Icon(Icons.person_outline, color: Colors.white70, size: 16),
              const SizedBox(width: 4),
              Text(
                idea.pseudoAuteur,
                style: const TextStyle(color: Colors.white70, fontSize: 13),
              ),
              const SizedBox(width: 16),
              const Icon(Icons.calendar_today, color: Colors.white70, size: 14),
              const SizedBox(width: 4),
              Text(
                DateFormat('dd/MM/yyyy à HH:mm').format(idea.createdAt),
                style: const TextStyle(color: Colors.white70, fontSize: 13),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // CONTENU principal
  Widget _buildContent(
    BuildContext context,
    Idea idea,
    bool userHasLiked,
    IdeaProvider provider,
  ) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Description
          const Text(
            'Description',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Text(
            idea.description,
            style: const TextStyle(fontSize: 16, height: 1.6),
          ),
          const SizedBox(height: 24),

          // Bouton LIKE central
          Center(
            child: GestureDetector(
              onTap: () => provider.toggleLike(idea.id!),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(
                    horizontal: 28, vertical: 14),
                decoration: BoxDecoration(
                  color:
                      userHasLiked ? Colors.red.shade50 : Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(
                    color: userHasLiked
                        ? Colors.red.shade300
                        : Colors.grey.shade300,
                    width: 2,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      userHasLiked ? Icons.favorite : Icons.favorite_border,
                      color: userHasLiked ? Colors.red : Colors.grey,
                      size: 26,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      '${idea.votes} personne${idea.votes > 1 ? 's aiment' : ' aime'} cette idée',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: userHasLiked ? Colors.red : Colors.grey[700],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Priorité admin (si définie)
          if (idea.prioriteAdmin.isNotEmpty) ...[
            const Divider(),
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.star, color: Colors.amber, size: 20),
                const SizedBox(width: 8),
                Text(
                  'Priorité : ${idea.prioriteAdmin}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildHeaderChip(String label) {
    return Chip(
      label: Text(label,
          style: const TextStyle(fontSize: 11, color: Colors.white)),
      backgroundColor: Colors.white24,
      visualDensity: VisualDensity.compact,
    );
  }

  Widget _buildStatusChip(String status) {
    Color color;
    switch (status) {
      case 'En cours d\'étude':
        color = Colors.blue.shade300;
        break;
      case 'Lu':
        color = Colors.orange.shade300;
        break;
      case 'Archivée':
        color = Colors.grey.shade400;
        break;
      default: // 'Nouvelle'
        color = Colors.green.shade400;
    }

    return Chip(
      label: Text(status,
          style: const TextStyle(fontSize: 11, color: Colors.white)),
      backgroundColor: color,
      visualDensity: VisualDensity.compact,
    );
  }

  void _showDeleteDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Supprimer l\'idée'),
        content: const Text('Êtes-vous sûr de vouloir supprimer cette idée ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              Navigator.pop(ctx);
              try {
                await context.read<IdeaProvider>().deleteIdea(idea.id!);
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Idée supprimée'),
                      backgroundColor: Colors.green,
                    ),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Erreur: $e'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
  }
}
