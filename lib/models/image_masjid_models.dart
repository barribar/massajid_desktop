class ImageMasjid {
  int? id;
  final int masjidId;
  final String njpg;

  ImageMasjid({this.id, required this.masjidId, required this.njpg});

  factory ImageMasjid.fromMap(Map<String, dynamic> map) {
    return ImageMasjid(
      id: map['id'] as int,
      masjidId: map['masjid_id'] as int,
      njpg: (map['njpg'] ?? '').toString(),
    );
  }
  // Convertir en Map pour SQLite
  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
//      'id': id,
      'masjid_id': masjidId,
      'njpg': njpg,
    };
    if (id != null) map['id'] = id;
    return map;
  }
}
