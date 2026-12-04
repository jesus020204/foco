import 'package:card_swiper/card_swiper.dart';
import 'package:flutter/material.dart';

import '../models/models.dart';
import '../themes/app_theme.dart';
import 'rating_badge.dart';

/// Carrusel panorámico cinemático con autoplay y paginación para estrenos.
class FocoCardSwiper extends StatelessWidget {
  final List<Movie> movies;

  const FocoCardSwiper({super.key, required this.movies});

  @override
  Widget build(BuildContext context) {
    if (movies.isEmpty) {
      return const SizedBox(
        width: double.infinity,
        height: 245,
        child: Center(
          child: CircularProgressIndicator(color: AppTheme.indigoBlue),
        ),
      );
    }

    return SizedBox(
      width: double.infinity,
      height: 245,
      child: Swiper(
        itemCount: movies.length,
        viewportFraction: 0.88,
        scale: 0.92,
        autoplay: true,
        autoplayDelay: 4500,
        pagination: const SwiperPagination(
          margin: EdgeInsets.only(bottom: 2),
          builder: DotSwiperPaginationBuilder(
            color: AppTheme.borderColor,
            activeColor: AppTheme.indigoBlue,
            size: 6,
            activeSize: 8,
            space: 4,
          ),
        ),
        itemBuilder: (BuildContext context, int index) {
          final movie = movies[index];
          final heroTag = 'swiper-${movie.id}';
          movie.heroId = heroTag;

          return Padding(
            padding: const EdgeInsets.only(bottom: 24),
            child: GestureDetector(
              onTap: () =>
                  Navigator.pushNamed(context, '/details', arguments: movie),
              child: Hero(
                tag: heroTag,
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: AppTheme.borderColor, width: 1.5),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x14141416),
                        blurRadius: 14,
                        offset: Offset(0, 6),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(22),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        _buildImage(
                          movie.fullBackdropUrl ?? movie.fullPosterUrl,
                        ),
                        const DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              stops: [0.35, 1.0],
                              colors: [Color(0x00141416), Color(0xEC141416)],
                            ),
                          ),
                        ),
                        Positioned(
                          top: 12,
                          left: 12,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.indigoBlue,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Text(
                              'ESTRENO',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.8,
                                color: AppTheme.surfaceWhite,
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          top: 12,
                          right: 12,
                          child: RatingBadge(
                            rating: movie.formattedRating,
                            showSource: true,
                          ),
                        ),
                        Positioned(
                          left: 16,
                          right: 16,
                          bottom: 14,
                          child: Material(
                            type: MaterialType.transparency,
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        movie.title,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.w700,
                                          color: AppTheme.surfaceWhite,
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        '${movie.releaseYear}  •  Ver ficha y tráiler',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w500,
                                          color: AppTheme.acidLime,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  width: 34,
                                  height: 34,
                                  decoration: const BoxDecoration(
                                    color: AppTheme.surfaceWhite,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.play_arrow_rounded,
                                    size: 20,
                                    color: AppTheme.inkBlack,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildImage(String? imageUrl) {
    if (imageUrl == null) {
      return Image.asset('assets/images/no_image.png', fit: BoxFit.cover);
    }

    return FadeInImage(
      placeholder: const AssetImage('assets/images/no_image.png'),
      image: NetworkImage(imageUrl),
      fit: BoxFit.cover,
      imageErrorBuilder: (_, _, _) =>
          Image.asset('assets/images/no_image.png', fit: BoxFit.cover),
    );
  }
}
