import 'package:cached_network_image/cached_network_image.dart';
import 'package:cattinder/models/breed.dart';
import 'package:cattinder/models/cat_image.dart';
import 'package:material_ui/material_ui.dart';

class CatDetailsScreen extends StatelessWidget {
  final CatImage catImage;

  const CatDetailsScreen({super.key, required this.catImage});

  @override
  Widget build(BuildContext context) {
    final breed = catImage.primaryBreed;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(breed?.name ?? 'О котике')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: AspectRatio(
                aspectRatio: 4 / 3,
                child: CachedNetworkImage(
                  imageUrl: catImage.url,
                  fit: BoxFit.cover,
                  placeholder: (context, _) => Container(
                    color: theme.colorScheme.surfaceContainerHighest,
                    child: const Center(child: CircularProgressIndicator()),
                  ),
                  errorWidget: (context, _, _) => Container(
                    color: theme.colorScheme.surfaceContainerHighest,
                    child: const Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.broken_image_outlined, size: 48),
                          SizedBox(height: 8),
                          Text('Не удалось загрузить фото'),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            if (breed == null)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    'Информация о породе для этого котика не указана.',
                    style: theme.textTheme.bodyLarge,
                  ),
                ),
              )
            else
              _BreedDetailsSection(breed: breed),
          ],
        ),
      ),
    );
  }
}

class _BreedDetailsSection extends StatelessWidget {
  final Breed breed;

  const _BreedDetailsSection({required this.breed});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final rawMetrics = <(String, int?)>[
      ('Ласковость', breed.affectionLevel),
      ('Энергичность', breed.energyLevel),
      ('Интеллект', breed.intelligence),
      ('Адаптивность', breed.adaptability),
      ('Дружелюбие к детям', breed.childFriendly),
      ('Дружелюбие к собакам', breed.dogFriendly),
      ('Уход за шерстью', breed.grooming),
      ('Общительность', breed.socialNeeds),
      ('Разговорчивость', breed.vocalisation),
    ];
    final metrics = <(String, int)>[
      for (final (label, value) in rawMetrics)
        if (value != null) (label, value),
    ];

    final origin = breed.origin;
    final lifeSpan = breed.lifeSpan;
    final weightMetric = breed.weightMetric;
    final temperament = breed.temperament;
    final description = breed.description;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          breed.name,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            if (origin != null)
              Chip(
                avatar: const Icon(Icons.public, size: 18),
                label: Text(origin),
              ),
            if (lifeSpan != null)
              Chip(
                avatar: const Icon(Icons.favorite_outline, size: 18),
                label: Text('$lifeSpan лет'),
              ),
            if (weightMetric != null)
              Chip(
                avatar: const Icon(Icons.monitor_weight_outlined, size: 18),
                label: Text('$weightMetric кг'),
              ),
            if (breed.hypoallergenic == true)
              const Chip(label: Text('Гипоаллергенная')),
            if (breed.indoor == true) const Chip(label: Text('Домашняя')),
          ],
        ),
        if (temperament != null) ...[
          const SizedBox(height: 16),
          Text(
            'Характер',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Text(temperament, style: theme.textTheme.bodyMedium),
        ],
        if (description != null) ...[
          const SizedBox(height: 16),
          Text(
            'Описание',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Text(description, style: theme.textTheme.bodyLarge),
        ],
        if (metrics.isNotEmpty) ...[
          const SizedBox(height: 20),
          Text(
            'Характеристики',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          ...metrics.map(
            (entry) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _RatingRow(label: entry.$1, value: entry.$2),
            ),
          ),
        ],
      ],
    );
  }
}

class _RatingRow extends StatelessWidget {
  final String label;
  final int value;

  const _RatingRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final clamped = value.clamp(0, 5);
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(child: Text(label, style: theme.textTheme.bodyMedium)),
            Text(
              '$clamped / 5',
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(value: clamped / 5, minHeight: 8),
        ),
      ],
    );
  }
}
