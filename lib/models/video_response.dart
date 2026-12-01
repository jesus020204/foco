import 'dart:convert';

/// Respuesta del endpoint /movie/{id}/videos de TMDB.
class VideoResponse {
  final int id;
  final List<MovieVideo> results;

  VideoResponse({required this.id, required this.results});

  factory VideoResponse.fromJson(String str) =>
      VideoResponse.fromMap(json.decode(str));

  factory VideoResponse.fromMap(Map<String, dynamic> json) => VideoResponse(
    id: json['id'] ?? 0,
    results: json['results'] != null
        ? List<MovieVideo>.from(
            json['results'].map((x) => MovieVideo.fromMap(x)),
          )
        : [],
  );
}

/// Video promocional asociado a una película (tráiler o teaser en YouTube).
class MovieVideo {
  final String id;
  final String key;
  final String name;
  final String site;
  final String type;

  MovieVideo({
    required this.id,
    required this.key,
    required this.name,
    required this.site,
    required this.type,
  });

  /// Indica si el video corresponde a un tráiler alojado en YouTube.
  bool get isYoutubeTrailer =>
      site.toLowerCase() == 'youtube' && type.toLowerCase() == 'trailer';

  /// URL directa para reproducir el video en YouTube.
  String get youtubeUrl => 'https://www.youtube.com/watch?v=$key';

  factory MovieVideo.fromMap(Map<String, dynamic> json) => MovieVideo(
    id: json['id'] ?? '',
    key: json['key'] ?? '',
    name: json['name'] ?? 'Tráiler',
    site: json['site'] ?? '',
    type: json['type'] ?? '',
  );
}
