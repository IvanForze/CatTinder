import 'package:cattinder/models/cat_image.dart';
import 'package:cattinder/services/cat_api_service.dart';
import 'package:flutter/foundation.dart';

class SwipeController extends ChangeNotifier {
  static const int _batchSize = 3;
  static const int _prefetchThreshold = 2;

  final CatApiService catApiService;

  SwipeController({required this.catApiService});

  final List<CatImage> _cats = [];
  int _currentIndex = 0;
  int _deckEpoch = 0;
  int _likeCount = 0;
  int _dislikeCount = 0;

  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _hasRequestedInitial = false;
  bool _isDisposed = false;
  String? _errorMessage;

  List<CatImage> get cats => List.unmodifiable(_cats);
  int get currentIndex => _currentIndex;
  int get deckEpoch => _deckEpoch;
  int get likeCount => _likeCount;
  int get dislikeCount => _dislikeCount;
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  bool get hasRequestedInitial => _hasRequestedInitial;
  String? get errorMessage => _errorMessage;

  bool get hasCurrentCat => _currentIndex < _cats.length;
  CatImage? get currentCatImage => hasCurrentCat ? _cats[_currentIndex] : null;

  Future<void> loadInitial() async {
    if (_isLoading || hasCurrentCat) return;
    await _loadFreshDeck();
  }

  Future<void> retry() async {
    if (_isLoading) return;
    await _loadFreshDeck();
  }

  bool handleSwipe({required int index, required bool isLike}) {
    if (index != _currentIndex || !hasCurrentCat) {
      return false;
    }

    if (isLike) {
      _likeCount++;
    } else {
      _dislikeCount++;
    }

    _currentIndex++;
    _errorMessage = null;

    final remaining = _cats.length - _currentIndex;
    if (remaining == 0) {
      _safeNotifyListeners();
      _loadFreshDeck();
      return true;
    }

    _safeNotifyListeners();

    if (remaining <= _prefetchThreshold) {
      _prefetchMore();
    }

    return true;
  }

  Future<void> _loadFreshDeck() async {
    if (_isLoading) return;

    _hasRequestedInitial = true;
    _isLoading = true;
    _errorMessage = null;
    _safeNotifyListeners();

    try {
      final fetched = await catApiService.fetchRandomCats(limit: _batchSize);
      if (_isDisposed) return;
      _cats
        ..clear()
        ..addAll(fetched);
      _currentIndex = 0;
      _deckEpoch++;
    } on CatApiException catch (e) {
      _errorMessage = e.message;
    } catch (_) {
      _errorMessage = 'Не удалось загрузить котиков. Попробуйте ещё раз.';
    } finally {
      _isLoading = false;
      _safeNotifyListeners();
    }
  }

  Future<void> _prefetchMore() async {
    if (_isLoadingMore || _isLoading) return;

    final epochAtStart = _deckEpoch;
    _isLoadingMore = true;
    try {
      final fetched = await catApiService.fetchRandomCats(limit: _batchSize);
      if (_isDisposed || epochAtStart != _deckEpoch) return;

      if (hasCurrentCat) {
        _cats.addAll(fetched);
        _safeNotifyListeners();
      }
    } on Object {
      return;
    } finally {
      _isLoadingMore = false;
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
