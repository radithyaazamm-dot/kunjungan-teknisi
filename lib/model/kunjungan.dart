class Kunjungan {
  int? id;
  String teknisi;
  String site;
  String pekerjaan;
  String keterangan;
  String latitude;
  String longitude;
  String foto;
  String tanggal;

  Kunjungan({
    this.id,
    required this.teknisi,
    required this.site,
    required this.pekerjaan,
    required this.keterangan,
    required this.latitude,
    required this.longitude,
    required this.foto,
    required this.tanggal,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'teknisi': teknisi,
      'site': site,
      'pekerjaan': pekerjaan,
      'keterangan': keterangan,
      'latitude': latitude,
      'longitude': longitude,
      'foto': foto,
      'tanggal': tanggal,
    };
  }
}