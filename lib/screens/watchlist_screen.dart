import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../providers/foco_provider.dart';
import '../themes/app_theme.dart';
import '../widgets/widgets.dart';

/// Pantalla de películas guardadas localmente mediante SharedPreferences.
class WatchlistScreen extends StatelessWidget {
  const WatchlistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final focoProvider = Provider.of<FocoProvider>(context);
    final watchlist = focoProvider.watchlist;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mi Watchlist'),
        actions: [
          if (watchlist.isNotEmpty)
            IconButton(
              onPressed: () => _confirmClearWatchlist(context, focoProvider),
              icon: const Icon(Icons.delete_sweep_rounded),
              tooltip: 'Vaciar Watchlist',
            ),
        ],
      ),
      body: watchlist.isEmpty
          ? const _EmptyWatchlistState()
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                  child: BentoContainer(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Películas guardadas',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.inkBlack,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.acidLime,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '${watchlist.length}',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.inkBlack,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                    itemCount: watchlist.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (_, int index) => _WatchlistMovieCard(
                      movie: watchlist[index],
                      onRemove: () =>
                          _removeMovie(context, focoProvider, watchlist[index]),
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  /// Solicita confirmación obligatoria antes de vaciar toda la Watchlist.
  void _confirmClearWatchlist(BuildContext context, FocoProvider focoProvider) {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppTheme.surfaceWhite,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Vaciar Watchlist',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: AppTheme.inkBlack,
          ),
        ),
        content: const Text(
          'Esta acción eliminará todas las películas guardadas en este dispositivo.',
          style: TextStyle(color: AppTheme.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text(
              'Cancelar',
              style: TextStyle(color: AppTheme.textSecondary),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              await focoProvider.clearWatchlist();
              if (!dialogContext.mounted) return;
              Navigator.pop(dialogContext);
              if (!context.mounted) return;
              _showFloatingSnackBar(
                context,
                'Se vació tu Watchlist correctamente.',
              );
            },
            child: const Text('Vaciar'),
          ),
        ],
      ),
    );
  }

  /// Retira una película individual y ofrece retroalimentación mediante SnackBar flotante.
  Future<void> _removeMovie(
    BuildContext context,
    FocoProvider focoProvider,
    Movie movie,
  ) async {
    await focoProvider.toggleWatchlist(movie);
    if (!context.mounted) return;
    _showFloatingSnackBar(
      context,
      '"${movie.title}" eliminada de tu Watchlist.',
    );
  }

  /// Muestra un SnackBar flotante con estilo Bento consistente.
  void _showFloatingSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          dismissDirection: DismissDirection.horizontal,
          backgroundColor: AppTheme.inkBlack,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          content: Text(
            message,
            style: const TextStyle(color: AppTheme.surfaceWhite),
          ),
        ),
      );
  }
}

/// Estado vacío cuando el usuario aún no guarda películas en su Watchlist.
class _EmptyWatchlistState extends StatelessWidget {
  const _EmptyWatchlistState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: BentoContainer(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.bookmark_border_rounded,
                size: 56,
                color: AppTheme.indigoBlue,
              ),
              const SizedBox(height: 12),
              const Text(
                'Tu Watchlist está vacía',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.inkBlack,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Guarda películas desde su pantalla de detalles para verlas más tarde.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  height: 1.4,
                  color: AppTheme.textSecondary,
                ),
              ),
              const SizedBox(height: 18),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Explorar catálogo'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Tarjeta Bento de película guardada con acceso a detalles y botón de eliminación.
class _WatchlistMovieCard extends StatelessWidget {
  final Movie movie;
  final VoidCallback onRemove;

  const _WatchlistMovieCard({required this.movie, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    final heroTag = 'watchlist-${movie.id}';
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
                  width: 74,
                  height: 108,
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
                    movie.overview,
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
            IconButton(
              onPressed: onRemove,
              icon: const Icon(
                Icons.bookmark_remove_rounded,
                color: AppTheme.textSecondary,
              ),
              tooltip: 'Quitar de Watchlist',
            ),
          ],
        ),
      ),
    );
  }

  /// Renderiza el póster remoto con respaldo local.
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
