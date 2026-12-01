import 'dart:convert';

/// Respuesta del endpoint /movie/{id}/credits de TMDB.
class CreditsResponse {
  final int id;
  final List<Cast> cast;

  CreditsResponse({required this.id, required this.cast});

  factory CreditsResponse.fromJson(String str) =>
      CreditsResponse.fromMap(json.decode(str));

  factory CreditsResponse.fromMap(Map<String, dynamic> json) => CreditsResponse(
    id: json['id'] ?? 0,
    cast: json['cast'] != null
        ? List<Cast>.from(json['cast'].map((x) => Cast.fromMap(x)))
        : [],
  );
}

/// Integrante del reparto de una película con manejo seguro de foto y personaje.
class Cast {
  final int id;
  final String name;
  final String character;
  final String? profilePath;

  Cast({
    required this.id,
    required this.name,
    required this.character,
    this.profilePath,
  });

  /// URL completa del retrato en TMDB o null si el actor no tiene foto.
  String? get fullProfileUrl {
    if (profilePath == null || profilePath!.isEmpty) return null;
    return 'https://image.tmdb.org/t/p/w185$profilePath';
  }

  factory Cast.fromMap(Map<String, dynamic> json) => Cast(
    id: json['id'] ?? 0,
    name: json['name'] ?? 'Sin nombre',
    character: (json['character'] as String?)?.trim().isNotEmpty == true
        ? json['character']
        : 'Reparto',
    profilePath: json['profile_path'],
  );
}
