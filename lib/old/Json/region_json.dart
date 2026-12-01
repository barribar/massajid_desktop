import 'dart:convert';

RegionsJson regionsJsonFromMap(String str) => RegionsJson.fromMap(json.decode(str));

String regionsJsonToMap(RegionsJson data) => json.encode(data.toMap());



class RegionsJson {
  final int? id;
  final String? com;
  final String? image;
  final String nomFr;
  final String nomAr;
  final String? wikipediaUrl;

  RegionsJson({
    this.id,
    this.com,
    this.image,
    required this.nomFr,
    required this.nomAr,
    this.wikipediaUrl,
  });

  // Créer un objet Region depuis Map
  factory RegionsJson.fromMap(Map<String, dynamic> map) {
    return RegionsJson(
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
      'wikipediaUrl': wikipediaUrl,
    };
    if (id != null) map['id'] = id;
    return map;
  }
}