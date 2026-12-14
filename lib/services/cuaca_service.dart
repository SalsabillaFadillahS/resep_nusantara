import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/cuaca.dart';

/// Mengambil cuaca dari API Open-Meteo berdasarkan koordinat.
class CuacaService {
  /// Mengembalikan teks JSON mentah (untuk disimpan sebagai cache)
  /// sekaligus objek [Cuaca].
  Future<(Cuaca, String)> ambil(double lat, double lon) async {
    final respon = await http
        .get(Uri.parse(ApiConfig.urlCuaca(lat, lon)))
        .timeout(ApiConfig.batasWaktu);
    if (respon.statusCode != 200) {
      throw Exception('Server cuaca membalas kode ${respon.statusCode}');
    }
    final teks = utf8.decode(respon.bodyBytes);
    final cuaca = Cuaca.fromOpenMeteo(
      json.decode(teks) as Map<String, dynamic>,
    );
    return (cuaca, teks);
  }
}
