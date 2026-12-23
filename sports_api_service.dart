import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/team_model.dart';

class SportsApiService {
  static const String _baseUrl = 'https://www.thesportsdb.com/api/v1/json/123';

  Future<List<Team>> searchTeams(String query) async {
    final cleanQuery = query.trim();
    if (cleanQuery.isEmpty) {
      return [];
    }

    final uri = Uri.parse('$_baseUrl/searchteams.php?t=${Uri.encodeComponent(cleanQuery)}');
    final response = await http.get(uri);

    if (response.statusCode != 200) {
      throw Exception('Failed to load teams');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final rawTeams = data['teams'];
    if (rawTeams == null) {
      return [];
    }

    return (rawTeams as List)
        .map((item) => Team.fromApi(item as Map<String, dynamic>))
        .toList();
  }
}