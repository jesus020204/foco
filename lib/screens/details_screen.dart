import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../providers/foco_provider.dart';
import '../themes/app_theme.dart';
import '../widgets/widgets.dart';

/// Pantalla de detalle de película con SliverAppBar, tráiler en línea, sinopsis y reparto.
class DetailsScreen extends StatelessWidget {
  const DetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is! Movie) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detalle')),
        body: const Center(
          child: Text('No se encontró información de la película.'),
        ),
      );
    }

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          _CustomAppBar(movie: args),
          SliverList(
            delegate: SliverChildListDelegate([
              _PosterAndTitle(movie: args),
              _TrailerButton(movieId: args.id),
              _Overview(movie: args),
              _CastingCards(movieId: args.id),
              const SizedBox(height: 28),
            ]),
          ),
        ],
      ),
    );
  }
}

/// Cabecera colapsable con imagen de fondo y contenedor semitransparente para legibilidad.
class _CustomAppBar extends StatelessWidget {
  final Movie movie;

  const _CustomAppBar({required this.movie});

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      backgroundColor: AppTheme.indigoBlue,
      foregroundColor: AppTheme.surfaceWhite,
      expandedHeight: 230,
      floating: false,
      pinned: true,
      flexibleSpace: FlexibleSpaceBar(
        centerTitle: true,
        titlePadding: const EdgeInsets.all(0),
        title: Container(
          width: double.infinity,
          alignment: Alignment.bottomCenter,
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          // Fondo oscuro con alfa hexadecimal para mantener contraste sobre el backdrop.
          color: const Color(0x99141416),
          child: Text(
            movie.title,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppTheme.surfaceWhite,
            ),
          ),
        ),
        background: _buildBackdrop(movie.fullBackdropUrl),
      ),
    );
  }

  /// Renderiza el backdrop remoto con respaldo local ante valores nulos o errores de red.
  Widget _buildBackdrop(String? backdropUrl) {
    if (backdropUrl == null) {
      return Image.asset('assets/images/no_image.png', fit: BoxFit.cover);
    }

    return FadeInImage(
      placeholder: const AssetImage('assets/images/no_image.png'),
      image: NetworkImage(backdropUrl),
      fit: BoxFit.cover,
      imageErrorBuilder: (_, _, _) =>
          Image.asset('assets/images/no_image.png', fit: BoxFit.cover),
    );
  }
}

/// Sección superior con póster animado por Hero, metadatos y acción de Watchlist.
class _PosterAndTitle extends StatelessWidget {
  final Movie movie;

  const _PosterAndTitle({required this.movie});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final heroTag = movie.heroId ?? 'details-${movie.id}';

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
      child: BentoContainer(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Hero(
              tag: heroTag,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: SizedBox(
                  width: size.width * 0.28,
                  height: 164,
                  child: _buildPoster(movie.fullPosterUrl),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    movie.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.inkBlack,
                    ),
                  ),
                  if (movie.originalTitle.isNotEmpty &&
                      movie.originalTitle != movie.title) ...[
                    const SizedBox(height: 4),
                    Text(
                      movie.originalTitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      RatingBadge(
                        rating: movie.formattedRating,
                        showSource: true,
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.mistGray,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppTheme.borderColor),
                        ),
                        child: Text(
                          movie.releaseYear,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.inkBlack,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _WatchlistToggleButton(movie: movie),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Renderiza el póster remoto con imagen de respaldo local.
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

/// Botón reactivo para guardar o retirar la película de la Watchlist sin reconstruir los FutureBuilder.
class _WatchlistToggleButton extends StatelessWidget {
  final Movie movie;

  const _WatchlistToggleButton({required this.movie});

  @override
  Widget build(BuildContext context) {
    // Se aísla el escucha en Consumer para no relanzar las consultas de tráiler y reparto.
    return Consumer<FocoProvider>(
      builder: (context, focoProvider, _) {
        final saved = focoProvider.isInWatchlist(movie.id);

        return SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () async {
              final added = await focoProvider.toggleWatchlist(movie);
              if (!context.mounted) return;
              _showWatchlistSnackBar(context, added);
            },
            style: OutlinedButton.styleFrom(
              backgroundColor: saved ? AppTheme.acidLime : AppTheme.mistGray,
              foregroundColor: AppTheme.inkBlack,
              side: BorderSide(
                color: saved ? AppTheme.acidLime : AppTheme.borderColor,
              ),
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            icon: Icon(
              saved
                  ? Icons.bookmark_added_rounded
                  : Icons.bookmark_add_outlined,
              size: 18,
            ),
            label: Text(
              saved ? 'En mi Watchlist' : 'Guardar en Watchlist',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ),
        );
      },
    );
  }

  /// Muestra un SnackBar flotante indicando el resultado de la operación en Watchlist.
  void _showWatchlistSnackBar(BuildContext context, bool added) {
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
            added
                ? '"${movie.title}" agregada a tu Watchlist.'
                : '"${movie.title}" eliminada de tu Watchlist.',
            style: const TextStyle(color: AppTheme.surfaceWhite),
          ),
        ),
      );
  }
}

/// Consulta el tráiler disponible en TMDB y habilita la navegación a TrailerScreen.
class _TrailerButton extends StatelessWidget {
  final int movieId;

