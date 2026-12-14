import 'dart:convert';

import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../data/data_wilayah.dart';
import '../models/lokasi.dart';

/// Kesalahan yang pesannya aman ditampilkan ke pengguna.
class LokasiException implements Exception {
  final String pesan;
  const LokasiException(this.pesan);
  @override
  String toString() => pesan;
}

/// Mengambil posisi GPS lalu mengubahnya menjadi nama kota dan provinsi.
class LokasiService {
  Future<Lokasi> lokasiSekarang() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw const LokasiException(
        'Layanan lokasi (GPS) mati. Nyalakan lokasi di pengaturan HP.',
      );
    }

    var izin = await Geolocator.checkPermission();
    if (izin == LocationPermission.denied) {
      izin = await Geolocator.requestPermission();
    }
    if (izin == LocationPermission.denied) {
      throw const LokasiException('Izin lokasi ditolak.');
    }
    if (izin == LocationPermission.deniedForever) {
      throw const LokasiException(
        'Izin lokasi ditolak permanen. Aktifkan di pengaturan aplikasi.',
      );
    }

    Position? posisi;
    try {
      posisi = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 15),
        ),
      );
    } catch (_) {
      // Jika gagal (misal di dalam ruangan), pakai posisi terakhir yang diketahui.
      posisi = await Geolocator.getLastKnownPosition();
    }
    if (posisi == null) {
      throw const LokasiException('Posisi belum ditemukan. Coba lagi.');
    }
    return namaDariKoordinat(posisi.latitude, posisi.longitude);
  }

  /// Reverse geocoding lewat API BigDataCloud.
  Future<Lokasi> namaDariKoordinat(double lat, double lon) async {
    var nama = 'Lokasimu';
    var provinsi = '';
    try {
      final respon = await http
          .get(Uri.parse(ApiConfig.urlNamaLokasi(lat, lon)))
          .timeout(ApiConfig.batasWaktu);
      if (respon.statusCode == 200) {
        final data =
            json.decode(utf8.decode(respon.bodyBytes)) as Map<String, dynamic>;
        final kota = (data['city'] as String?)?.trim() ?? '';
        final daerah = (data['locality'] as String?)?.trim() ?? '';
        nama = kota.isNotEmpty ? kota : (daerah.isNotEmpty ? daerah : nama);
        provinsi = normalisasiProvinsi(
          data['principalSubdivision'] as String? ?? '',
        );
      }
    } catch (_) {
      // Nama tempat gagal didapat: cuaca tetap bisa dipakai lewat koordinat.
    }
    return Lokasi(
      nama: nama,
      provinsi: provinsi,
      lat: lat,
      lon: lon,
      dariGps: true,
    );
  }
}
