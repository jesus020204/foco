import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/foco_provider.dart';
import '../search/foco_search_delegate.dart';
import '../themes/app_theme.dart';
import '../widgets/widgets.dart';

/// Pantalla principal con carrusel en cartelera y listados paginados por categoría.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final focoProvider = Provider.of<FocoProvider>(context);
    final size = MediaQuery.of(context).size;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: const BoxDecoration(
                color: AppTheme.indigoBlue,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 8),
            const Text('foco'),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () =>
                showSearch(context: context, delegate: FocoSearchDelegate()),
            icon: const Icon(Icons.search_rounded),
            tooltip: 'Buscar película',
          ),
          IconButton(
            onPressed: () => Navigator.pushNamed(context, '/watchlist'),
            icon: _WatchlistBadgeIcon(count: focoProvider.watchlist.length),
            tooltip: 'Mi Watchlist',
          ),
          IconButton(
            onPressed: () => Navigator.pushNamed(context, '/about'),
            icon: const Icon(Icons.info_outline_rounded),
            tooltip: 'Acerca de foco',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(16, 4, 16, size.height * 0.012),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'En cartelera',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.inkBlack,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.acidLime,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Text(
                      'TMDB Live',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.inkBlack,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            FocoCardSwiper(movies: focoProvider.nowPlayingMovies),
            const SizedBox(height: 20),
            FocoMovieSlider(
              movies: focoProvider.popularMovies,
              title: 'Populares',
              heroPrefix: 'popular',
              onNextPage: focoProvider.getPopularMovies,
            ),
            const SizedBox(height: 24),
            FocoMovieSlider(
              movies: focoProvider.topRatedMovies,
              title: 'Mejor valoradas',
              heroPrefix: 'top-rated',
              onNextPage: focoProvider.getTopRatedMovies,
            ),
            const SizedBox(height: 24),
            _QuickAccessBento(watchlistCount: focoProvider.watchlist.length),
          ],
        ),
      ),
    );
  }
}

/// Icono de Watchlist con contador flotante cuando existen películas guardadas.
class _WatchlistBadgeIcon extends StatelessWidget {
  final int count;

  const _WatchlistBadgeIcon({required this.count});

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        const Icon(Icons.bookmark_outline_rounded),
        if (count > 0)
          Positioned(
            top: -5,
            right: -6,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
              decoration: BoxDecoration(
                color: AppTheme.indigoBlue,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                count > 99 ? '99+' : '$count',
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.surfaceWhite,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Bloque Bento inferior con accesos rápidos a Watchlist y a la información del proyecto.
class _QuickAccessBento extends StatelessWidget {
  final int watchlistCount;

  const _QuickAccessBento({required this.watchlistCount});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () => Navigator.pushNamed(context, '/watchlist'),
              child: BentoContainer(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.bookmark_rounded,
                      color: AppTheme.indigoBlue,
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Mi Watchlist',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.inkBlack,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$watchlistCount guardadas',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: GestureDetector(
              onTap: () => Navigator.pushNamed(context, '/about'),
              child: const BentoContainer(
                padding: EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.movie_filter_rounded,
                      color: AppTheme.indigoBlue,
                    ),
                    SizedBox(height: 10),
                    Text(
                      'Acerca de foco',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.inkBlack,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Créditos y envío',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
