import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../main.dart';
import '../models/idea.dart';
import '../providers/idea_provider.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  bool _authenticated = false;
  final _passwordController = TextEditingController();

  // ⚠️ En production, utiliser Firebase Auth plutôt qu'un mot de passe hardcodé
  static const _adminPassword = 'admin123';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _showPasswordDialog());
  }

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _showPasswordDialog() async {
    _passwordController.clear();
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.admin_panel_settings, color: kPrimaryColor),
            SizedBox(width: 8),
            Text('Accès Admin'),
          ],
        ),
        content: TextField(
          controller: _passwordController,
          obscureText: true,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Mot de passe',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.lock),
          ),
          onSubmitted: (_) => _checkPassword(ctx),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              Navigator.of(context).pop();
            },
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () => _checkPassword(ctx),
            child: const Text('Entrer'),
          ),
        ],
      ),
    );
  }

  void _checkPassword(BuildContext dialogContext) {
    if (_passwordController.text == _adminPassword) {
      Navigator.of(dialogContext).pop();
      setState(() => _authenticated = true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Mot de passe incorrect'),
          backgroundColor: Colors.red,
        ),
      );
      _passwordController.clear();
    }
  }

  Future<void> _confirmDelete(Idea idea) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirmer la suppression'),
        content: Text('Supprimer "${idea.title}" ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      final messenger = ScaffoldMessenger.of(context);
      try {
        await context.read<IdeaProvider>().deleteIdea(idea.id!);
        messenger.showSnackBar(
          const SnackBar(
            content: Text('Idée supprimée'),
            backgroundColor: Colors.green,
          ),
        );
      } catch (e) {
        messenger.showSnackBar(
          const SnackBar(
            content: Text('Erreur lors de la suppression'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<IdeaProvider>();
    final ideas = provider.ideas;

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.admin_panel_settings),
            SizedBox(width: 8),
            Text('Administration'),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Chip(
              label: Text(
                '${ideas.length} idée${ideas.length > 1 ? 's' : ''}',
                style: const TextStyle(color: Colors.white, fontSize: 12),
              ),
              backgroundColor: kSecondaryColor,
            ),
          ),
        ],
      ),
      body: !_authenticated
          ? const Center(child: CircularProgressIndicator())
          : ideas.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.inbox, size: 64, color: Colors.grey),
                      SizedBox(height: 16),
                      Text(
                        'Aucune idée à gérer',
                        style: TextStyle(fontSize: 18, color: Colors.grey),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: ideas.length,
                  itemBuilder: (context, index) {
                    return _AdminIdeaCard(
                      idea: ideas[index],
                      statuses: provider.statuses
                          .where((s) => s != 'Tous')
                          .toList(),
                      priorites: provider.priorites,
                      onDelete: () => _confirmDelete(ideas[index]),
                    );
                  },
                ),
    );
  }
}

// 🃏 CARTE ADMIN POUR CHAQUE IDÉE
class _AdminIdeaCard extends StatefulWidget {
  final Idea idea;
  final List<String> statuses;
  final List<String> priorites;
  final VoidCallback onDelete;

  const _AdminIdeaCard({
    required this.idea,
    required this.statuses,
    required this.priorites,
    required this.onDelete,
  });

  @override
  State<_AdminIdeaCard> createState() => _AdminIdeaCardState();
}

