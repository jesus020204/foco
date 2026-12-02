import 'package:card_swiper/card_swiper.dart';
import 'package:flutter/material.dart';

import '../models/models.dart';
import '../themes/app_theme.dart';
import 'rating_badge.dart';

/// Carrusel apilado (SwiperLayout.STACK) para destacar las películas en cartelera.
class FocoCardSwiper extends StatelessWidget {
  final List<Movie> movies;

  const FocoCardSwiper({super.key, required this.movies});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    if (movies.isEmpty) {
      return SizedBox(
        width: double.infinity,
        height: size.height * 0.46,
        child: const Center(
          child: CircularProgressIndicator(color: AppTheme.indigoBlue),
        ),
      );
    }

    return SizedBox(
      width: double.infinity,
      height: size.height * 0.46,
      child: Swiper(
        itemCount: movies.length,
        layout: SwiperLayout.STACK,
        itemWidth: size.width * 0.66,
        itemHeight: size.height * 0.42,
        itemBuilder: (BuildContext context, int index) {
          final movie = movies[index];
          final heroTag = 'swiper-${movie.id}';
          movie.heroId = heroTag;

          return GestureDetector(
            onTap: () =>
                Navigator.pushNamed(context, '/details', arguments: movie),
            child: Hero(
              tag: heroTag,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: AppTheme.borderColor, width: 1.5),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      _buildPoster(movie.fullPosterUrl),
                      // Degradado inferior con alfa hexadecimal para asegurar legibilidad del título.
                      const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            stops: [0.55, 1.0],
                            colors: [Color(0x00141416), Color(0xE6141416)],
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
                        left: 14,
                        right: 14,
                        bottom: 14,
                        child: Material(
                          type: MaterialType.transparency,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                movie.title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.surfaceWhite,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                movie.releaseYear,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: AppTheme.acidLime,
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
          );
        },
      ),
    );
  }

  /// Renderiza el póster remoto con respaldo local en caso de valor nulo o error de red.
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
