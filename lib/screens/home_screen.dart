import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:idea_box_app/providers/idea_provider.dart';
import 'package:idea_box_app/models/idea.dart';
import 'package:idea_box_app/screens/submit_screen.dart';
import 'package:idea_box_app/screens/ideas_screen.dart';
import 'package:idea_box_app/screens/admin_screen.dart';
import 'package:idea_box_app/screens/idea_detail_screen.dart';
import 'package:idea_box_app/widgets/idea_card.dart';
import '../main.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final provider = context.read<IdeaProvider>();
      await provider.initUserId();
      provider.loadIdeas();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(color: kPrimaryColor),
              child: Text('Menu', style: TextStyle(color: Colors.white, fontSize: 18)),
            ),
            ListTile(
              leading: const Icon(Icons.home),
              title: const Text('Accueil'),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.list),
              title: const Text('Toutes les idées'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (_) => const IdeasScreen()));
              },
            ),
            ListTile(
              leading: const Icon(Icons.add),
              title: const Text('Soumettre une idée'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (_) => const SubmitScreen()));
              },
            ),
            ListTile(
              leading: const Icon(Icons.admin_panel_settings),
              title: const Text('Admin'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminScreen()));
              },
            ),
          ],
        ),
      ),
      appBar: AppBar(
        title: const Text('Boîte à Idées'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () => _showFilterDialog(context),
          ),
        ],
      ),
      body: Consumer<IdeaProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

            final ideas = provider.filteredIdeas;

            // compute basic stats
            final totalIdeas = provider.ideas.length;
            final totalVotes = provider.ideas.fold<int>(0, (s, i) => s + i.votes);
            final popular = provider.ideas.isEmpty
              ? null
              : provider.ideas.reduce((a, b) => a.votes >= b.votes ? a : b);

          if (ideas.isEmpty) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Statistiques', style: Theme.of(context).textTheme.titleLarge),
                          const SizedBox(height: 8),
                          Text('Total idées: $totalIdeas'),
                          Text('Total votes: $totalVotes'),
                          if (popular != null) ...[
                            const SizedBox(height: 8),
                            Text('Idée populaire: ${popular.title} (${popular.votes} votes)'),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.lightbulb_outline,
                          size: 100,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Aucune idée pour le moment',
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Ajoutez votre première idée !',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[500],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: ideas.length,
            itemBuilder: (context, index) {
              final idea = ideas[index];
              return IdeaCard(
                idea: idea,
                onTap: () => _navigateToDetail(context, idea),
                onLike: () => provider.toggleLike(idea.id!),
                userHasLiked: provider.hasUserLiked(idea),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const SubmitScreen()),
        ),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _navigateToDetail(BuildContext context, Idea idea) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => IdeaDetailScreen(idea: idea)),
    );
  }

  void _showFilterDialog(BuildContext context) {
    final provider = context.read<IdeaProvider>();
    String selectedCategory = provider.selectedCategory;
    String selectedStatus = provider.selectedStatus;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Filtrer les idées'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<String>(
                    initialValue: selectedCategory,
                    items: provider.categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                    onChanged: (v) => setState(() => selectedCategory = v ?? 'Tous'),
                    decoration: const InputDecoration(labelText: 'Catégorie'),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: selectedStatus,
                    items: provider.statuses.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                    onChanged: (v) => setState(() => selectedStatus = v ?? 'Tous'),
                    decoration: const InputDecoration(labelText: 'Statut'),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    provider.resetFilters();
                    Navigator.pop(context);
                  },
                  child: const Text('Réinitialiser'),
                ),
                ElevatedButton(
                  onPressed: () {
                    provider.setCategory(selectedCategory);
                    provider.setStatus(selectedStatus);
                    Navigator.pop(context);
                  },
                  child: const Text('Appliquer'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}