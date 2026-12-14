/// Model data satu resep.
/// Struktur ini sama dengan format JSON dari API sehingga data dari server
/// langsung bisa diubah menjadi objek [Resep] lewat [Resep.fromJson].
///
/// UAS: ditambah atribut [provinsi] (untuk mencocokkan resep dengan lokasi
/// pengguna) dan [cuaca] (untuk rekomendasi resep sesuai cuaca).
///
/// Pengembangan lanjutan: [harga] (perkiraan harga tiap bahan untuk daftar
/// belanja), [wiki] (judul artikel Wikipedia untuk mengambil foto lewat API),
/// serta [kotaAsal], [lat], [lon] (posisi asal makanan di Peta Kuliner).
class Resep {
  final int id;
  final String nama;
  final String kategori;
  final String asal;
  final String provinsi;
  final String deskripsi;
  final int durasiMenit;
  final int porsi;
  final String tingkat;
  final bool populer;
  final List<String> cuaca;
  final List<String> bahan;
  final List<String> langkah;
  final List<int> harga;
  final String? wiki;
  final String? kotaAsal;
  final double? lat;
  final double? lon;

  const Resep({
    required this.id,
    required this.nama,
    required this.kategori,
    required this.asal,
    required this.provinsi,
    required this.deskripsi,
    required this.durasiMenit,
    required this.porsi,
    required this.tingkat,
    required this.populer,
    required this.cuaca,
    required this.bahan,
    required this.langkah,
    this.harga = const [],
    this.wiki,
    this.kotaAsal,
    this.lat,
    this.lon,
  });

  /// Perkiraan harga bahan ke-[i] (Rupiah). 0 jika belum ada datanya.
  int hargaBahan(int i) => i < harga.length ? harga[i] : 0;

  /// Total perkiraan belanja semua bahan resep ini.
  int get totalHarga => harga.fold(0, (a, b) => a + b);

  /// Apakah resep punya titik asal di peta.
  bool get adaDiPeta => lat != null && lon != null;

  factory Resep.fromJson(Map<String, dynamic> json) {
    return Resep(
      id: (json['id'] as num).toInt(),
      nama: json['nama'] as String,
      kategori: json['kategori'] as String,
      asal: json['asal'] as String,
      // Data lama (UTS) belum punya provinsi, jadi pakai asal sebagai cadangan.
      provinsi: json['provinsi'] as String? ?? json['asal'] as String,
      deskripsi: json['deskripsi'] as String,
      durasiMenit: (json['durasi_menit'] as num).toInt(),
      porsi: (json['porsi'] as num).toInt(),
      tingkat: json['tingkat'] as String,
      populer: json['populer'] as bool? ?? false,
      cuaca: json['cuaca'] == null
          ? const []
          : List<String>.from(json['cuaca'] as List),
      bahan: List<String>.from(json['bahan'] as List),
      langkah: List<String>.from(json['langkah'] as List),
      harga: json['harga'] == null
          ? const []
          : (json['harga'] as List).map((e) => (e as num).toInt()).toList(),
      wiki: json['wiki'] as String?,
      kotaAsal: json['kota_asal'] as String?,
      lat: (json['lat'] as num?)?.toDouble(),
      lon: (json['lon'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nama': nama,
      'kategori': kategori,
      'asal': asal,
      'provinsi': provinsi,
      'deskripsi': deskripsi,
      'durasi_menit': durasiMenit,
      'porsi': porsi,
      'tingkat': tingkat,
      'populer': populer,
      'cuaca': cuaca,
      'bahan': bahan,
      'langkah': langkah,
      'harga': harga,
      if (wiki != null) 'wiki': wiki,
      if (kotaAsal != null) 'kota_asal': kotaAsal,
      if (lat != null) 'lat': lat,
      if (lon != null) 'lon': lon,
    };
  }
}
