import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';

import 'penyimpanan.dart';

/// Satu akun pengguna yang tersimpan di HP.
class Akun {
  final String nama;
  final String email;
  final String hashSandi;
  final String garam;

  const Akun({
    required this.nama,
    required this.email,
    required this.hashSandi,
    required this.garam,
  });

  /// Nama depan untuk sapaan, misalnya "Salsa" dari "Salsa Bila".
  String get namaDepan => nama.trim().split(RegExp(r'\s+')).first;

  factory Akun.fromJson(Map<String, dynamic> json) => Akun(
    nama: json['nama'] as String,
    email: json['email'] as String,
    hashSandi: json['hash_sandi'] as String,
    garam: json['garam'] as String,
  );

  Map<String, dynamic> toJson() => {
    'nama': nama,
    'email': email,
    'hash_sandi': hashSandi,
    'garam': garam,
  };
}

/// Mengelola daftar akun, login, dan logout.
///
/// Akun disimpan secara lokal (shared_preferences). Kata sandi tidak
/// disimpan apa adanya: yang disimpan hanya hash SHA-256 dari
/// garam acak + kata sandi.
class AkunStore extends ChangeNotifier {
  AkunStore._();
  static final AkunStore instance = AkunStore._();

  static const _kunciAkun = 'akun_terdaftar';
  static const _kunciAktif = 'akun_aktif';

  final List<Akun> _akun = [];
  Akun? _aktif;

  Akun? get aktif => _aktif;
  bool get sudahMasuk => _aktif != null;

  void muat() {
    try {
      final teks = Penyimpanan.prefs.getString(_kunciAkun);
      if (teks != null) {
        _akun
          ..clear()
          ..addAll(
            (json.decode(teks) as List).map(
              (e) => Akun.fromJson(e as Map<String, dynamic>),
            ),
          );
      }
    } catch (_) {
      _akun.clear();
    }
    final email = Penyimpanan.prefs.getString(_kunciAktif);
    _aktif = email == null ? null : _cari(email);
  }

  Akun? _cari(String email) {
    final e = email.trim().toLowerCase();
    for (final a in _akun) {
      if (a.email == e) return a;
    }
    return null;
  }

  static String _hash(String garam, String sandi) =>
      sha256.convert(utf8.encode('$garam:$sandi')).toString();

  static String _garamBaru() {
    final acak = Random.secure();
    return base64UrlEncode(List.generate(16, (_) => acak.nextInt(256)));
  }

  /// Mendaftarkan akun baru lalu langsung masuk.
  /// Mengembalikan pesan galat, atau null bila berhasil.
  Future<String?> daftar({
    required String nama,
    required String email,
    required String sandi,
  }) async {
    if (_cari(email) != null) {
      return 'Email ini sudah terdaftar. Silakan masuk.';
    }
    final garam = _garamBaru();
    final akun = Akun(
      nama: nama.trim(),
      email: email.trim().toLowerCase(),
      hashSandi: _hash(garam, sandi),
      garam: garam,
    );
    _akun.add(akun);
    await Penyimpanan.prefs.setString(
      _kunciAkun,
      json.encode(_akun.map((a) => a.toJson()).toList()),
    );
    await _setAktif(akun);
    return null;
  }

  /// Masuk dengan email dan kata sandi.
  /// Mengembalikan pesan galat, atau null bila berhasil.
  Future<String?> masuk({required String email, required String sandi}) async {
    final akun = _cari(email);
    if (akun == null) return 'Email belum terdaftar. Buat akun dulu, ya.';
    if (_hash(akun.garam, sandi) != akun.hashSandi) {
      return 'Kata sandi salah.';
    }
    await _setAktif(akun);
    return null;
  }

  Future<void> keluar() async {
    _aktif = null;
    await Penyimpanan.prefs.remove(_kunciAktif);
    notifyListeners();
  }

  Future<void> _setAktif(Akun akun) async {
    _aktif = akun;
    await Penyimpanan.prefs.setString(_kunciAktif, akun.email);
    notifyListeners();
  }
}
