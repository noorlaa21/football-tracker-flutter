class Team {
  final String id;
  final String name;
  final String league;
  final String badgeUrl;
  final String note;

  Team({
    required this.id,
    required this.name,
    required this.league,
    required this.badgeUrl,
    this.note = '',
  });

  factory Team.fromApi(Map<String, dynamic> json) {
    return Team(
      id: (json['idTeam'] ?? '').toString(),
      name: (json['strTeam'] ?? '').toString(),
      league: (json['strLeague'] ?? '').toString(),
      badgeUrl: (json['strBadge'] ?? '').toString(),
      note: '',
    );
  }

  factory Team.fromMap(Map<String, dynamic> map) {
    return Team(
      id: (map['id'] ?? '').toString(),
      name: (map['name'] ?? '').toString(),
      league: (map['league'] ?? '').toString(),
      badgeUrl: (map['badgeUrl'] ?? '').toString(),
      note: (map['note'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'league': league,
      'badgeUrl': badgeUrl,
      'note': note,
    };
  }
}