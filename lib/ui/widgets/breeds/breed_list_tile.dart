import 'package:cached_network_image/cached_network_image.dart';
import 'package:cattinder/models/breed.dart';
import 'package:cattinder/ui/widgets/common/pressable_scale.dart';
import 'package:cattinder/ui/widgets/common/shimmer_skeleton.dart';
import 'package:material_ui/material_ui.dart';

class BreedListTile extends StatelessWidget {
  final Breed breed;
  final VoidCallback onTap;

  const BreedListTile({super.key, required this.breed, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final imageUrl = breed.imageUrl;
    final origin = breed.origin;
    final temperament = breed.temperament;

    return PressableScale(
      onTap: onTap,
      pressedScale: 0.965,
      child: Card(
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: SizedBox(
                  width: 64,
                  height: 64,
                  child: imageUrl != null
                      ? CachedNetworkImage(
                          imageUrl: imageUrl,
                          fit: BoxFit.cover,
                          fadeInDuration: const Duration(milliseconds: 200),
                          placeholder: (context, _) => const ShimmerBox(),
                          errorWidget: (context, _, _) =>
                              const _BreedAvatarFallback(),
                        )
                      : const _BreedAvatarFallback(),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      breed.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (origin != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        origin,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ],
                    if (temperament != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        temperament,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.chevron_right_rounded,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BreedAvatarFallback extends StatelessWidget {
  const _BreedAvatarFallback();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      color: scheme.surfaceContainerHighest,
      child: Center(
        child: Icon(
          Icons.pets_rounded,
          color: scheme.onSurfaceVariant,
          size: 28,
        ),
      ),
    );
  }
}
