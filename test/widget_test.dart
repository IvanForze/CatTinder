import 'package:cattinder/models/breed.dart';
import 'package:cattinder/models/cat_image.dart';
import 'package:cattinder/services/cat_api_service.dart';
import 'package:cattinder/state/breeds_controller.dart';
import 'package:cattinder/state/swipe_controller.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeCatApiService extends CatApiService {
  List<CatImage> nextBatch;
  List<Breed> nextBreeds;
  CatApiException? errorToThrow;

  _FakeCatApiService({this.nextBatch = const [], this.nextBreeds = const []});

  @override
  Future<List<CatImage>> fetchRandomCats({int limit = 10}) async {
    final error = errorToThrow;
    if (error != null) {
      throw error;
    }
    return nextBatch;
  }

  @override
  Future<List<Breed>> fetchBreeds() async {
    final error = errorToThrow;
    if (error != null) {
      throw error;
    }
    return nextBreeds;
  }
}

CatImage _sampleCat(String id, {String? breedName}) {
  return CatImage(
    id: id,
    url: 'https://example.com/$id.jpg',
    breeds: breedName != null
        ? [Breed(id: 'b_$id', name: breedName)]
        : const [],
  );
}

void main() {
  test(
    'SwipeController increments likes once per card and guards duplicates',
    () async {
      final service = _FakeCatApiService(
        nextBatch: [
          _sampleCat('1', breedName: 'Abyssinian'),
          _sampleCat('2', breedName: 'Bengal'),
        ],
      );
      final controller = SwipeController(catApiService: service);

      await controller.loadInitial();
      expect(controller.currentCatImage?.id, '1');
      expect(controller.likeCount, 0);

      expect(controller.handleSwipe(index: 0, isLike: true), isTrue);
      expect(controller.likeCount, 1);
      expect(controller.currentCatImage?.id, '2');

      expect(controller.handleSwipe(index: 0, isLike: true), isFalse);
      expect(controller.likeCount, 1);

      controller.dispose();
    },
  );

  test(
    'SwipeController keeps likeCount on error and recovers on retry',
    () async {
      final service = _FakeCatApiService(
        nextBatch: [_sampleCat('1', breedName: 'Siamese')],
      );
      final controller = SwipeController(catApiService: service);

      await controller.loadInitial();
      service.errorToThrow = const CatApiException('Нет сети');

      expect(controller.handleSwipe(index: 0, isLike: true), isTrue);
      await Future<void>.delayed(Duration.zero);

      expect(controller.likeCount, 1);
      expect(controller.errorMessage, 'Нет сети');
      expect(controller.hasCurrentCat, isFalse);

      service.errorToThrow = null;
      service.nextBatch = [_sampleCat('2', breedName: 'Persian')];
      await controller.retry();

      expect(controller.likeCount, 1);
      expect(controller.errorMessage, isNull);
      expect(controller.currentCatImage?.id, '2');

      controller.dispose();
    },
  );

  test(
    'BreedsController loads breeds, handles errors, and preserves data',
    () async {
      final service = _FakeCatApiService(
        nextBreeds: const [
          Breed(id: 'abys', name: 'Abyssinian', origin: 'Egypt'),
          Breed(id: 'beng', name: 'Bengal', origin: 'United States'),
        ],
      );
      final controller = BreedsController(catApiService: service);

      service.errorToThrow = const CatApiException('Ошибка доступа');
      await controller.loadBreeds();
      expect(controller.breeds, isEmpty);
      expect(controller.errorMessage, 'Ошибка доступа');

      service.errorToThrow = null;
      await controller.retry();
      expect(controller.breeds.length, 2);
      expect(controller.errorMessage, isNull);

      // If a later refresh fails, previously loaded breeds remain available.
      service.errorToThrow = const CatApiException('Нет сети');
      await controller.retry();
      expect(controller.breeds.length, 2);

      controller.dispose();
    },
  );
}