  const _TrailerButton({required this.movieId});

  @override
  Widget build(BuildContext context) {
    final focoProvider = Provider.of<FocoProvider>(context, listen: false);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: FutureBuilder<MovieVideo?>(
        future: focoProvider.getMovieTrailer(movieId),
        builder: (_, AsyncSnapshot<MovieVideo?> snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const SizedBox(
              height: 48,
              child: Center(
                child: CircularProgressIndicator(color: AppTheme.indigoBlue),
              ),
            );
          }

          final video = snapshot.data;
          final hasVideo = video != null && video.key.isNotEmpty;

          return SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: hasVideo
                  ? () => Navigator.pushNamed(
                      context,
                      '/trailer',
                      arguments: video.key,
                    )
                  : null,
              style: FilledButton.styleFrom(
                backgroundColor: AppTheme.indigoBlue,
                foregroundColor: AppTheme.surfaceWhite,
                disabledBackgroundColor: AppTheme.borderColor,
                disabledForegroundColor: AppTheme.textSecondary,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              icon: Icon(
                hasVideo
                    ? Icons.play_circle_fill_rounded
                    : Icons.videocam_off_rounded,
              ),
              label: Text(
                hasVideo ? 'Ver tráiler oficial' : 'Video no disponible',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Tarjeta Bento con la sinopsis completa de la película.
class _Overview extends StatelessWidget {
  final Movie movie;

  const _Overview({required this.movie});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      child: BentoContainer(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Sinopsis',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: AppTheme.inkBlack,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              movie.overview,
              textAlign: TextAlign.justify,
              style: const TextStyle(
                fontSize: 14,
                height: 1.5,
                color: AppTheme.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Listado horizontal del reparto principal respaldado por la caché en FocoProvider.
class _CastingCards extends StatelessWidget {
  final int movieId;

  const _CastingCards({required this.movieId});

  @override
  Widget build(BuildContext context) {
    final focoProvider = Provider.of<FocoProvider>(context, listen: false);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            'Reparto principal',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppTheme.inkBlack,
            ),
          ),
        ),
        const SizedBox(height: 12),
        FutureBuilder<List<Cast>>(
          future: focoProvider.getMovieCast(movieId),
          builder: (_, AsyncSnapshot<List<Cast>> snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const SizedBox(
                height: 196,
                child: Center(
                  child: CircularProgressIndicator(color: AppTheme.indigoBlue),
                ),
              );
            }

            final cast = snapshot.data ?? [];
            if (cast.isEmpty) {
              return const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: BentoContainer(
                  child: Center(
                    child: Text(
                      'No hay información de reparto disponible.',
                      style: TextStyle(color: AppTheme.textSecondary),
                    ),
                  ),
                ),
              );
            }

            return SizedBox(
              height: 204,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: cast.length,
                itemBuilder: (_, int index) => _CastCard(actor: cast[index]),
              ),
            );
          },
        ),
      ],
    );
  }
}

/// Tarjeta individual de un integrante del reparto.
class _CastCard extends StatelessWidget {
  final Cast actor;

  const _CastCard({required this.actor});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 118,
      margin: const EdgeInsets.only(right: 12),
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: AppTheme.surfaceWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.borderColor),
      ),
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              width: double.infinity,
              height: 128,
              child: _buildProfile(actor.fullProfileUrl),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            actor.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppTheme.inkBlack,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            actor.character,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary),
          ),
        ],
      ),
    );
  }

  /// Renderiza la foto del actor o la imagen local de respaldo.
  Widget _buildProfile(String? profileUrl) {
    if (profileUrl == null) {
      return Image.asset('assets/images/no_image.png', fit: BoxFit.cover);
    }

    return FadeInImage(
      placeholder: const AssetImage('assets/images/no_image.png'),
      image: NetworkImage(profileUrl),
      fit: BoxFit.cover,
      imageErrorBuilder: (_, _, _) =>
          Image.asset('assets/images/no_image.png', fit: BoxFit.cover),
    );
  }
}
