import 'package:flutter/material.dart';

import '../models/models.dart';
import '../themes/app_theme.dart';
import 'rating_badge.dart';

/// Listado horizontal paginado con carga infinita mediante ScrollController.
class FocoMovieSlider extends StatefulWidget {
  final List<Movie> movies;
  final String title;
  final String heroPrefix;
  final VoidCallback onNextPage;

  const FocoMovieSlider({
    super.key,
    required this.movies,
    required this.title,
    required this.heroPrefix,
    required this.onNextPage,
  });

  @override
  State<FocoMovieSlider> createState() => _FocoMovieSliderState();
}

class _FocoMovieSliderState extends State<FocoMovieSlider> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    // Solicita la siguiente página antes de alcanzar el final exacto del scroll.
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 350) {
        widget.onNextPage();
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                widget.title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.inkBlack,
                ),
              ),
              const Icon(
                Icons.arrow_forward_rounded,
                size: 18,
                color: AppTheme.indigoBlue,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 272,
          child: widget.movies.isEmpty
              ? const Center(
                  child: CircularProgressIndicator(color: AppTheme.indigoBlue),
                )
              : ListView.builder(
                  controller: _scrollController,
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: widget.movies.length,
                  itemBuilder: (_, int index) {
                    final movie = widget.movies[index];
                    // Incluye prefijo e índice para evitar colisiones de Hero entre secciones.
                    final heroTag = '${widget.heroPrefix}-${movie.id}-$index';
                    return _MoviePosterCard(movie: movie, heroTag: heroTag);
                  },
                ),
        ),
      ],
    );
  }
}

/// Tarjeta individual en formato Bento para los listados horizontales.
class _MoviePosterCard extends StatelessWidget {
  final Movie movie;
  final String heroTag;

  const _MoviePosterCard({required this.movie, required this.heroTag});

  @override
  Widget build(BuildContext context) {
    movie.heroId = heroTag;

    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, '/details', arguments: movie),
      child: Container(
        width: 142,
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: AppTheme.surfaceWhite,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppTheme.borderColor, width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Hero(
              tag: heroTag,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(13),
                child: SizedBox(
                  width: double.infinity,
                  height: 184,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      _buildPoster(movie.fullPosterUrl),
                      Positioned(
                        top: 8,
                        right: 8,
                        child: RatingBadge(rating: movie.formattedRating),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                movie.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  height: 1.2,
                  color: AppTheme.inkBlack,
                ),
              ),
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
              child: Text(
                movie.releaseYear,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.textSecondary,
                ),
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
