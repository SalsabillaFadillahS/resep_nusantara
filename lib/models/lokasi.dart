/// Lokasi pengguna, baik dari GPS maupun dipilih manual.
class Lokasi {
  final String nama;
  final String provinsi;
  final double lat;
  final double lon;
  final bool dariGps;

  const Lokasi({
    required this.nama,
    required this.provinsi,
    required this.lat,
    required this.lon,
    required this.dariGps,
  });

  factory Lokasi.fromJson(Map<String, dynamic> json) => Lokasi(
    nama: json['nama'] as String,
    provinsi: json['provinsi'] as String,
    lat: (json['lat'] as num).toDouble(),
    lon: (json['lon'] as num).toDouble(),
    dariGps: json['dari_gps'] as bool? ?? false,
  );

  Map<String, dynamic> toJson() => {
    'nama': nama,
    'provinsi': provinsi,
    'lat': lat,
    'lon': lon,
    'dari_gps': dariGps,
  };
}
