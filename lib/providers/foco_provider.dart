import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/models.dart';

/// Proveedor principal de estado para Foco.
/// Gestiona el consumo de TMDB, la caché del reparto y la persistencia de la Watchlist.
class FocoProvider extends ChangeNotifier {
  // Parámetros base para las consultas a la API v3 de TMDB y almacenamiento local.
  static const String _baseUrl = 'api.themoviedb.org';
  static const String _apiKey = 'e2e52623f9b751663bf0ebd5a25a8210';
  static const String _language = 'es-ES';
  static const String _watchlistKey = 'foco_watchlist';

  List<Movie> nowPlayingMovies = [];
  List<Movie> popularMovies = [];
  List<Movie> topRatedMovies = [];
  List<Movie> watchlist = [];

  /// Caché en memoria del reparto indexado por ID de película para evitar peticiones repetidas.
  final Map<int, List<Cast>> movieCastCache = {};

  int _popularPage = 0;
  int _topRatedPage = 0;
  bool _isLoadingPopular = false;
  bool _isLoadingTopRated = false;

  FocoProvider() {
    getNowPlayingMovies();
    getPopularMovies();
    getTopRatedMovies();
    loadWatchlist();
  }

  /// Ejecuta una petición GET segura a TMDB y devuelve el cuerpo JSON o null si falla.
  Future<String?> _getJsonData(
    String endpoint, {
    int? page,
    Map<String, String>? extraParams,
  }) async {
    final queryParams = <String, String>{
      'api_key': _apiKey,
      'language': _language,
      if (page != null) 'page': '$page',
      if (extraParams != null) ...extraParams,
    };

    final uri = Uri.https(_baseUrl, endpoint, queryParams);

    try {
      final response = await http.get(uri);
      if (response.statusCode == 200) {
        return response.body;
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  /// Obtiene las películas actualmente en cartelera.
  Future<void> getNowPlayingMovies() async {
    final jsonData = await _getJsonData('/3/movie/now_playing', page: 1);
    if (jsonData == null) return;

    final response = MovieResponse.fromJson(jsonData);
    nowPlayingMovies = response.results;
    notifyListeners();
  }

  /// Obtiene películas populares de forma paginada para el scroll infinito.
  Future<void> getPopularMovies() async {
    if (_isLoadingPopular) return;
    _isLoadingPopular = true;
    _popularPage++;

    final jsonData = await _getJsonData('/3/movie/popular', page: _popularPage);
    if (jsonData != null) {
      final response = MovieResponse.fromJson(jsonData);
      popularMovies = [...popularMovies, ...response.results];
      notifyListeners();
    } else {
      _popularPage--;
    }

    _isLoadingPopular = false;
  }

  /// Obtiene películas mejor valoradas de forma paginada para el scroll infinito.
  Future<void> getTopRatedMovies() async {
    if (_isLoadingTopRated) return;
    _isLoadingTopRated = true;
    _topRatedPage++;

    final jsonData = await _getJsonData(
      '/3/movie/top_rated',
      page: _topRatedPage,
    );
    if (jsonData != null) {
      final response = MovieResponse.fromJson(jsonData);
      topRatedMovies = [...topRatedMovies, ...response.results];
      notifyListeners();
    } else {
      _topRatedPage--;
    }

    _isLoadingTopRated = false;
  }

  /// Obtiene el reparto de una película priorizando la caché en memoria.
  Future<List<Cast>> getMovieCast(int movieId) async {
    if (movieCastCache.containsKey(movieId)) {
      return movieCastCache[movieId]!;
    }

    final jsonData = await _getJsonData('/3/movie/$movieId/credits');
    if (jsonData == null) return [];

    final response = CreditsResponse.fromJson(jsonData);
    movieCastCache[movieId] = response.cast;
    return response.cast;
  }

  /// Busca el tráiler oficial en YouTube de una película; devuelve null si no existe.
  Future<MovieVideo?> getMovieTrailer(int movieId) async {
    final jsonData = await _getJsonData('/3/movie/$movieId/videos');
    if (jsonData == null) return null;

    final response = VideoResponse.fromJson(jsonData);
    for (final video in response.results) {
      if (video.isYoutubeTrailer && video.key.isNotEmpty) {
        return video;
      }
    }

    // Respaldo: cualquier video disponible en YouTube si no hay tráiler oficial.
    for (final video in response.results) {
      if (video.site.toLowerCase() == 'youtube' && video.key.isNotEmpty) {
        return video;
      }
    }

    return null;
  }

  /// Busca películas en TMDB a partir del texto ingresado por el usuario.
  Future<List<Movie>> searchMovies(String query) async {
    final cleanQuery = query.trim();
    if (cleanQuery.isEmpty) return [];

    final jsonData = await _getJsonData(
      '/3/search/movie',
      extraParams: {'query': cleanQuery},
    );
    if (jsonData == null) return [];

    final response = MovieResponse.fromJson(jsonData);
    return response.results;
  }

  /// Carga la Watchlist persistida localmente en SharedPreferences.
  Future<void> loadWatchlist() async {
    final prefs = await SharedPreferences.getInstance();
    final savedList = prefs.getStringList(_watchlistKey) ?? [];

    watchlist = savedList
        .map((movieJson) => Movie.fromJson(movieJson))
        .toList();
    notifyListeners();
  }

  /// Verifica si una película ya forma parte de la Watchlist.
  bool isInWatchlist(int movieId) {
    return watchlist.any((movie) => movie.id == movieId);
  }

  /// Agrega o elimina una película de la Watchlist y persiste el cambio.
  /// Devuelve true si fue agregada y false si fue eliminada.
  Future<bool> toggleWatchlist(Movie movie) async {
    final exists = isInWatchlist(movie.id);

    if (exists) {
      watchlist.removeWhere((item) => item.id == movie.id);
    } else {
      watchlist.insert(0, movie);
    }

    await _saveWatchlist();
    notifyListeners();
    return !exists;
  }

  /// Elimina todas las películas guardadas en la Watchlist local.
  Future<void> clearWatchlist() async {
    watchlist.clear();
    await _saveWatchlist();
    notifyListeners();
  }

  Future<void> _saveWatchlist() async {
    final prefs = await SharedPreferences.getInstance();
    final encodedList = watchlist.map((movie) => movie.toJson()).toList();
    await prefs.setStringList(_watchlistKey, encodedList);
  }
}
