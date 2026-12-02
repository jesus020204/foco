import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../providers/foco_provider.dart';
import '../themes/app_theme.dart';
import '../widgets/widgets.dart';

/// Delegado de búsqueda conectado al endpoint /search/movie de TMDB.
class FocoSearchDelegate extends SearchDelegate {
  @override
  String get searchFieldLabel => 'Buscar película...';

  @override
  List<Widget>? buildActions(BuildContext context) {
    return [
      if (query.isNotEmpty)
        IconButton(
          onPressed: () => query = '',
          icon: const Icon(Icons.clear_rounded),
          tooltip: 'Limpiar búsqueda',
        ),
    ];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
      onPressed: () => close(context, null),
      icon: const Icon(Icons.arrow_back_rounded),
      tooltip: 'Volver',
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    final cleanQuery = query.trim();
    if (cleanQuery.isEmpty) {
      return const _EmptyContainer();
    }

    final focoProvider = Provider.of<FocoProvider>(context, listen: false);

    return FutureBuilder<List<Movie>>(
      future: focoProvider.searchMovies(cleanQuery),
      builder: (_, AsyncSnapshot<List<Movie>> snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: AppTheme.indigoBlue),
          );
        }

        final movies = snapshot.data ?? [];
        if (movies.isEmpty) {
          return _EmptyContainer(
            icon: Icons.search_off_rounded,
            message: 'No se encontraron resultados para "$cleanQuery"',
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: movies.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (_, int index) => _MovieSearchItem(movie: movies[index]),
        );
      },
    );
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    final cleanQuery = query.trim();
    if (cleanQuery.isEmpty) {
      return const _EmptyContainer();
    }

    final focoProvider = Provider.of<FocoProvider>(context, listen: false);

    return FutureBuilder<List<Movie>>(
      future: focoProvider.searchMovies(cleanQuery),
      builder: (_, AsyncSnapshot<List<Movie>> snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: AppTheme.indigoBlue),
          );
        }

        final movies = snapshot.data ?? [];
        if (movies.isEmpty) {
          return _EmptyContainer(
            icon: Icons.movie_filter_outlined,
            message: 'Sin sugerencias para "$cleanQuery"',
          );
        }

        // Limita las sugerencias a 5 resultados para mantener la vista ágil.
        final suggestions = movies.take(5).toList();

        return ListView.separated(
          padding: const EdgeInsets.symmetric(vertical: 8),
          itemCount: suggestions.length,
          separatorBuilder: (_, _) =>
              const Divider(height: 1, color: AppTheme.borderColor),
          itemBuilder: (_, int index) {
            final movie = suggestions[index];
            return ListTile(
              leading: const Icon(
                Icons.search_rounded,
                color: AppTheme.indigoBlue,
              ),
              title: Text(
                movie.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppTheme.inkBlack,
                ),
              ),
              subtitle: Text(
                movie.releaseYear,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppTheme.textSecondary,
                ),
              ),
              trailing: const Icon(
                Icons.north_west_rounded,
                size: 18,
                color: AppTheme.textSecondary,
              ),
              onTap: () {
                query = movie.title;
                showResults(context);
              },
            );
          },
        );
      },
    );
  }
}

/// Estado vacío mostrado cuando no hay texto de búsqueda o no existen coincidencias.
class _EmptyContainer extends StatelessWidget {
  final IconData icon;
  final String message;

  const _EmptyContainer({
    this.icon = Icons.movie_creation_outlined,
    this.message = 'Busca una peli',
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 76, color: AppTheme.borderColor),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppTheme.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Tarjeta de resultado individual con póster, título, calificación y sinopsis truncada.
class _MovieSearchItem extends StatelessWidget {
  final Movie movie;

  const _MovieSearchItem({required this.movie});

  @override
  Widget build(BuildContext context) {
    final heroTag = 'search-${movie.id}';
    movie.heroId = heroTag;

    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, '/details', arguments: movie),
      child: BentoContainer(
        padding: const EdgeInsets.all(10),
        borderRadius: 18,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Hero(
              tag: heroTag,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: 72,
                  height: 104,
                  child: _buildPoster(movie.fullPosterUrl),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    movie.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.inkBlack,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      RatingBadge(rating: movie.formattedRating),
                      const SizedBox(width: 8),
                      Text(
                        movie.releaseYear,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    movie.overview.isNotEmpty
                        ? movie.overview
                        : 'Sin descripción disponible.',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      height: 1.35,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPoster(String? posterUrl) {
    if (posterUrl == null) {
      return Image.asset('assets/images/no_image.png', fit: BoxFit.cover);
    }

    return FadeInImage(
      placeholder: const AssetImage('assets/images/no_image.png'),
      image: NetworkImage(posterUrl),
      fit: BoxFit.cover,
      imageErrorBuilder: (_, _, _) =>
          Image.asset('assets/images/no_image.png', fit: BoxFit.cover),
    );
  }
}