class _AdminIdeaCardState extends State<_AdminIdeaCard> {
  late String _status;
  late String _prioriteAdmin;
  late TextEditingController _notesController;
  bool _expanded = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _status = widget.idea.status;
    _prioriteAdmin = widget.idea.prioriteAdmin;
    _notesController = TextEditingController(text: widget.idea.notesAdmin);
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      await context.read<IdeaProvider>().updateAdminFields(
            widget.idea.id!,
            status: _status,
            prioriteAdmin: _prioriteAdmin,
            notesAdmin: _notesController.text,
          );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Modifications enregistrées'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Erreur lors de la sauvegarde'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'En cours d\'étude':
        return Colors.blue;
      case 'Lu':
        return Colors.orange;
      case 'Archivée':
        return Colors.grey;
      default:
        return Colors.green;
    }
  }

  Color _prioriteColor(String priorite) {
    switch (priorite) {
      case 'Prioritaire':
        return Colors.red.shade100;
      case 'Intéressant':
        return Colors.orange.shade100;
      default:
        return Colors.grey.shade100;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        children: [
          // En-tête cliquable
          InkWell(
            onTap: () => setState(() => _expanded = !_expanded),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.idea.title,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        // Auteur réel (visible uniquement ici)
                        Row(
                          children: [
                            const Icon(Icons.person, size: 14,
                                color: Colors.grey),
                            const SizedBox(width: 4),
                            Text(
                              widget.idea.isAnonymous
                                  ? '${widget.idea.auteurReel} (anonyme)'
                                  : widget.idea.auteurReel.isNotEmpty
                                      ? widget.idea.auteurReel
                                      : widget.idea.pseudoAuteur,
                              style: const TextStyle(
                                  fontSize: 12, color: Colors.grey),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            // Statut actuel
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: _statusColor(_status),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                _status,
                                style: const TextStyle(
                                    fontSize: 11, color: Colors.white),
                              ),
                            ),
                            const SizedBox(width: 8),
                            // Likes
                            const Icon(Icons.favorite,
                                size: 14, color: Colors.red),
                            const SizedBox(width: 2),
                            Text(
                              '${widget.idea.votes}',
                              style: const TextStyle(fontSize: 12),
                            ),
                            if (_prioriteAdmin.isNotEmpty) ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: _prioriteColor(_prioriteAdmin),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  _prioriteAdmin,
                                  style: const TextStyle(
                                      fontSize: 11, color: Colors.black87),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                  Column(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.delete_outline,
                            color: Colors.red),
                        onPressed: widget.onDelete,
                        tooltip: 'Supprimer',
                      ),
                      Icon(
                        _expanded
                            ? Icons.expand_less
                            : Icons.expand_more,
                        color: Colors.grey,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Panneau d'édition (si développé)
          if (_expanded)
            Container(
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                border: Border(
                  top: BorderSide(color: Colors.grey.shade200),
                ),
                borderRadius:
                    const BorderRadius.vertical(bottom: Radius.circular(12)),
              ),
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Description complète
                  Text(
                    widget.idea.description,
                    style: TextStyle(fontSize: 13, color: Colors.grey[700]),
                  ),
                  const SizedBox(height: 12),
                  const Divider(),
                  const SizedBox(height: 8),
                  const Text(
                    'Actions admin',
                    style: TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                  const SizedBox(height: 10),

                  // Dropdown statut
                  DropdownButtonFormField<String>(
                    initialValue: _status,
                    decoration: const InputDecoration(
                      labelText: 'Statut',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    items: widget.statuses
                        .map((s) =>
                            DropdownMenuItem(value: s, child: Text(s)))
                        .toList(),
                    onChanged: (v) => setState(() => _status = v ?? _status),
                  ),
                  const SizedBox(height: 10),

                  // Dropdown priorité
                  DropdownButtonFormField<String>(
                    initialValue: _prioriteAdmin,
                    decoration: const InputDecoration(
                      labelText: 'Priorité',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    items: widget.priorites
                        .map((p) => DropdownMenuItem(
                              value: p,
                              child: Text(p.isEmpty ? '(aucune)' : p),
                            ))
                        .toList(),
                    onChanged: (v) =>
                        setState(() => _prioriteAdmin = v ?? _prioriteAdmin),
                  ),
                  const SizedBox(height: 10),

                  // Notes admin
                  TextField(
                    controller: _notesController,
                    decoration: const InputDecoration(
                      labelText: 'Notes admin',
                      border: OutlineInputBorder(),
                      isDense: true,
                      hintText: 'Commentaires internes...',
                    ),
                    maxLines: 3,
                  ),
                  const SizedBox(height: 12),

                  // Bouton sauvegarder
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _saving ? null : _save,
                      icon: _saving
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.save),
                      label:
                          Text(_saving ? 'Enregistrement...' : 'Enregistrer'),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
