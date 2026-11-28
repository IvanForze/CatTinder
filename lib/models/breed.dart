class BreedImage {
  final String id;
  final String url;
  final int? width;
  final int? height;

  const BreedImage({
    required this.id,
    required this.url,
    this.width,
    this.height,
  });

  factory BreedImage.fromJson(Map<String, dynamic> json) {
    final id = _readRequiredString(json, 'id');
    final url = _readRequiredString(json, 'url');

    return BreedImage(
      id: id,
      url: url,
      width: _readInt(json['width']),
      height: _readInt(json['height']),
    );
  }
}

class Breed {
  final String id;
  final String name;
  final String? description;
  final String? temperament;
  final String? origin;
  final String? countryCode;
  final String? lifeSpan;
  final String? altNames;
  final String? weightMetric;
  final String? wikipediaUrl;
  final String? referenceImageId;
  final BreedImage? image;

  final int? adaptability;
  final int? affectionLevel;
  final int? childFriendly;
  final int? catFriendly;
  final int? dogFriendly;
  final int? energyLevel;
  final int? grooming;
  final int? healthIssues;
  final int? intelligence;
  final int? sheddingLevel;
  final int? socialNeeds;
  final int? strangerFriendly;
  final int? vocalisation;

  final bool? indoor;
  final bool? lap;
  final bool? hypoallergenic;
  final bool? hairless;
  final bool? rare;

  const Breed({
    required this.id,
    required this.name,
    this.description,
    this.temperament,
    this.origin,
    this.countryCode,
    this.lifeSpan,
    this.altNames,
    this.weightMetric,
    this.wikipediaUrl,
    this.referenceImageId,
    this.image,
    this.adaptability,
    this.affectionLevel,
    this.childFriendly,
    this.catFriendly,
    this.dogFriendly,
    this.energyLevel,
    this.grooming,
    this.healthIssues,
    this.intelligence,
    this.sheddingLevel,
    this.socialNeeds,
    this.strangerFriendly,
    this.vocalisation,
    this.indoor,
    this.lap,
    this.hypoallergenic,
    this.hairless,
    this.rare,
  });

  String? get imageUrl => image?.url;

  factory Breed.fromJson(Map<String, dynamic> json) {
    final id = _readRequiredString(json, 'id');
    final name = _readRequiredString(json, 'name');

    final expansions = json['expansions'];
    final rawCatExpansion = expansions is Map<String, dynamic>
        ? expansions['cat']
        : null;
    final catExpansion = rawCatExpansion is Map<String, dynamic>
        ? rawCatExpansion
        : null;

    Object? readCatField(String key) => json[key] ?? catExpansion?[key];

    BreedImage? parsedImage;
    final rawImage = json['image'];
    if (rawImage is Map<String, dynamic>) {
      final rawUrl = rawImage['url'];
      final rawId = rawImage['id'];
      if (rawUrl is String &&
          rawUrl.trim().isNotEmpty &&
          rawId != null &&
          rawId.toString().trim().isNotEmpty) {
        parsedImage = BreedImage.fromJson(rawImage);
      }
    }

    String? weightMetric;
    final rawWeight = json['weight'];
    if (rawWeight is Map<String, dynamic>) {
      weightMetric = _readOptionalString(rawWeight['metric']);
    }

    return Breed(
      id: id,
      name: name,
      description: _readOptionalString(json['description']),
      temperament: _readOptionalString(json['temperament']),
      origin: _readOptionalString(json['origin']),
      countryCode: _readOptionalString(json['country_code']),
      lifeSpan: _readOptionalString(json['life_span']),
      altNames: _readOptionalString(json['alt_names']),
      weightMetric: weightMetric,
      wikipediaUrl: _readOptionalString(json['wikipedia_url']),
      referenceImageId: _readOptionalString(json['reference_image_id']),
      image: parsedImage,
      adaptability: _readInt(readCatField('adaptability')),
      affectionLevel: _readInt(readCatField('affection_level')),
      childFriendly: _readInt(readCatField('child_friendly')),
      catFriendly: _readInt(readCatField('cat_friendly')),
      dogFriendly: _readInt(readCatField('dog_friendly')),
      energyLevel: _readInt(readCatField('energy_level')),
      grooming: _readInt(readCatField('grooming')),
      healthIssues: _readInt(readCatField('health_issues')),
      intelligence: _readInt(readCatField('intelligence')),
      sheddingLevel: _readInt(readCatField('shedding_level')),
      socialNeeds: _readInt(readCatField('social_needs')),
      strangerFriendly: _readInt(readCatField('stranger_friendly')),
      vocalisation: _readInt(readCatField('vocalisation')),
      indoor: _readBool(readCatField('indoor')),
      lap: _readBool(readCatField('lap')),
      hypoallergenic: _readBool(readCatField('hypoallergenic')),
      hairless: _readBool(readCatField('hairless')),
      rare: _readBool(readCatField('rare')),
    );
  }
}

String _readRequiredString(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value == null) {
    throw FormatException('Missing required field "$key"');
  }
  final text = value.toString().trim();
  if (text.isEmpty) {
    throw FormatException('Empty required field "$key"');
  }
  return text;
}

String? _readOptionalString(Object? value) {
  if (value is! String) return null;
  final trimmed = value.trim();
  return trimmed.isEmpty ? null : trimmed;
}

int? _readInt(Object? value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value);
  return null;
}

bool? _readBool(Object? value) {
  if (value is bool) return value;
  if (value is num) return value != 0;
  if (value is String) {
    final normalized = value.trim().toLowerCase();
    if (normalized == 'true' || normalized == '1') return true;
    if (normalized == 'false' || normalized == '0') return false;
  }
  return null;
}
