class Province {
  int? id;
  final String jihat;
  final int regionId;
  final String nomFr;
  final String nomAr;
  String? image;
  String? wikipediaUrl;

  Province({
    this.id,
    required this.jihat,
    required this.regionId,
    required this.nomFr,
    required this.nomAr,
    this.image,
    this.wikipediaUrl,
  });

  factory Province.fromMap(Map<String, dynamic> map) {
    return Province(
      id: map['id'] as int,
      jihat: (map['jihat'] ?? '').toString(), // si null → chaîne vide
      regionId: map['region_id'] as int,
      nomFr: (map['nomFr'] ?? '').toString(),
      nomAr: (map['nomAr'] ?? '').toString(),
      image: (map['image'] ?? '').toString(),
      wikipediaUrl: (map['wikipedia_url'] ?? '').toString(),
    );
  }

  // Convertir en Map pour SQLite
  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      //'id': id,
      'jihat': jihat,
      'region_id': regionId,
      'nomFr': nomFr,
      'nomAr': nomAr,
      'image': image,
      'wikipedia_url': wikipediaUrl,
    };
    if (id != null) map['id'] = id;
    return map;
  }

  void operator [](String other) {}
}
