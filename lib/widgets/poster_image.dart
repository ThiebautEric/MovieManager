import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

import '../core/utils/app_cache_manager.dart';
import '../tmdb/tmdb_client.dart';

/// Affiche une image TMDB avec cache et fallback si l'image est absente.
///
/// Web : [Image.network] — le navigateur gère son propre cache HTTP, ce qui
/// est plus fiable que flutter_cache_manager sur IndexedDB.
///
/// Mobile : [CachedNetworkImage] avec [AppCacheManager] (5 000 entrées disque)
/// et [memCacheWidth] réduit à la taille physique d'affichage pour limiter la
/// pression mémoire sur les grilles denses.
class PosterImage extends StatelessWidget {
  const PosterImage({
    super.key,
    required this.posterPath,
    this.size = 'w342',
    this.fit = BoxFit.cover,
  });

  final String? posterPath;
  final String size;
  final BoxFit fit;

  // Tailles d'affiche TMDB : [size] reste le maximum, on descend au plus petit
  // palier qui couvre la largeur physique réelle.
  static const _posterWidths = [185, 342, 500, 780];

  @override
  Widget build(BuildContext context) {
    final bg = Theme.of(context).colorScheme.surfaceContainerHighest;
    if (posterPath == null || posterPath!.isEmpty) {
      return Container(
        color: bg,
        child: const Center(child: Icon(Icons.movie, size: 40)),
      );
    }

    final requestedWidth = int.tryParse(size.replaceFirst('w', ''));

    /// URL et largeur de décodage adaptées à la place disponible.
    (String, int?) resolve(BuildContext context, BoxConstraints constraints) {
      if (requestedWidth == null || constraints.maxWidth.isInfinite) {
        return (TmdbClient.imageUrl(posterPath, size: size)!, null);
      }
      final dpr = MediaQuery.devicePixelRatioOf(context);
      final physical = (constraints.maxWidth * dpr).round();
      var width = requestedWidth;
      if (_posterWidths.contains(requestedWidth)) {
        width = _posterWidths.firstWhere(
            (w) => w >= physical && w <= requestedWidth,
            orElse: () => requestedWidth);
      }
      final url = TmdbClient.imageUrl(posterPath, size: 'w$width')!;
      return (url, physical > 0 && physical < width ? physical : null);
    }

    if (kIsWeb) {
      // Le navigateur gère le cache HTTP ; on borne juste la taille de décodage
      // mémoire à la taille physique d'affichage (grilles d'affiches denses).
      return LayoutBuilder(
        builder: (context, constraints) {
          final (url, cacheWidth) = resolve(context, constraints);
          return Image.network(
            url,
            fit: fit,
            cacheWidth: cacheWidth,
            loadingBuilder: (_, child, progress) =>
                progress == null ? child : Container(color: bg),
            errorBuilder: (_, _, _) => Container(
              color: bg,
              child: const Center(child: Icon(Icons.broken_image, size: 40)),
            ),
          );
        },
      );
    }

    // Mobile : cache disque étendu + optimisation mémoire via memCacheWidth.
    return LayoutBuilder(
      builder: (context, constraints) {
        final (url, memWidth) = resolve(context, constraints);
        return CachedNetworkImage(
          imageUrl: url,
          fit: fit,
          memCacheWidth: memWidth,
          cacheManager: AppCacheManager.instance,
          placeholder: (_, _) => Container(color: bg),
          errorWidget: (_, _, _) => Container(
            color: bg,
            child: const Center(child: Icon(Icons.broken_image, size: 40)),
          ),
        );
      },
    );
  }
}
