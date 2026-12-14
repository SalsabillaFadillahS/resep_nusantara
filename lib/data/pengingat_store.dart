import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../models/pengingat.dart';
import '../models/resep.dart';
import '../services/notifikasi_service.dart';
import '../utils/format.dart';
import 'penyimpanan.dart';

/// Jadwal masak dan timer masak (ChangeNotifier).
/// Setiap jadwal disimpan permanen dan dikirim sebagai notifikasi terjadwal.
class PengingatStore extends ChangeNotifier {
  PengingatStore._();
  static final PengingatStore instance = PengingatStore._();

  static const _kunciJadwal = 'jadwal_masak';
  static const _kunciTimer = 'timer_masak';
  static const _kunciPagi = 'pengingat_pagi';

  final List<Pengingat> _jadwal = [];

  /// resepId -> waktu timer selesai
  final Map<int, DateTime> _timer = {};

  List<Pengingat> get jadwal {
    final aktif = _jadwal.where((p) => !p.terlewat).toList()
      ..sort((a, b) => a.berikutnya.compareTo(b.berikutnya));
    final lewat = _jadwal.where((p) => p.terlewat).toList()
      ..sort((a, b) => b.waktu.compareTo(a.waktu));
    return [...aktif, ...lewat];
  }

  int get jumlahAktif => _jadwal.where((p) => !p.terlewat).length;

  Map<int, DateTime> get timerAktif {
    final now = DateTime.now();
    _timer.removeWhere((_, selesai) => selesai.isBefore(now));
    return Map.unmodifiable(_timer);
  }

  DateTime? timerUntuk(int resepId) => timerAktif[resepId];

  bool get pengingatPagi => Penyimpanan.prefs.getBool(_kunciPagi) ?? false;

  void muat() {
    final prefs = Penyimpanan.prefs;
    try {
      final daftar = json.decode(prefs.getString(_kunciJadwal) ?? '[]') as List;
      _jadwal
        ..clear()
        ..addAll(
          daftar.map((e) => Pengingat.fromJson(e as Map<String, dynamic>)),
        );
    } catch (_) {}
    try {
      final peta = json.decode(
        prefs.getString(_kunciTimer) ?? '{}',
      ) as Map<String, dynamic>;
      _timer
        ..clear()
        ..addAll(
          peta.map(
            (k, v) => MapEntry(int.parse(k), DateTime.parse(v as String)),
          ),
        );
    } catch (_) {}
  }

  Future<void> _simpan() async {
    final prefs = Penyimpanan.prefs;
    await prefs.setString(
      _kunciJadwal,
      json.encode(_jadwal.map((p) => p.toJson()).toList()),
    );
    await prefs.setString(
      _kunciTimer,
      json.encode(_timer.map((k, v) => MapEntry('$k', v.toIso8601String()))),
    );
  }

  int _idBaru() {
    var id = 1000;
    for (final p in _jadwal) {
      if (p.id >= id) id = p.id + 1;
    }
    return id;
  }

  /// Menambah jadwal masak dan menjadwalkan notifikasinya.
  Future<Pengingat> tambah({
    required Resep resep,
    required DateTime waktu,
    required bool harian,
    String catatan = '',
  }) async {
    final p = Pengingat(
      id: _idBaru(),
      resepId: resep.id,
      namaResep: resep.nama,
      waktu: waktu,
      harian: harian,
      catatan: catatan,
    );
    _jadwal.add(p);
    await NotifikasiService.instance.jadwalkan(
      id: p.id,
      judul: 'Waktunya masak ${resep.nama}!',
      isi: catatan.isNotEmpty
          ? catatan
          : 'Siapkan ${resep.bahan.length} bahan dan sekitar '
                '${resep.durasiMenit} menit. Ketuk untuk melihat resep.',
      waktu: p.berikutnya,
      harian: harian,
      kanal: KanalNotifikasi.pengingat,
      payload: 'resep:${resep.id}',
    );
    await _simpan();
    notifyListeners();
    return p;
  }

  Future<void> hapus(Pengingat p) async {
    _jadwal.removeWhere((e) => e.id == p.id);
    await NotifikasiService.instance.batalkan(p.id);
    await _simpan();
    notifyListeners();
  }

  /// Timer masak: notifikasi muncul setelah durasi resep selesai.
  Future<DateTime> mulaiTimer(Resep resep, {int? menit}) async {
    final selesai = DateTime.now().add(
      Duration(minutes: menit ?? resep.durasiMenit),
    );
    _timer[resep.id] = selesai;
    await NotifikasiService.instance.jadwalkan(
      id: NotifikasiService.idTimer(resep.id),
      judul: '${resep.nama} sudah matang? ⏰',
      isi:
          'Waktu memasak selesai (pukul ${formatJam(selesai)}). '
          'Cek masakanmu sekarang.',
      waktu: selesai,
      kanal: KanalNotifikasi.timer,
      payload: 'resep:${resep.id}',
    );
    await _simpan();
    notifyListeners();
    return selesai;
  }

  Future<void> batalkanTimer(int resepId) async {
    _timer.remove(resepId);
    await NotifikasiService.instance.batalkan(
      NotifikasiService.idTimer(resepId),
    );
    await _simpan();
    notifyListeners();
  }

  /// Pengingat harian pukul 06.00 untuk mengecek rekomendasi masak.
  Future<void> aturPengingatPagi(bool aktif) async {
    await Penyimpanan.prefs.setBool(_kunciPagi, aktif);
    if (aktif) {
      final now = DateTime.now();
      var waktu = DateTime(now.year, now.month, now.day, 6);
      if (!waktu.isAfter(now)) waktu = waktu.add(const Duration(days: 1));
      await NotifikasiService.instance.jadwalkan(
        id: NotifikasiService.idPengingatPagi,
        judul: 'Mau masak apa hari ini? 🍳',
        isi: 'Lihat rekomendasi resep sesuai cuaca di lokasimu.',
        waktu: waktu,
        harian: true,
        kanal: KanalNotifikasi.cuaca,
        payload: 'tab:sekitarku',
      );
    } else {
      await NotifikasiService.instance.batalkan(
        NotifikasiService.idPengingatPagi,
      );
    }
    notifyListeners();
  }
}
