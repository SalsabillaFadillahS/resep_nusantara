import 'package:shared_preferences/shared_preferences.dart';

/// Akses tunggal ke penyimpanan lokal (shared_preferences).
/// Dipakai untuk menyimpan favorit, cache data API, lokasi terakhir,
/// jadwal masak, daftar belanja, dan pengaturan, sehingga data tidak
/// hilang ketika aplikasi ditutup.
class Penyimpanan {
  Penyimpanan._();

  static late SharedPreferences _prefs;

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  static SharedPreferences get prefs => _prefs;
}
