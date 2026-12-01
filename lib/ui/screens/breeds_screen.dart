import 'package:cattinder/models/breed.dart';
import 'package:cattinder/state/breeds_controller.dart';
import 'package:cattinder/ui/sheets/breed_details_sheet.dart';
import 'package:cattinder/ui/widgets/breeds/breed_list_tile.dart';
import 'package:cattinder/ui/widgets/breeds/breeds_search_bar.dart';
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

  Future<void> _handleRefresh() async {
    final controller = widget.breedsController;
    await controller.retry();
    if (!mounted) return;

    final errorMessage = controller.errorMessage;
    if (errorMessage != null && controller.breeds.isNotEmpty) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(errorMessage),
            behavior: SnackBarBehavior.floating,
            backgroundColor: const Color(0xFF232329),
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.breedsController;

    return Scaffold(
      backgroundColor: Colors.black,
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        bottom: false,
        child: ListenableBuilder(
          listenable: controller,
          builder: (context, _) {
            final breeds = controller.breeds;
            final errorMessage = controller.errorMessage;

            if ((controller.isLoading ||
                    (!controller.hasLoaded && errorMessage == null)) &&
                breeds.isEmpty) {
              return _buildRoundedSurface(child: const BreedsListSkeleton());
            }

            if (errorMessage != null && breeds.isEmpty) {
              return _buildRoundedSurface(
                child: ErrorStateView(
                  message: errorMessage,
                  onRetry: controller.retry,
                ),
              );
            }

            if (breeds.isEmpty) {
              return _buildRoundedSurface(
                child: ErrorStateView(
                  message: 'Список пород пуст. Попробуйте загрузить снова.',
                  onRetry: controller.retry,
                ),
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
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                  child: BreedsSearchBar(
                    controller: _searchController,
                    query: _query,
                    onChanged: (value) {
                      setState(() {
                        _query = value;
                      });
                    },
                    onClear: () {
                      _searchController.clear();
                      setState(() {
                        _query = '';
                      });
                    },
                  ),
                ),
                Expanded(
                  child: _buildRoundedSurface(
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
                            onRefresh: _handleRefresh,
                            child: ListView.separated(
                              keyboardDismissBehavior:
                                  ScrollViewKeyboardDismissBehavior.onDrag,
                              padding: EdgeInsets.fromLTRB(
                                16,
                                16,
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
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildRoundedSurface({required Widget child}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(32),
      child: ColoredBox(color: const Color(0xFF111114), child: child),
    );
  }
}
