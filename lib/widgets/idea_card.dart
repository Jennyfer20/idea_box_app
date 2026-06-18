import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../main.dart';
import '../models/idea.dart';

class IdeaCard extends StatelessWidget {
  final Idea idea;
  final VoidCallback onTap;
  final VoidCallback onLike;    // ❤️ Like / unlike
  final bool userHasLiked;      // true si l'utilisateur courant a déjà liké

  const IdeaCard({
    super.key,
    required this.idea,
    required this.onTap,
    required this.onLike,
    required this.userHasLiked,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Ligne badges + like
              Row(
                children: [
                  _buildCategoryChip(idea.category),
                  const SizedBox(width: 8),
                  _buildStatusChip(idea.status),
                  const SizedBox(width: 8),
                  if (idea.isAnonymous) _buildAnonymousChip(),
                  const Spacer(),
                  _buildLikeButton(),
                ],
              ),
              const SizedBox(height: 12),

              // Titre
              Text(
                idea.title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),

              // Description tronquée
              Text(
                idea.description,
                style: TextStyle(fontSize: 14, color: Colors.grey[700]),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 12),

              // Auteur + date
              Row(
                children: [
                  Icon(Icons.person_outline, size: 14, color: Colors.grey[600]),
                  const SizedBox(width: 4),
                  Text(
                    idea.pseudoAuteur,
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                  const Spacer(),
                  Icon(Icons.calendar_today,
                      size: 14, color: Colors.grey[600]),
                  const SizedBox(width: 4),
                  Text(
                    DateFormat('dd/MM/yyyy').format(idea.createdAt),
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ❤️ BOUTON LIKE (cœur plein si déjà liké, cœur vide sinon)
  Widget _buildLikeButton() {
    return InkWell(
      onTap: onLike,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: userHasLiked
              ? Colors.red.shade50
              : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: userHasLiked ? Colors.red.shade200 : Colors.grey.shade300,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              userHasLiked ? Icons.favorite : Icons.favorite_border,
              size: 18,
              color: userHasLiked ? Colors.red : Colors.grey,
            ),
            const SizedBox(width: 4),
            Text(
              '${idea.votes}',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: userHasLiked ? Colors.red : Colors.grey[700],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAnonymousChip() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Row(
        children: [
          Icon(Icons.person_off, size: 12, color: Colors.grey),
          SizedBox(width: 4),
          Text('Anonyme',
              style: TextStyle(fontSize: 11, color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildCategoryChip(String category) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xFFE8F4FD),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: kPrimaryColor.withValues(alpha: 0.3)),
      ),
      child: Text(
        category,
        style: const TextStyle(
          fontSize: 11,
          color: kPrimaryColor,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildStatusChip(String status) {
    Color color;
    switch (status) {
      case 'En cours d\'étude':
        color = Colors.blue;
        break;
      case 'Lu':
        color = Colors.orange;
        break;
      case 'Archivée':
        color = Colors.grey;
        break;
      default: // 'Nouvelle'
        color = Colors.green;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        status,
        style: const TextStyle(
          fontSize: 11,
          color: Colors.white,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
