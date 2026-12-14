import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../models/cuaca.dart';
import '../models/lokasi.dart';
import '../services/cuaca_service.dart';
import '../services/lokasi_service.dart';
import '../services/notifikasi_service.dart';
import 'data_wilayah.dart';
import 'penyimpanan.dart';
import 'resep_store.dart';

enum StatusLokasi { awal, memuat, siap, galat }

/// Menyimpan lokasi pengguna dan cuacanya (ChangeNotifier).
/// Dipakai oleh Beranda (kartu cuaca) dan halaman Sekitarku.
class LokasiStore extends ChangeNotifier {
  LokasiStore._();
  static final LokasiStore instance = LokasiStore._();

  static const _kunciLokasi = 'lokasi_terakhir';
  static const _kunciCuaca = 'cache_cuaca_json';
  static const _kunciWaktuCuaca = 'cache_cuaca_waktu';
  static const _kunciNotifOtomatis = 'notif_cuaca_otomatis';
  static const _kunciTanggalNotif = 'notif_cuaca_terakhir';

  final LokasiService _lokasiService = LokasiService();
  final CuacaService _cuacaService = CuacaService();

  StatusLokasi status = StatusLokasi.awal;
  Lokasi? lokasi;
  Cuaca? cuaca;
  String? pesanGalat;

  bool get notifOtomatis =>
      Penyimpanan.prefs.getBool(_kunciNotifOtomatis) ?? true;

  Future<void> aturNotifOtomatis(bool aktif) async {
    await Penyimpanan.prefs.setBool(_kunciNotifOtomatis, aktif);
    notifyListeners();
  }

  /// Memuat lokasi dan cuaca terakhir yang tersimpan (tanpa internet).
  void muatTersimpan() {
    final prefs = Penyimpanan.prefs;
    final teksLokasi = prefs.getString(_kunciLokasi);
    if (teksLokasi != null) {
      try {
        lokasi = Lokasi.fromJson(
          json.decode(teksLokasi) as Map<String, dynamic>,
        );
      } catch (_) {}
    }
    final teksCuaca = prefs.getString(_kunciCuaca);
    if (teksCuaca != null) {
      try {
        cuaca = Cuaca.fromOpenMeteo(
          json.decode(teksCuaca) as Map<String, dynamic>,
          diambil: DateTime.tryParse(prefs.getString(_kunciWaktuCuaca) ?? ''),
        );
      } catch (_) {}
    }
    if (lokasi != null && cuaca != null) status = StatusLokasi.siap;
  }

  /// Memperbarui cuaca. Jika lokasi terakhir berasal dari GPS (atau belum
  /// ada), posisi GPS diambil ulang supaya mengikuti perpindahan pengguna.
  Future<void> segarkan() async {
    if (lokasi == null || lokasi!.dariGps) {
      await gunakanGps();
    } else {
      await _muatCuaca(lokasi!);
    }
  }

  Future<void> gunakanGps() async {
    status = StatusLokasi.memuat;
    pesanGalat = null;
    notifyListeners();
    try {
      final baru = await _lokasiService.lokasiSekarang();
      await _muatCuaca(baru);
    } on LokasiException catch (e) {
      // GPS gagal: pakai lokasi terakhir, atau lokasi bawaan.
      await _muatCuaca(lokasi ?? lokasiBawaan, galatSebelumnya: e.pesan);
    }
  }

  Future<void> pilihKota(Lokasi kota) => _muatCuaca(kota);

  Future<void> _muatCuaca(Lokasi target, {String? galatSebelumnya}) async {
    status = StatusLokasi.memuat;
    notifyListeners();
    try {
      final (hasil, teks) = await _cuacaService.ambil(target.lat, target.lon);
      lokasi = target;
      cuaca = hasil;
      status = StatusLokasi.siap;
      pesanGalat = galatSebelumnya;

      final prefs = Penyimpanan.prefs;
      await prefs.setString(_kunciLokasi, json.encode(target.toJson()));
      await prefs.setString(_kunciCuaca, teks);
      await prefs.setString(_kunciWaktuCuaca, hasil.diambil.toIso8601String());

      await _cekNotifikasiOtomatis();
    } catch (_) {
      pesanGalat =
          galatSebelumnya ??
          'Gagal memuat cuaca. Periksa koneksi internet lalu coba lagi.';
      // Jika masih ada data lama, tetap tampilkan data lama.
      status = cuaca != null ? StatusLokasi.siap : StatusLokasi.galat;
    }
    notifyListeners();
  }

  /// Notifikasi otomatis maksimal sekali sehari saat hujan atau panas terik.
  Future<void> _cekNotifikasiOtomatis() async {
    final c = cuaca;
    if (c == null || !notifOtomatis) return;
    final tag = c.tagResep;
    if (tag != 'hujan' && tag != 'panas') return;

    final hariIni = DateTime.now().toIso8601String().substring(0, 10);
    final prefs = Penyimpanan.prefs;
    if (prefs.getString(_kunciTanggalNotif) == hariIni) return;
    await prefs.setString(_kunciTanggalNotif, hariIni);
    await kirimNotifikasiRekomendasi();
  }

  /// Mengirim notifikasi rekomendasi resep sesuai cuaca saat ini.
  Future<bool> kirimNotifikasiRekomendasi() async {
    final c = cuaca;
    final l = lokasi;
    if (c == null || l == null) return false;
    final daftar = ResepStore.instance.rekomendasiCuaca(c.tagResep);
    final resep = daftar.isEmpty ? null : daftar.first;
    final judul = '${c.info.label} di ${l.nama}, ${c.suhu.round()}°C';
    final isi = resep == null
        ? saranCuaca(c.tagResep)
        : '${saranCuaca(c.tagResep)} Coba masak ${resep.nama} hari ini.';
    await NotifikasiService.instance.tampilkan(
      id: NotifikasiService.idCuaca,
      judul: judul,
      isi: isi,
      kanal: KanalNotifikasi.cuaca,
      payload: resep == null ? 'tab:sekitarku' : 'resep:${resep.id}',
    );
    return true;
  }
}
