import 'package:cattinder/models/breed.dart';
import 'package:cattinder/state/breeds_controller.dart';
import 'package:cattinder/ui/sheets/breed_details_sheet.dart';
import 'package:cattinder/ui/widgets/breeds/breed_list_tile.dart';
import 'package:cattinder/ui/widgets/common/error_state_view.dart';
import 'package:cattinder/ui/widgets/common/shimmer_skeleton.dart';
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
                              return BreedListTile(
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
