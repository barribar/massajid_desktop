class Region {
  int? id;
  String? com;
  String? image;
  String nomFr;
  String nomAr;
  String? wikipediaUrl;

  Region({
    this.id,
    this.com,
    this.image,
    required this.nomFr,
    required this.nomAr,
    this.wikipediaUrl,
  });

  // Créer un objet Region depuis Map
  factory Region.fromMap(Map<String, dynamic> map) {
    return Region(
      id: map['id'] as int,
      com: (map['com'] ?? '').toString(), // si null → chaîne vide
      image: (map['image'] ?? '').toString(),
      nomFr: (map['nomFr'] ?? '').toString(),
      nomAr: (map['nomAr'] ?? '').toString(),
      wikipediaUrl: (map['wikipedia_url'] ?? '').toString(),
    );
  }

  // Convertir en Map pour SQLite
  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'nomFr': nomFr,
      'nomAr': nomAr,
      'com': com,
      'image': image,
      'wikipedia_url': wikipediaUrl,
    };
    if (id != null) map['id'] = id;
    return map;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is Region &&
              runtimeType == other.runtimeType &&
              id == other.id;

  @override
  int get hashCode => id.hashCode;

}
