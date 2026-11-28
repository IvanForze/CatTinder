import 'package:cached_network_image/cached_network_image.dart';
import 'package:cattinder/models/breed.dart';
import 'package:cattinder/state/breeds_controller.dart';
import 'package:cattinder/ui/breed_details_sheet.dart';
import 'package:cattinder/ui/widgets/error_state_view.dart';
import 'package:cattinder/ui/widgets/shimmer_skeleton.dart';
import 'package:material_ui/material_ui.dart';

class BreedsScreen extends StatefulWidget {
  final BreedsController breedsController;

  const BreedsScreen({super.key, required this.breedsController});

  @override
  State<BreedsScreen> createState() => _BreedsScreenState();
}

class _BreedsScreenState extends State<BreedsScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openBreedDetails(Breed breed) {
    showBreedDetailsSheet(context, breed);
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.breedsController;

    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        bottom: false,
        child: ListenableBuilder(
          listenable: controller,
          builder: (context, _) {
            final breeds = controller.breeds;
            final errorMessage = controller.errorMessage;

            if (controller.isLoading && breeds.isEmpty) {
              return const BreedsListSkeleton();
            }

            if (errorMessage != null && breeds.isEmpty) {
              return ErrorStateView(
                message: errorMessage,
                onRetry: controller.retry,
              );
            }

            if (breeds.isEmpty) {
              return ErrorStateView(
                message: 'Список пород пуст. Попробуйте загрузить снова.',
                onRetry: controller.retry,
              );
            }

            final normalizedQuery = _query.trim().toLowerCase();
            final filteredBreeds = normalizedQuery.isEmpty
                ? breeds
                : breeds.where((breed) {
                    final nameMatch = breed.name.toLowerCase().contains(
                      normalizedQuery,
                    );
                    final originMatch =
                        breed.origin?.toLowerCase().contains(normalizedQuery) ??
                        false;
                    return nameMatch || originMatch;
                  }).toList();

            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (value) {
                      setState(() {
                        _query = value;
                      });
                    },
                    decoration: InputDecoration(
                      hintText: 'Поиск по породе или стране...',
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: _query.isNotEmpty
                          ? IconButton(
                              tooltip: 'Очистить',
                              icon: const Icon(Icons.close_rounded),
                              onPressed: () {
                                _searchController.clear();
                                setState(() {
                                  _query = '';
                                });
                              },
                            )
                          : null,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      isDense: true,
                    ),
                  ),
                ),
                Expanded(
                  child: filteredBreeds.isEmpty
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Text(
                              'По запросу «$_query» породы не найдены.',
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.bodyLarge,
                            ),
                          ),
                        )
                      : RefreshIndicator(
                          onRefresh: controller.retry,
                          child: ListView.separated(
                            keyboardDismissBehavior:
                                ScrollViewKeyboardDismissBehavior.onDrag,
                            padding: EdgeInsets.fromLTRB(
                              16,
                              4,
                              16,
                              16 + MediaQuery.viewInsetsOf(context).bottom,
                            ),
                            itemCount: filteredBreeds.length,
                            separatorBuilder: (context, _) =>
                                const SizedBox(height: 10),
                            itemBuilder: (context, index) {
                              final breed = filteredBreeds[index];
                              return _BreedListTile(
                                breed: breed,
                                onTap: () => _openBreedDetails(breed),
                              );
                            },
                          ),
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _BreedListTile extends StatefulWidget {
  final Breed breed;
  final VoidCallback onTap;

  const _BreedListTile({required this.breed, required this.onTap});

  @override
  State<_BreedListTile> createState() => _BreedListTileState();
}

class _BreedListTileState extends State<_BreedListTile> {
  bool _isPressed = false;

  void _setPressed(bool value) {
    if (_isPressed == value) return;
    setState(() {
      _isPressed = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final breed = widget.breed;
    final imageUrl = breed.imageUrl;
    final origin = breed.origin;
    final temperament = breed.temperament;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => _setPressed(true),
      onTapUp: (_) => _setPressed(false),
      onTapCancel: () => _setPressed(false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _isPressed ? 0.965 : 1.0,
        duration: const Duration(milliseconds: 110),
        curve: Curves.easeOut,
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
