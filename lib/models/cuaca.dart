import 'package:flutter/material.dart';

/// Kondisi cuaca yang disederhanakan dari kode cuaca WMO (Open-Meteo).
enum KondisiCuaca { cerah, berawan, kabut, gerimis, hujan, badai }

KondisiCuaca kondisiDariKode(int kode) {
  if (kode <= 1) return KondisiCuaca.cerah;
  if (kode <= 3) return KondisiCuaca.berawan;
  if (kode == 45 || kode == 48) return KondisiCuaca.kabut;
  if (kode >= 51 && kode <= 57) return KondisiCuaca.gerimis;
  if (kode >= 95) return KondisiCuaca.badai;
  if ((kode >= 61 && kode <= 67) ||
      (kode >= 71 && kode <= 77) ||
      (kode >= 80 && kode <= 86)) {
    return KondisiCuaca.hujan;
  }
  return KondisiCuaca.berawan;
}

/// Label, ikon, dan warna untuk setiap kondisi cuaca.
class InfoKondisi {
  final String label;
  final IconData ikon;
  final Color warna;
  const InfoKondisi(this.label, this.ikon, this.warna);
}

InfoKondisi infoKondisi(KondisiCuaca k, {bool siang = true}) {
  return switch (k) {
    KondisiCuaca.cerah =>
      siang
          ? const InfoKondisi('Cerah', Icons.wb_sunny, Color(0xFFEF8F00))
          : const InfoKondisi(
              'Cerah',
              Icons.nightlight_round,
              Color(0xFF3949AB),
            ),
    KondisiCuaca.berawan => const InfoKondisi(
      'Berawan',
      Icons.cloud,
      Color(0xFF607D8B),
    ),
    KondisiCuaca.kabut => const InfoKondisi(
      'Berkabut',
      Icons.blur_on,
      Color(0xFF78909C),
    ),
    KondisiCuaca.gerimis => const InfoKondisi(
      'Gerimis',
      Icons.grain,
      Color(0xFF0277BD),
    ),
    KondisiCuaca.hujan => const InfoKondisi(
      'Hujan',
      Icons.umbrella,
      Color(0xFF01579B),
    ),
    KondisiCuaca.badai => const InfoKondisi(
      'Hujan petir',
      Icons.flash_on,
      Color(0xFF37474F),
    ),
  };
}

/// Saran singkat sesuai tag cuaca resep.
String saranCuaca(String tag) {
  switch (tag) {
    case 'hujan':
      return 'Sedang hujan, paling pas menikmati yang hangat dan berkuah.';
    case 'panas':
      return 'Cuaca terik, segarkan diri dengan minuman atau hidangan dingin.';
    case 'sejuk':
      return 'Udara sejuk, cocok untuk camilan dan hidangan hangat.';
    default:
      return 'Cuaca cerah, saatnya memasak hidangan favorit keluarga.';
  }
}

/// Prakiraan satu hari.
class CuacaHarian {
  final DateTime tanggal;
  final int kode;
  final double suhuMaks;
  final double suhuMin;
  final int? peluangHujan;

  const CuacaHarian({
    required this.tanggal,
    required this.kode,
    required this.suhuMaks,
    required this.suhuMin,
    this.peluangHujan,
  });

  KondisiCuaca get kondisi => kondisiDariKode(kode);
}

/// Cuaca saat ini beserta prakiraan beberapa hari ke depan.
class Cuaca {
  final double suhu;
  final double terasa;
  final int kelembapan;
  final double angin;
  final int kode;
  final bool siang;
  final List<CuacaHarian> harian;
  final DateTime diambil;

  const Cuaca({
    required this.suhu,
    required this.terasa,
    required this.kelembapan,
    required this.angin,
    required this.kode,
    required this.siang,
    required this.harian,
    required this.diambil,
  });

  KondisiCuaca get kondisi => kondisiDariKode(kode);

  InfoKondisi get info => infoKondisi(kondisi, siang: siang);

  /// Tag yang dicocokkan dengan atribut `cuaca` pada data resep.
  String get tagResep {
    if (kondisi == KondisiCuaca.hujan ||
        kondisi == KondisiCuaca.gerimis ||
        kondisi == KondisiCuaca.badai) {
      return 'hujan';
    }
    if (suhu >= 30) return 'panas';
    if (kondisi == KondisiCuaca.kabut ||
        kondisi == KondisiCuaca.berawan ||
        suhu < 24) {
      return 'sejuk';
    }
    return 'cerah';
  }

  /// Membaca jawaban JSON dari Open-Meteo.
  factory Cuaca.fromOpenMeteo(Map<String, dynamic> json, {DateTime? diambil}) {
    final now = json['current'] as Map<String, dynamic>;
    final daily = json['daily'] as Map<String, dynamic>;
    final tanggal = List<String>.from(daily['time'] as List);
    final kode = daily['weather_code'] as List;
    final maks = daily['temperature_2m_max'] as List;
    final min = daily['temperature_2m_min'] as List;
    final peluang = daily['precipitation_probability_max'] as List?;

    final harian = <CuacaHarian>[];
    for (var i = 0; i < tanggal.length; i++) {
      harian.add(
        CuacaHarian(
          tanggal: DateTime.parse(tanggal[i]),
          kode: (kode[i] as num? ?? 3).toInt(),
          suhuMaks: (maks[i] as num? ?? 0).toDouble(),
          suhuMin: (min[i] as num? ?? 0).toDouble(),
          peluangHujan: peluang == null ? null : (peluang[i] as num?)?.toInt(),
        ),
      );
    }

    return Cuaca(
      suhu: (now['temperature_2m'] as num).toDouble(),
      terasa:
          (now['apparent_temperature'] as num? ?? now['temperature_2m'] as num)
              .toDouble(),
      kelembapan: (now['relative_humidity_2m'] as num? ?? 0).toInt(),
      angin: (now['wind_speed_10m'] as num? ?? 0).toDouble(),
      kode: (now['weather_code'] as num? ?? 3).toInt(),
      siang: (now['is_day'] as num? ?? 1).toInt() == 1,
      harian: harian,
      diambil: diambil ?? DateTime.now(),
    );
  }
}
