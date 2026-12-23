import 'package:flutter/material.dart';
import '../database/sports_db.dart';
import '../models/team_model.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Team> _favorites = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    setState(() {
      _isLoading = true;
    });
    final teams = await SportsDb.instance.getFavoriteTeams();
    setState(() {
      _favorites = teams;
      _isLoading = false;
    });
  }

  Future<void> _deleteTeam(String id) async {
    await SportsDb.instance.deleteTeam(id);
    _loadFavorites();
  }

  Future<void> _editNote(Team team) async {
    final controller = TextEditingController(text: team.note);
    final result = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(team.name),
          content: TextField(
            controller: controller,
            decoration: const InputDecoration(hintText: 'Add a note'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, controller.text.trim()),
              child: const Text('Save'),
            ),
          ],
        );
      },
    );

    if (result != null) {
      await SportsDb.instance.updateNote(team.id, result);
      _loadFavorites();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Favorite Teams'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _favorites.isEmpty
          ? const Center(child: Text('No favorite teams yet'))
          : ListView.builder(
        itemCount: _favorites.length,
        itemBuilder: (context, index) {
          final team = _favorites[index];
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: ListTile(
              leading: team.badgeUrl.isNotEmpty
                  ? Image.network(
                team.badgeUrl,
                width: 44,
                height: 44,
                errorBuilder: (_, __, ___) => const Icon(Icons.sports_soccer),
              )
                  : const Icon(Icons.sports_soccer),
              title: Text(team.name),
              subtitle: Text(
                team.note.isEmpty ? team.league : '${team.league} - ${team.note}',
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit),
                    onPressed: () => _editNote(team),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete),
                    onPressed: () => _deleteTeam(team.id),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}