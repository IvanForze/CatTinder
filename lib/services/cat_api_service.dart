import 'package:cattinder/models/breed.dart';
import 'package:cattinder/models/cat_image.dart';
import 'package:dio/dio.dart';

import '../config/api_config.dart';

class CatApiException implements Exception {
  final String message;
  const CatApiException(this.message);

  @override
  String toString() => message;
}

class CatApiService {
  static const String _defaultBaseUrl = 'https://api.thecatapi.com/v1';
  static const String _defaultTheCatApiHost = 'api.thecatapi.com';
  static const String _missingApiKeyMessage =
      'API-ключ не задан. Передайте CAT_API_KEY и попробуйте снова.';
  static const String _invalidApiKeyMessage =
      'Неверный API-ключ или нет доступа к API. Проверьте CAT_API_KEY и попробуйте снова.';

  final Dio _dio;

  CatApiService({Dio? dio}) : _dio = dio ?? _createDefaultDio();

  bool get _isDefaultTheCatApi {
    final uri = Uri.tryParse(_dio.options.baseUrl);
    return uri?.host == _defaultTheCatApiHost;
  }

  static Dio _createDefaultDio() {
    final rawBaseUrl = ApiConfig.baseUrl.trim();
    final effectiveBaseUrl = rawBaseUrl.isEmpty ? _defaultBaseUrl : rawBaseUrl;
    final normalizedBaseUrl = effectiveBaseUrl.replaceFirst(RegExp(r'/+$'), '');

    final options = BaseOptions(
      baseUrl: normalizedBaseUrl,
      connectTimeout: const Duration(seconds: 8),
      receiveTimeout: const Duration(seconds: 8),
      sendTimeout: const Duration(seconds: 8),
      headers: {
        'Accept': 'application/json',
        if (ApiConfig.apiKey.isNotEmpty) 'x-api-key': ApiConfig.apiKey,
      },
    );

    return Dio(options);
  }

  Future<List<CatImage>> fetchRandomCats({int limit = 10}) async {
    try {
      final response = await _dio.get<Object?>(
        '/images/search',
        queryParameters: {'has_breeds': 1, 'limit': limit},
      );

      final data = response.data;
      if (data is! List) {
        throw const CatApiException(
          'Получены некорректные данные от сервера. Попробуйте ещё раз.',
        );
      }
      if (data.isEmpty) {
        throw const CatApiException(
          'Сервер вернул пустой ответ. Попробуйте повторить запрос.',
        );
      }

      final result = <CatImage>[];
      for (final item in data) {
        if (item is Map<String, dynamic>) {
          try {
            result.add(CatImage.fromJson(item));
          } on FormatException {
            continue;
          }
        }
      }

      if (result.isEmpty) {
        throw const CatApiException(
          'Не удалось прочитать данные о котиках. Попробуйте ещё раз.',
        );
      }

      if (_isDefaultTheCatApi &&
          result.every((cat) => cat.primaryBreed == null)) {
        throw CatApiException(
          ApiConfig.apiKey.isEmpty
              ? _missingApiKeyMessage
              : _invalidApiKeyMessage,
        );
      }

      return result;
    } on CatApiException {
      rethrow;
    } on DioException catch (e) {
      throw CatApiException(_mapDioError(e));
    } on FormatException {
      throw const CatApiException(
        'Получены некорректные данные от сервера. Попробуйте ещё раз.',
      );
    } catch (_) {
      throw const CatApiException(
        'Не удалось загрузить котиков. Попробуйте ещё раз.',
      );
    }
  }

  Future<List<Breed>> fetchBreeds() async {
    try {
      final response = await _dio.get<Object?>('/breeds');

      final data = response.data;
      if (data is! List) {
        throw const CatApiException(
          'Получены некорректные данные о породах. Попробуйте ещё раз.',
        );
      }
      if (data.isEmpty) {
        throw const CatApiException(
          'Сервер вернул пустой список пород. Попробуйте повторить запрос.',
        );
      }

      final result = <Breed>[];
      for (final item in data) {
        if (item is Map<String, dynamic>) {
          try {
            result.add(Breed.fromJson(item));
          } on FormatException {
            continue;
          }
        }
      }

      if (result.isEmpty) {
        throw const CatApiException(
          'Не удалось прочитать список пород. Попробуйте ещё раз.',
        );
      }

      return result;
    } on CatApiException {
      rethrow;
    } on DioException catch (e) {
      throw CatApiException(_mapDioError(e));
    } on FormatException {
      throw const CatApiException(
        'Получены некорректные данные о породах. Попробуйте ещё раз.',
      );
    } catch (_) {
      throw const CatApiException(
        'Не удалось загрузить список пород. Попробуйте ещё раз.',
      );
    }
  }

  String _mapDioError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return 'Сервер отвечает слишком долго. Проверьте соединение и попробуйте снова.';
      case DioExceptionType.connectionError:
        return 'Нет подключения к интернету. Проверьте сеть и попробуйте снова.';
      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode;
        if (statusCode == 401 || statusCode == 403) {
          return ApiConfig.apiKey.isEmpty
              ? _missingApiKeyMessage
              : _invalidApiKeyMessage;
        }
        if (statusCode == 429) {
          return 'Слишком много запросов к серверу. Подождите немного и попробуйте снова.';
        }
        if (statusCode != null && statusCode >= 500) {
          return 'Сервер временно недоступен ($statusCode). Попробуйте чуть позже.';
        }
        return 'Ошибка сервера${statusCode != null ? ' ($statusCode)' : ''}. Попробуйте ещё раз.';
      case DioExceptionType.cancel:
        return 'Запрос был отменён. Попробуйте ещё раз.';
      case DioExceptionType.badCertificate:
        return 'Не удалось установить защищённое соединение с сервером.';
      case DioExceptionType.unknown:
        return 'Не удалось связаться с сервером. Проверьте подключение к сети.';
    }
  }
}
