import '../models/lokasi.dart';

/// Kota yang bisa dipilih manual jika GPS tidak tersedia / izin ditolak.
const List<Lokasi> daftarKota = [
  Lokasi(
    nama: 'Malang',
    provinsi: 'Jawa Timur',
    lat: -7.9666,
    lon: 112.6326,
    dariGps: false,
  ),
  Lokasi(
    nama: 'Surabaya',
    provinsi: 'Jawa Timur',
    lat: -7.2575,
    lon: 112.7521,
    dariGps: false,
  ),
  Lokasi(
    nama: 'Jakarta',
    provinsi: 'DKI Jakarta',
    lat: -6.2088,
    lon: 106.8456,
    dariGps: false,
  ),
  Lokasi(
    nama: 'Bandung',
    provinsi: 'Jawa Barat',
    lat: -6.9175,
    lon: 107.6191,
    dariGps: false,
  ),
  Lokasi(
    nama: 'Semarang',
    provinsi: 'Jawa Tengah',
    lat: -6.9667,
    lon: 110.4167,
    dariGps: false,
  ),
  Lokasi(
    nama: 'Yogyakarta',
    provinsi: 'DI Yogyakarta',
    lat: -7.7956,
    lon: 110.3695,
    dariGps: false,
  ),
  Lokasi(
    nama: 'Banda Aceh',
    provinsi: 'Aceh',
    lat: 5.5483,
    lon: 95.3238,
    dariGps: false,
  ),
  Lokasi(
    nama: 'Medan',
    provinsi: 'Sumatera Utara',
    lat: 3.5952,
    lon: 98.6722,
    dariGps: false,
  ),
  Lokasi(
    nama: 'Padang',
    provinsi: 'Sumatera Barat',
    lat: -0.9471,
    lon: 100.4172,
    dariGps: false,
  ),
  Lokasi(
    nama: 'Palembang',
    provinsi: 'Sumatera Selatan',
    lat: -2.9761,
    lon: 104.7754,
    dariGps: false,
  ),
  Lokasi(
    nama: 'Denpasar',
    provinsi: 'Bali',
    lat: -8.6705,
    lon: 115.2126,
    dariGps: false,
  ),
  Lokasi(
    nama: 'Banjarmasin',
    provinsi: 'Kalimantan Selatan',
    lat: -3.3186,
    lon: 114.5944,
    dariGps: false,
  ),
  Lokasi(
    nama: 'Pontianak',
    provinsi: 'Kalimantan Barat',
    lat: -0.0263,
    lon: 109.3425,
    dariGps: false,
  ),
  Lokasi(
    nama: 'Makassar',
    provinsi: 'Sulawesi Selatan',
    lat: -5.1477,
    lon: 119.4327,
    dariGps: false,
  ),
  Lokasi(
    nama: 'Manado',
    provinsi: 'Sulawesi Utara',
    lat: 1.4748,
    lon: 124.8421,
    dariGps: false,
  ),
  Lokasi(
    nama: 'Jayapura',
    provinsi: 'Papua',
    lat: -2.5337,
    lon: 140.7181,
    dariGps: false,
  ),
];

/// Lokasi bawaan jika belum pernah ada lokasi sama sekali.
const Lokasi lokasiBawaan = Lokasi(
  nama: 'Malang',
  provinsi: 'Jawa Timur',
  lat: -7.9666,
  lon: 112.6326,
  dariGps: false,
);

/// Pulau / kepulauan setiap provinsi, untuk rekomendasi "masih satu pulau".
const Map<String, String> _pulauProvinsi = {
  'Aceh': 'Sumatera',
  'Sumatera Utara': 'Sumatera',
  'Sumatera Barat': 'Sumatera',
  'Riau': 'Sumatera',
  'Kepulauan Riau': 'Sumatera',
  'Jambi': 'Sumatera',
  'Sumatera Selatan': 'Sumatera',
  'Kepulauan Bangka Belitung': 'Sumatera',
  'Bengkulu': 'Sumatera',
  'Lampung': 'Sumatera',
  'Banten': 'Jawa',
  'DKI Jakarta': 'Jawa',
  'Jawa Barat': 'Jawa',
  'Jawa Tengah': 'Jawa',
  'DI Yogyakarta': 'Jawa',
  'Jawa Timur': 'Jawa',
  'Bali': 'Bali & Nusa Tenggara',
  'Nusa Tenggara Barat': 'Bali & Nusa Tenggara',
  'Nusa Tenggara Timur': 'Bali & Nusa Tenggara',
  'Kalimantan Barat': 'Kalimantan',
  'Kalimantan Tengah': 'Kalimantan',
  'Kalimantan Selatan': 'Kalimantan',
  'Kalimantan Timur': 'Kalimantan',
  'Kalimantan Utara': 'Kalimantan',
  'Sulawesi Utara': 'Sulawesi',
  'Gorontalo': 'Sulawesi',
  'Sulawesi Tengah': 'Sulawesi',
  'Sulawesi Barat': 'Sulawesi',
  'Sulawesi Selatan': 'Sulawesi',
  'Sulawesi Tenggara': 'Sulawesi',
  'Maluku': 'Maluku',
  'Maluku Utara': 'Maluku',
  'Papua': 'Papua',
  'Papua Barat': 'Papua',
  'Papua Barat Daya': 'Papua',
  'Papua Tengah': 'Papua',
  'Papua Pegunungan': 'Papua',
  'Papua Selatan': 'Papua',
};

