import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/idea_provider.dart';
import '../widgets/idea_card.dart';
import 'idea_detail_screen.dart';

class IdeasScreen extends StatefulWidget {
  const IdeasScreen({super.key});

  @override
  State<IdeasScreen> createState() => _IdeasScreenState();
}

class _IdeasScreenState extends State<IdeasScreen> {
  String _query = '';
  String _selectedCategory = 'Tous';
  String _selectedStatus = 'Tous';
  String _sortBy = 'recent'; // 'recent' or 'popular'

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<IdeaProvider>();
    final all = provider.ideas;
    var filtered = all.where((i) {
      final matchesQuery = _query.isEmpty || i.title.toLowerCase().contains(_query.toLowerCase());
      final matchesCategory = _selectedCategory == 'Tous' || i.category == _selectedCategory;
      final matchesStatus = _selectedStatus == 'Tous' || i.status == _selectedStatus;
      return matchesQuery && matchesCategory && matchesStatus;
    }).toList();

    if (_sortBy == 'popular') {
      filtered.sort((a, b) => b.votes.compareTo(a.votes));
    } else {
      filtered.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Idées'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              children: [
                TextField(
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    hintText: 'Rechercher une idée...',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (v) => setState(() => _query = v),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _selectedCategory,
                        items: provider.categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                        onChanged: (v) => setState(() => _selectedCategory = v ?? 'Tous'),
                        decoration: const InputDecoration(labelText: 'Catégorie'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _selectedStatus,
                        items: provider.statuses.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                        onChanged: (v) => setState(() => _selectedStatus = v ?? 'Tous'),
                        decoration: const InputDecoration(labelText: 'Statut'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Text('Trier : '),
                    const SizedBox(width: 8),
                    ChoiceChip(
                      label: const Text('Récent'),
                      selected: _sortBy == 'recent',
                      onSelected: (_) => setState(() => _sortBy = 'recent'),
                    ),
                    const SizedBox(width: 8),
                    ChoiceChip(
                      label: const Text('Populaire'),
                      selected: _sortBy == 'popular',
                      onSelected: (_) => setState(() => _sortBy = 'popular'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(8),
              itemCount: filtered.length,
              itemBuilder: (context, index) {
                final idea = filtered[index];
                return IdeaCard(
                  idea: idea,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => IdeaDetailScreen(idea: idea)),
                  ),
                  onLike: () => provider.toggleLike(idea.id!),
                  userHasLiked: provider.hasUserLiked(idea),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
