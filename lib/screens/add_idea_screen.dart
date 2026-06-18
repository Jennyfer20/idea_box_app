import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/idea.dart';
import '../providers/idea_provider.dart';

class AddIdeaScreen extends StatefulWidget {
  const AddIdeaScreen({super.key});

  @override
  State<AddIdeaScreen> createState() => _AddIdeaScreenState();
}

class _AddIdeaScreenState extends State<AddIdeaScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _pseudoController = TextEditingController();
  String _selectedCategory = 'Innovation';
  bool _isAnonymous = false;

  final List<String> _categories = [
    'Innovation',
    'Amélioration',
    'Produit',
    'Service',
    'Process',
    'Autre',
  ];

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _pseudoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nouvelle Idée'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Partagez votre idée',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                'Votre contribution peut faire la différence !',
                style: TextStyle(fontSize: 14, color: Colors.grey[600]),
              ),
              const SizedBox(height: 24),

              // Titre
              TextFormField(
                controller: _titleController,
                decoration: InputDecoration(
                  labelText: 'Titre de l\'idée *',
                  hintText: 'Ex: Améliorer le processus de...',
                  prefixIcon: const Icon(Icons.lightbulb_outline),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Veuillez entrer un titre';
                  }
                  if (value.trim().length < 5) {
                    return 'Le titre doit contenir au moins 5 caractères';
                  }
                  return null;
                },
                maxLength: 255,
              ),
              const SizedBox(height: 16),

              // Catégorie
              DropdownButtonFormField<String>(
                initialValue: _selectedCategory,
                decoration: InputDecoration(
                  labelText: 'Catégorie',
                  prefixIcon: const Icon(Icons.category),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                items: _categories
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (value) =>
                    setState(() => _selectedCategory = value!),
              ),
              const SizedBox(height: 16),

              // Description
              TextFormField(
                controller: _descriptionController,
                decoration: InputDecoration(
                  labelText: 'Description détaillée *',
                  hintText:
                      'Décrivez votre idée, son intérêt, comment la mettre en œuvre...',
                  prefixIcon: const Icon(Icons.description),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  alignLabelWithHint: true,
                ),
                maxLines: 6,
                maxLength: 1000,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Veuillez entrer une description';
                  }
                  if (value.trim().length < 20) {
                    return 'La description doit contenir au moins 20 caractères';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Toggle anonymat
              Card(
                child: SwitchListTile(
                  title: const Text('Soumettre anonymement'),
                  subtitle: Text(
                    _isAnonymous
                        ? 'Votre nom ne sera pas affiché publiquement'
                        : 'Votre nom sera visible par tous',
                    style:
                        TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                  value: _isAnonymous,
                  onChanged: (v) => setState(() => _isAnonymous = v),
                  secondary: Icon(
                    _isAnonymous ? Icons.person_off : Icons.person,
                    color: _isAnonymous ? Colors.grey : Colors.blue,
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Champ pseudo/nom (désactivé si anonyme)
              AnimatedOpacity(
                opacity: _isAnonymous ? 0.4 : 1.0,
                duration: const Duration(milliseconds: 200),
                child: TextFormField(
                  controller: _pseudoController,
                  enabled: !_isAnonymous,
                  decoration: InputDecoration(
                    labelText:
                        _isAnonymous ? 'Nom (masqué)' : 'Votre nom / pseudo',
                    hintText: 'Ex: Marie Martin',
                    prefixIcon: const Icon(Icons.badge),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  maxLength: 100,
                ),
              ),
              const SizedBox(height: 24),

              // Bouton soumettre
              ElevatedButton.icon(
                onPressed: _submitIdea,
                icon: const Icon(Icons.send),
                label: const Text('Envoyer l\'idée'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.cancel),
                label: const Text('Annuler'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _submitIdea() async {
    if (!_formKey.currentState!.validate()) return;

    final provider = context.read<IdeaProvider>();
    final pseudo = _isAnonymous
        ? 'Anonyme'
        : (_pseudoController.text.trim().isEmpty
            ? 'Anonyme'
            : _pseudoController.text.trim());

    final idea = Idea(
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      category: _selectedCategory,
      isAnonymous: _isAnonymous,
      createdAt: DateTime.now(),
      status: 'Nouvelle',
      pseudoAuteur: pseudo,
      auteurReel: _pseudoController.text.trim(), // toujours enregistré côté admin
    );

    try {
      await provider.addIdea(idea);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Idée envoyée avec succès !'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
