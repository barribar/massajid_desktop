class Masjid {
  int? id;
  final String nomFr;
  final String nomAr;
  final int prefectureId;
  String? quartier;
  String? adresse;
  String? commentaire;
  String? facebookUrl;
  String? position;
  String? iframe;
  final String imageDir;

  String? regionNomAr;
  String? provinceNomAr;
  String? prefectureNomAr;

  Masjid({
    this.id,
    required this.nomFr,
    required this.nomAr,
    required this.prefectureId,
    this.quartier,
    this.adresse,
    this.commentaire,
    this.facebookUrl,
    this.position,
    this.iframe,
    required this.imageDir,

    this.prefectureNomAr,
    this.provinceNomAr,
    this.regionNomAr,


  });

  factory Masjid.fromMap(Map<String, dynamic> map) {
    return Masjid(
      id: map['id'] as int,
      nomFr: (map['nomFr'] ?? '').toString(),
      nomAr: (map['nomAr'] ?? '').toString(),
      prefectureId: map['prefecture_id'] as int,

      quartier: (map['quartier'] ?? '').toString(), // si null → chaîne vide
      adresse: (map['adresse'] ?? '').toString(),
      commentaire: (map['commentaire'] ?? '').toString(),
      facebookUrl: (map['facebook_url'] ?? '')
          .toString(), // si null → chaîne vide
      position: (map['position'] ?? '').toString(),
      iframe: (map['iframe'] ?? '').toString(),
      imageDir: (map['image_dir'] ?? '').toString(),
      regionNomAr: (map['region_nom_ar'] ?? '').toString(),
      provinceNomAr: (map['province_nom_ar'] ?? '').toString(),
      prefectureNomAr: (map['prefecture_nom_ar'] ?? '').toString(),
    );
  }

  // Convertir en Map pour SQLite
  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'nomFr': nomFr,
      'nomAr': nomAr,
      'prefecture_id' : prefectureId,
      'quartier': quartier,
      'adresse': adresse,
      'commentaire': commentaire,
      'facebook_url': facebookUrl,
      'position': position,
      'iframe':iframe,
      'image_Dir':imageDir
    };
    if (id != null) map['id'] = id;
    return map;
  }
}
