/// Alamat semua sumber data online yang dipakai aplikasi.
class ApiConfig {
  /// URL file resep.json di GitHub (raw).
  /// File `api/resep.json` diunggah ke folder UAS di repositori
  /// publik `shesa206/shesa206`.
  /// Jika gagal diakses, aplikasi memakai data tersimpan / data bawaan.
  static const String urlResep =
      'https://raw.githubusercontent.com/shesa206/shesa206/main/UAS/resep.json';

  static bool get urlResepSiap => !urlResep.contains('GANTI_USERNAME');

  /// Batas waktu menunggu jawaban server.
  static const Duration batasWaktu = Duration(seconds: 10);

  /// Cuaca saat ini + prakiraan 5 hari dari Open-Meteo (gratis, tanpa API key).
  static String urlCuaca(double lat, double lon) =>
      'https://api.open-meteo.com/v1/forecast'
      '?latitude=$lat&longitude=$lon'
      '&current=temperature_2m,relative_humidity_2m,apparent_temperature,'
      'weather_code,wind_speed_10m,is_day'
      '&daily=weather_code,temperature_2m_max,temperature_2m_min,'
      'precipitation_probability_max'
      '&timezone=auto&forecast_days=5';

  /// Mengubah koordinat GPS menjadi nama kota dan provinsi
  /// (BigDataCloud, gratis, tanpa API key).
  static String urlNamaLokasi(double lat, double lon) =>
      'https://api.bigdatacloud.net/data/reverse-geocode-client'
      '?latitude=$lat&longitude=$lon&localityLanguage=id';

  /// Foto makanan dari Wikipedia (MediaWiki Action API, gratis, tanpa key).
  /// Satu permintaan bisa memuat sampai 50 judul sekaligus.
  static String urlGambar(List<String> judul) =>
      'https://id.wikipedia.org/w/api.php?action=query&prop=pageimages'
      '&piprop=thumbnail&pithumbsize=500&redirects=1&format=json'
      '&formatversion=2&titles=${Uri.encodeQueryComponent(judul.join('|'))}';

  /// Wikimedia meminta setiap aplikasi mengirim User-Agent yang jelas.
  static const Map<String, String> headerWikimedia = {
    'User-Agent': 'ResepNusantara/2.1 (tugas UAS Mobile Programming)',
  };

  /// Tile peta OpenStreetMap (gratis, tanpa key).
  static const String urlTilePeta =
      'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
}
