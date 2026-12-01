import 'dart:convert';

/// Modelo principal de una película proveniente de TMDB.
/// Incluye parseo defensivo para campos opcionales y serialización para Watchlist.
class Movie {
  final int id;
  final String title;
  final String originalTitle;
  final String overview;
  final String? posterPath;
  final String? backdropPath;
  final String releaseDate;
  final double voteAverage;
  final List<int> genreIds;

  /// Identificador único opcional para animaciones Hero entre pantallas.
  String? heroId;

  Movie({
    required this.id,
    required this.title,
    required this.originalTitle,
    required this.overview,
    required this.releaseDate,
    required this.voteAverage,
    required this.genreIds,
    this.posterPath,
    this.backdropPath,
    this.heroId,
  });

  /// URL completa del póster en TMDB o null si la película no tiene imagen.
  String? get fullPosterUrl {
    if (posterPath == null || posterPath!.isEmpty) return null;
    return 'https://image.tmdb.org/t/p/w500$posterPath';
  }

  /// URL completa de la imagen de fondo en TMDB o null si no está disponible.
  String? get fullBackdropUrl {
    if (backdropPath == null || backdropPath!.isEmpty) return null;
    return 'https://image.tmdb.org/t/p/w780$backdropPath';
  }

  /// Año de estreno extraído de forma segura desde releaseDate (YYYY-MM-DD).
  String get releaseYear {
    if (releaseDate.length >= 4) {
      return releaseDate.substring(0, 4);
    }
    return 'S/F';
  }

  /// Calificación formateada a un decimal.
  String get formattedRating => voteAverage.toStringAsFixed(1);

  factory Movie.fromJson(String str) => Movie.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory Movie.fromMap(Map<String, dynamic> json) => Movie(
    id: json['id'] ?? 0,
    title: (json['title'] as String?)?.trim().isNotEmpty == true
        ? json['title']
        : 'Sin título',
    originalTitle: json['original_title'] ?? '',
    overview: (json['overview'] as String?)?.trim().isNotEmpty == true
        ? json['overview']
        : 'Sin descripción disponible para esta película.',
    posterPath: json['poster_path'],
    backdropPath: json['backdrop_path'],
    releaseDate: json['release_date'] ?? '',
    voteAverage: (json['vote_average'] as num?)?.toDouble() ?? 0.0,
    genreIds: json['genre_ids'] != null
        ? List<int>.from(json['genre_ids'].map((x) => x))
        : [],
  );

  /// Convierte la instancia a mapa para persistencia local en SharedPreferences.
  Map<String, dynamic> toMap() => {
    'id': id,
    'title': title,
    'original_title': originalTitle,
    'overview': overview,
    'poster_path': posterPath,
    'backdrop_path': backdropPath,
    'release_date': releaseDate,
    'vote_average': voteAverage,
    'genre_ids': genreIds,
  };
}
