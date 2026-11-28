import 'package:cattinder/models/breed.dart';
import 'package:cattinder/services/cat_api_service.dart';
import 'package:flutter/foundation.dart';

class BreedsController extends ChangeNotifier {
  final CatApiService catApiService;

  BreedsController({required this.catApiService});

  final List<Breed> _breeds = [];
  bool _isLoading = false;
  bool _hasLoaded = false;
  bool _isDisposed = false;
  String? _errorMessage;

  List<Breed> get breeds => List.unmodifiable(_breeds);
  bool get isLoading => _isLoading;
  bool get hasLoaded => _hasLoaded;
  String? get errorMessage => _errorMessage;

  Future<void> loadBreeds() async {
    if (_isLoading || _hasLoaded) return;
    await _fetch();
  }

  Future<void> retry() async {
    if (_isLoading) return;
    await _fetch();
  }

  Future<void> _fetch() async {
    _isLoading = true;
    _errorMessage = null;
    _safeNotifyListeners();

    try {
      final fetched = await catApiService.fetchBreeds();
      _breeds
        ..clear()
        ..addAll(fetched);
      _hasLoaded = true;
    } on CatApiException catch (e) {
      _errorMessage = e.message;
    } catch (_) {
      _errorMessage = 'Не удалось загрузить список пород. Попробуйте ещё раз.';
    } finally {
      _isLoading = false;
      _safeNotifyListeners();
    }
  }

  void _safeNotifyListeners() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
