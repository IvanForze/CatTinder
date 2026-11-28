import 'breed.dart';

class CatImage {
  final String id;
  final String url;
  final int? width;
  final int? height;
  final List<Breed> breeds;

  const CatImage({
    required this.id,
    required this.url,
    this.width,
    this.height,
    this.breeds = const [],
  });

  Breed? get primaryBreed => breeds.isNotEmpty ? breeds.first : null;

  factory CatImage.fromJson(Map<String, dynamic> json) {
    final rawId = json['id'];
    final rawUrl = json['url'];

    final id = rawId?.toString().trim() ?? '';
    final url = rawUrl is String ? rawUrl.trim() : '';

    if (id.isEmpty) {
      throw const FormatException('Missing required field "id"');
    }
    if (url.isEmpty) {
      throw const FormatException('Missing required field "url"');
    }

    final parsedBreeds = <Breed>[];
    final rawBreeds = json['breeds'];
    if (rawBreeds is List) {
      for (final item in rawBreeds) {
        if (item is Map<String, dynamic>) {
          try {
            parsedBreeds.add(Breed.fromJson(item));
          } on FormatException {
            continue;
          }
        }
      }
    }

    return CatImage(
      id: id,
      url: url,
      width: _readInt(json['width']),
      height: _readInt(json['height']),
      breeds: List.unmodifiable(parsedBreeds),
    );
  }
}

int? _readInt(Object? value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value);
  return null;
}
