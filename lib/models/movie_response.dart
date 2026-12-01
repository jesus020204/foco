import 'dart:convert';

import 'movie.dart';

/// Respuesta paginada genérica de TMDB para listados y búsquedas de películas.
/// Reutilizable en now_playing, popular, top_rated y search/movie.
class MovieResponse {
  final int page;
  final List<Movie> results;
  final int totalPages;
  final int totalResults;

  MovieResponse({
    required this.page,
    required this.results,
    required this.totalPages,
    required this.totalResults,
  });

  factory MovieResponse.fromJson(String str) =>
      MovieResponse.fromMap(json.decode(str));

  factory MovieResponse.fromMap(Map<String, dynamic> json) => MovieResponse(
    page: json['page'] ?? 1,
    results: json['results'] != null
        ? List<Movie>.from(json['results'].map((x) => Movie.fromMap(x)))
        : [],
    totalPages: json['total_pages'] ?? 1,
    totalResults: json['total_results'] ?? 0,
  );
}
