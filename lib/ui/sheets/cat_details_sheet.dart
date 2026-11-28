import 'package:cached_network_image/cached_network_image.dart';
import 'package:cattinder/models/cat_image.dart';
import 'package:cattinder/ui/sheets/full_screen_modal_sheet.dart';
import 'package:cattinder/ui/widgets/common/breed_details_section.dart';
import 'package:cattinder/ui/widgets/common/shimmer_skeleton.dart';
import 'package:material_ui/material_ui.dart';

Future<void> showCatDetailsSheet(BuildContext context, CatImage catImage) {
  final breed = catImage.primaryBreed;

  return showFullScreenModalSheet(
    context: context,
    title: breed?.name ?? 'О котике',
    body: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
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
                fadeInDuration: const Duration(milliseconds: 250),
                fadeOutDuration: const Duration(milliseconds: 150),
                placeholder: (context, _) => const CatPhotoShimmer(),
                errorWidget: (context, _, _) => Container(
                  color: const Color(0xFF1C1D21),
                  child: const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.broken_image_outlined,
                          size: 48,
                          color: Colors.white54,
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Не удалось загрузить фото',
                          style: TextStyle(color: Colors.white70),
                        ),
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
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ),
            )
          else
            BreedDetailsSection(breed: breed),
        ],
      ),
    ),
  );
}
