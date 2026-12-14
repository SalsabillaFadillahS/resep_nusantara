import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../data/penyimpanan.dart';
import '../models/resep.dart';

/// Mengambil alamat foto makanan dari API Wikipedia.
///
/// Semua judul diminta dalam SATU permintaan (bukan satu per resep) supaya
/// tidak terkena batas permintaan Wikipedia. Hasilnya disimpan di
/// shared_preferences selama 7 hari, jadi foto tetap ada saat offline
/// (selama gambar sudah pernah dimuat).
class GambarService extends ChangeNotifier {
  GambarService._();
  static final GambarService instance = GambarService._();

  static const _kunciData = 'cache_gambar_v2';
  static const _kunciWaktu = 'cache_gambar_v2_waktu';
  static const _masaBerlaku = Duration(days: 7);

  /// judul wiki -> url foto
  final Map<String, String> _url = {};
  bool _sedangMemuat = false;

  /// Alamat foto untuk [resep], atau null jika belum ada / tidak ditemukan.
  String? urlUntuk(Resep resep) {
    final judul = resep.wiki;
    if (judul == null) return null;
    return _url[judul.toLowerCase()];
  }

  /// Memuat cache dari penyimpanan lokal (tanpa internet).
  void muatCache() {
    try {
      final teks = Penyimpanan.prefs.getString(_kunciData);
      if (teks == null) return;
      final data = json.decode(teks) as Map<String, dynamic>;
      _url
        ..clear()
        ..addAll(data.map((k, v) => MapEntry(k, v as String)));
    } catch (_) {}
  }

  /// Mengambil alamat foto untuk resep yang belum punya foto di cache.
  /// [paksa] = abaikan masa berlaku cache.
  Future<void> perbarui(List<Resep> daftar, {bool paksa = false}) async {
    if (_sedangMemuat) return;
    final waktu = DateTime.tryParse(
      Penyimpanan.prefs.getString(_kunciWaktu) ?? '',
    );
    final masihBaru =
        waktu != null && DateTime.now().difference(waktu) < _masaBerlaku;

    final judul = daftar
        .map((r) => r.wiki)
        .whereType<String>()
        .where((j) => paksa || !masihBaru || !_url.containsKey(j.toLowerCase()))
        .toSet()
        .toList();
    if (judul.isEmpty) return;

    _sedangMemuat = true;
    try {
      // Maksimal 50 judul per permintaan (aturan MediaWiki API).
      for (var i = 0; i < judul.length; i += 50) {
        final potong = judul.sublist(i, (i + 50).clamp(0, judul.length));
        await _ambil(potong);
      }
      await Penyimpanan.prefs.setString(_kunciData, json.encode(_url));
      await Penyimpanan.prefs.setString(
        _kunciWaktu,
        DateTime.now().toIso8601String(),
      );
      notifyListeners();
    } catch (e) {
      debugPrint('Gagal mengambil gambar: $e');
    } finally {
      _sedangMemuat = false;
    }
  }

  Future<void> _ambil(List<String> judul) async {
    final respon = await http
        .get(
          Uri.parse(ApiConfig.urlGambar(judul)),
          headers: ApiConfig.headerWikimedia,
        )
        .timeout(ApiConfig.batasWaktu);
    if (respon.statusCode != 200) return;

    final query =
        (json.decode(utf8.decode(respon.bodyBytes))
                as Map<String, dynamic>)['query']
            as Map<String, dynamic>?;
    if (query == null) return;

    // Judul yang kita kirim bisa diubah Wikipedia (huruf besar / pengalihan),
    // jadi kita lacak judul akhirnya kembali ke judul asli.
    final keAsli = <String, String>{for (final j in judul) j: j};
    void ikuti(String kunci) {
      for (final e in (query[kunci] as List? ?? const [])) {
        final m = e as Map<String, dynamic>;
        final dari = m['from'] as String;
        final ke = m['to'] as String;
        for (final asli in keAsli.keys.toList()) {
          if (keAsli[asli] == dari) keAsli[asli] = ke;
        }
      }
    }

    ikuti('normalized');
    ikuti('redirects');

    final fotoPerJudul = <String, String>{};
    for (final p in (query['pages'] as List? ?? const [])) {
      final halaman = p as Map<String, dynamic>;
      final sumber =
          (halaman['thumbnail'] as Map<String, dynamic>?)?['source'] as String?;
      if (sumber != null) fotoPerJudul[halaman['title'] as String] = sumber;
    }

    keAsli.forEach((asli, akhir) {
      final url = fotoPerJudul[akhir];
      if (url != null) _url[asli.toLowerCase()] = url;
    });
  }
}
