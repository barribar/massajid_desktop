class Prefecture {
  int? id;
  final String nomFr;
  final String nomAr;
  String? image;
  String? wikipediaUrl;
  final int provinceIid; // FOREIGN KEY("province_id") REFERENCES "massajid_app_provinces"("id") DEFERRABLE INITIALLY DEFERRED,

  Prefecture({
    this.id,
    required this.nomFr,
    required this.nomAr,
    this.image,
    this.wikipediaUrl,
    required this.provinceIid,
  });

  factory Prefecture.fromMap(Map<String, dynamic> map) {
    return Prefecture(
      id: map['id'] as int,
      nomFr: (map['nomFr'] ?? '').toString(), // si null → chaîne vide
      nomAr: (map['nomAr'] ?? '').toString(),
      image: (map['image'] ?? '').toString(),
      wikipediaUrl: (map['wikipedia_url'] ?? '').toString(),
      provinceIid: (map['province_id'] as int),
    );
  }



  // Convertir en Map pour SQLite
  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'nomFr': nomFr,
      'nomAr': nomAr,
      'image': image,
      'wikipedia_url': wikipediaUrl,
      'province_id': provinceIid,
    };
    if (id != null) map['id'] = id;
    return map;
  }

  operator [](int other) {}
}