String? pulauDari(String provinsi) => _pulauProvinsi[provinsi];

/// Nama provinsi berbahasa Inggris dari layanan peta → nama resmi Indonesia.
const Map<String, String> _provinsiInggris = {
  'east java': 'Jawa Timur',
  'central java': 'Jawa Tengah',
  'west java': 'Jawa Barat',
  'banten': 'Banten',
  'bali': 'Bali',
  'aceh': 'Aceh',
  'north sumatra': 'Sumatera Utara',
  'west sumatra': 'Sumatera Barat',
  'south sumatra': 'Sumatera Selatan',
  'riau islands': 'Kepulauan Riau',
  'riau': 'Riau',
  'jambi': 'Jambi',
  'bengkulu': 'Bengkulu',
  'lampung': 'Lampung',
  'bangka belitung islands': 'Kepulauan Bangka Belitung',
  'west kalimantan': 'Kalimantan Barat',
  'central kalimantan': 'Kalimantan Tengah',
  'south kalimantan': 'Kalimantan Selatan',
  'east kalimantan': 'Kalimantan Timur',
  'north kalimantan': 'Kalimantan Utara',
  'north sulawesi': 'Sulawesi Utara',
  'central sulawesi': 'Sulawesi Tengah',
  'south sulawesi': 'Sulawesi Selatan',
  'southeast sulawesi': 'Sulawesi Tenggara',
  'west sulawesi': 'Sulawesi Barat',
  'gorontalo': 'Gorontalo',
  'north maluku': 'Maluku Utara',
  'maluku': 'Maluku',
  'west nusa tenggara': 'Nusa Tenggara Barat',
  'east nusa tenggara': 'Nusa Tenggara Timur',
  'southwest papua': 'Papua Barat Daya',
  'west papua': 'Papua Barat',
  'central papua': 'Papua Tengah',
  'highland papua': 'Papua Pegunungan',
  'south papua': 'Papua Selatan',
  'papua': 'Papua',
};

/// Menyeragamkan nama provinsi dari layanan peta agar cocok dengan data resep.
String normalisasiProvinsi(String mentah) {
  var teks = mentah.trim();
  if (teks.isEmpty) return '';
  final kecil = teks.toLowerCase();
  if (kecil.contains('jakarta')) return 'DKI Jakarta';
  if (kecil.contains('yogyakarta')) return 'DI Yogyakarta';
  if (_provinsiInggris.containsKey(kecil)) return _provinsiInggris[kecil]!;
  if (kecil.startsWith('provinsi ')) teks = teks.substring(9);
  return teks;
}

/// Mengambil nama provinsi dari jawaban BigDataCloud.
/// Untuk Pulau Jawa, `principalSubdivision` berisi nama pulau ("Jawa"),
/// bukan provinsi. Jika begitu, provinsi dicari di daftar wilayah
/// administratif (misalnya "Jawa Timur" untuk Malang).
String provinsiDariGeocoding(Map<String, dynamic> data) {
  final utama = normalisasiProvinsi(
    data['principalSubdivision'] as String? ?? '',
  );
  if (_pulauProvinsi.containsKey(utama)) return utama;

  final info = data['localityInfo'];
  final wilayah = info is Map ? info['administrative'] : null;
  if (wilayah is List) {
    for (final w in wilayah) {
      if (w is! Map) continue;
      final nama = normalisasiProvinsi(w['name'] as String? ?? '');
      if (_pulauProvinsi.containsKey(nama)) return nama;
    }
  }
  return utama;
}
