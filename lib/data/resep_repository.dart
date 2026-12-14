import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/resep.dart';
import 'penyimpanan.dart';

/// Asal data yang sedang ditampilkan.
enum SumberData { api, cache, bawaan }

class HasilAmbil {
  final List<Resep> daftar;
  final SumberData sumber;
  final DateTime? waktu;
  final String? pesanGalat;

  const HasilAmbil(this.daftar, this.sumber, {this.waktu, this.pesanGalat});
}

/// Sumber data resep.
/// UTS: hanya membaca file JSON lokal.
/// UAS: mengambil data dari API (HTTP GET). Hasilnya disimpan sebagai cache
/// sehingga aplikasi tetap bisa dipakai saat offline. Jika API dan cache
/// tidak tersedia, aplikasi memakai data bawaan di folder assets.
class ResepRepository {
  static const _kunciCache = 'cache_resep_json';
  static const _kunciWaktu = 'cache_resep_waktu';

  final http.Client _client;
  ResepRepository({http.Client? client}) : _client = client ?? http.Client();

  /// Data cepat tanpa internet: cache terakhir, atau data bawaan.
  Future<HasilAmbil> ambilLokal({String? pesanGalat}) async {
    final prefs = Penyimpanan.prefs;
    final cache = prefs.getString(_kunciCache);
    if (cache != null) {
      try {
        return HasilAmbil(
          _urai(cache),
          SumberData.cache,
          waktu: DateTime.tryParse(prefs.getString(_kunciWaktu) ?? ''),
          pesanGalat: pesanGalat,
        );
      } catch (_) {
        // Cache rusak: abaikan dan pakai data bawaan.
      }
    }
    final teks = await rootBundle.loadString('assets/data/resep.json');
    return HasilAmbil(_urai(teks), SumberData.bawaan, pesanGalat: pesanGalat);
  }

  /// Mengambil data terbaru dari API. Jika gagal, kembali ke data lokal.
  Future<HasilAmbil> ambilSemua() async {
    if (!ApiConfig.urlResepSiap) {
      return ambilLokal(pesanGalat: 'URL API belum diatur');
    }
    try {
      final respon = await _client
          .get(Uri.parse(ApiConfig.urlResep))
          .timeout(ApiConfig.batasWaktu);
      if (respon.statusCode != 200) {
        return await ambilLokal(
          pesanGalat: 'Server membalas kode ${respon.statusCode}',
        );
      }
      final teks = utf8.decode(respon.bodyBytes);
      final daftar = _urai(teks); // pastikan formatnya benar sebelum disimpan
      final sekarang = DateTime.now();
      final prefs = Penyimpanan.prefs;
      await prefs.setString(_kunciCache, teks);
      await prefs.setString(_kunciWaktu, sekarang.toIso8601String());
      return HasilAmbil(daftar, SumberData.api, waktu: sekarang);
    } catch (_) {
      return ambilLokal(pesanGalat: 'Tidak dapat terhubung ke server');
    }
  }

  /// Menerima dua format: daftar resep langsung, atau
  /// objek { "versi": ..., "resep": [...] }.
  List<Resep> _urai(String teks) {
    final data = json.decode(teks);
    final List<dynamic> daftar = data is Map<String, dynamic>
        ? data['resep'] as List<dynamic>
        : data as List<dynamic>;
    return daftar
        .map((item) => Resep.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}
