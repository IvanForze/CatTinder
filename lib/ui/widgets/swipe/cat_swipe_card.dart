import 'package:cached_network_image/cached_network_image.dart';
import 'package:cattinder/models/cat_image.dart';
import 'package:cattinder/ui/widgets/common/shimmer_skeleton.dart';
import 'package:cattinder/ui/widgets/swipe/swipe_icon_overlay.dart';
import 'package:material_ui/material_ui.dart';

class CatSwipeCard extends StatelessWidget {
  final CatImage catImage;
  final int horizontalThresholdPercentage;
  final bool isCurrentCard;
  final VoidCallback onTap;

  const CatSwipeCard({
    super.key,
    required this.catImage,
    required this.horizontalThresholdPercentage,
    required this.isCurrentCard,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final breed = catImage.primaryBreed;
    final breedName = breed?.name ?? 'Порода не указана';
    final origin = breed?.origin;
    final lifeSpan = breed?.lifeSpan;
    final temperament = breed?.temperament;

    final likeProgress = (horizontalThresholdPercentage / 100).clamp(0.0, 1.0);
    final nopeProgress = (-horizontalThresholdPercentage / 100).clamp(0.0, 1.0);

    final cardContent = GestureDetector(
      key: isCurrentCard ? const Key('cat_card') : null,
      onTap: onTap,
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(32)),
        child: ColoredBox(
          color: const Color(0xFF1A1A1F),
          child: Stack(
            fit: StackFit.expand,
            children: [
              CachedNetworkImage(
                imageUrl: catImage.url,
                fit: BoxFit.cover,
                fadeInDuration: const Duration(milliseconds: 250),
                fadeOutDuration: const Duration(milliseconds: 150),
                placeholder: (context, _) => const CatPhotoShimmer(),
                errorWidget: (context, _, _) => Container(
                  color: const Color(0xFF1C1D21),
                  padding: const EdgeInsets.all(24),
                  child: const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.broken_image_outlined,
                        size: 56,
                        color: Colors.white54,
                      ),
                      SizedBox(height: 12),
                      Text(
                        'Не удалось загрузить фото котика',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.white70),
                      ),
                    ],
                  ),
                ),
              ),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.transparent,
                      Color(0x99000000),
                      Color(0xE6000000),
                    ],
                    stops: [0.0, 0.48, 0.76, 1.0],
                  ),
                ),
              ),
              if (likeProgress > 0.03)
                SwipeIconOverlay(
                  progress: likeProgress,
                  icon: Icons.favorite_rounded,
                  backgroundColor: const Color(0xFFFF4D67),
                  iconColor: Colors.white,
                ),
              if (nopeProgress > 0.03)
                SwipeIconOverlay(
                  progress: nopeProgress,
                  icon: Icons.close_rounded,
                  backgroundColor: Colors.white,
                  iconColor: Colors.black,
                ),
              Positioned(
                left: 20,
                right: 20,
                bottom: 102,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Semantics(
                            identifier: isCurrentCard ? 'cat_breed_name' : null,
                            child: Text(
                              breedName,
                              key: isCurrentCard
                                  ? const Key('cat_breed_name')
                                  : null,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 28,
                                fontWeight: FontWeight.w700,
                                height: 1.15,
                              ),
                            ),
                          ),
                          if (origin != null || lifeSpan != null) ...[
                            const SizedBox(height: 6),
                            Wrap(
                              spacing: 12,
                              runSpacing: 4,
                              children: [
                                if (origin != null)
                                  _CardMetaItem(
                                    icon: Icons.public_rounded,
                                    text: origin,
                                  ),
                                if (lifeSpan != null)
                                  _CardMetaItem(
                                    icon: Icons.favorite_border_rounded,
                                    text: '$lifeSpan лет',
                                  ),
                              ],
                            ),
                          ],
                          if (temperament != null) ...[
                            const SizedBox(height: 4),
                            Text(
                              temperament,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.78),
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: 0.16),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.25),
                        ),
                      ),
                      child: const Icon(
                        Icons.arrow_upward_rounded,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (!isCurrentCard) {
      return cardContent;
    }

    return Semantics(
      identifier: 'cat_card',
      container: true,
      child: cardContent,
    );
  }
}

class _CardMetaItem extends StatelessWidget {
  final IconData icon;
  final String text;

  const _CardMetaItem({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: Colors.white70),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Colors.white70, fontSize: 13),
          ),
        ),
      ],
    );
  }
}
