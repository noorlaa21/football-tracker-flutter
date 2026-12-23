import 'package:flutter/material.dart';
import '../database/sports_db.dart';
import '../models/team_model.dart';
import '../services/sports_api_service.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  final SportsApiService _apiService = SportsApiService();

  List<Team> _results = [];
  bool _isLoading = false;
  String? _error;

  Future<void> _search() async {
    final query = _controller.text.trim();
    if (query.isEmpty) return;

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final teams = await _apiService.searchTeams(query);
      setState(() {
        _results = teams;
        _isLoading = false;
      });
    } catch (_) {
      setState(() {
        _error = 'Could not load teams';
        _isLoading = false;
      });
    }
  }

  Future<void> _saveTeam(Team team) async {
    await SportsDb.instance.saveTeam(team);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${team.name} saved')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Search Teams'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(
                      hintText: 'Enter team name',
                      border: OutlineInputBorder(),
                    ),
                    onSubmitted: (_) => _search(),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _search,
                  child: const Text('Search'),
                ),
              ],
            ),
          ),
          if (_isLoading)
            const Expanded(child: Center(child: CircularProgressIndicator()))
          else if (_error != null)
            Expanded(child: Center(child: Text(_error!)))
          else
            Expanded(
              child: ListView.builder(
                itemCount: _results.length,
                itemBuilder: (context, index) {
                  final team = _results[index];
                  return ListTile(
                    leading: team.badgeUrl.isNotEmpty
                        ? Image.network(
                      team.badgeUrl,
                      width: 40,
                      height: 40,
                      errorBuilder: (_, __, ___) => const Icon(Icons.sports_soccer),
                    )
                        : const Icon(Icons.sports_soccer),
                    title: Text(team.name),
                    subtitle: Text(team.league),
                    trailing: IconButton(
                      icon: const Icon(Icons.favorite_border),
                      onPressed: () => _saveTeam(team),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}