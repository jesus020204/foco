import 'package:flutter/material.dart';

import '../models/models.dart';
import '../themes/app_theme.dart';
import 'rating_badge.dart';

/// Listado horizontal paginado con tarjetas Bento editoriales y scroll infinito.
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
            children: [
              Container(
                width: 4,
                height: 20,
                decoration: BoxDecoration(
                  color: AppTheme.indigoBlue,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  widget.title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.inkBlack,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceWhite,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppTheme.borderColor),
                ),
                child: Text(
                  '${widget.movies.length} títulos',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 166,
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
                    return _BentoSplitMovieCard(
                      movie: movie,
                      heroTag: heroTag,
                      rank: index + 1,
                    );
                  },
                ),
        ),
      ],
    );
  }
}

/// Tarjeta Bento horizontal dividida: póster + ranking a la izquierda, ficha a la derecha.
class _BentoSplitMovieCard extends StatelessWidget {
  final Movie movie;
  final String heroTag;
  final int rank;

  const _BentoSplitMovieCard({
    required this.movie,
    required this.heroTag,
    required this.rank,
  });

  @override
  Widget build(BuildContext context) {
    movie.heroId = heroTag;

    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, '/details', arguments: movie),
      child: Container(
        width: 274,
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppTheme.surfaceWhite,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppTheme.borderColor, width: 1),
        ),
        child: Row(
          children: [
            Hero(
              tag: heroTag,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: SizedBox(
                  width: 96,
                  height: double.infinity,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      _buildPoster(movie.fullPosterUrl),
                      Positioned(
                        top: 6,
                        left: 6,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.inkBlack,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            '#$rank',
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.acidLime,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      RatingBadge(rating: movie.formattedRating),
                      const Spacer(),
                      Text(
                        movie.releaseYear,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    movie.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      height: 1.2,
                      color: AppTheme.inkBlack,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Flexible(
                    child: Text(
                      movie.overview,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11.5,
                        height: 1.3,
                        color: AppTheme.textSecondary,
                      ),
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
