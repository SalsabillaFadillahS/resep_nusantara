import 'package:flutter/foundation.dart';

import '../models/resep.dart';
import '../services/gambar_service.dart';
import 'belanja_store.dart';
import 'data_wilayah.dart';
import 'penyimpanan.dart';
import 'resep_repository.dart';

/// Penyimpan data resep dan favorit (ChangeNotifier).
/// UAS: data berasal dari API, favorit disimpan permanen, dan ada
/// rekomendasi berdasarkan cuaca serta provinsi pengguna.
class ResepStore extends ChangeNotifier {
  ResepStore._();
  static final ResepStore instance = ResepStore._();

  static const _kunciFavorit = 'favorit';

  final ResepRepository _repository = ResepRepository();
  List<Resep> _semua = [];
  final Set<int> _favorit = {};

  bool sedangMemuat = false;
  SumberData sumber = SumberData.bawaan;
  DateTime? waktuData;
  String? pesanGalat;

  List<Resep> get semua => List.unmodifiable(_semua);

  /// Daftar kategori unik sesuai urutan kemunculan di data.
  List<String> get kategori {
    final hasil = <String>[];
    for (final resep in _semua) {
      if (!hasil.contains(resep.kategori)) hasil.add(resep.kategori);
    }
    return hasil;
  }

  List<Resep> get populer => _semua.where((r) => r.populer).toList();

  /// Lima resep dengan id terbesar dianggap resep terbaru.
  List<Resep> get terbaru {
    final urut = [..._semua]..sort((a, b) => b.id.compareTo(a.id));
    return urut.take(5).toList();
  }

  List<Resep> get daftarFavorit =>
      _semua.where((r) => _favorit.contains(r.id)).toList();

  Resep? cariId(int id) {
    for (final r in _semua) {
      if (r.id == id) return r;
    }
    return null;
  }

  /// Dipanggil saat aplikasi dibuka: tampilkan data lokal secepatnya.
  Future<void> muatAwal() async {
    final simpan = Penyimpanan.prefs.getStringList(_kunciFavorit) ?? [];
    _favorit
      ..clear()
      ..addAll(simpan.map(int.tryParse).whereType<int>());
    _terapkan(await _repository.ambilLokal());
  }

  /// Mengambil data terbaru dari API (dipakai juga oleh tarik-untuk-segarkan).
  Future<void> muat() async {
    if (sedangMemuat) return;
    sedangMemuat = true;
    notifyListeners();
    try {
      _terapkan(await _repository.ambilSemua());
    } finally {
      sedangMemuat = false;
      notifyListeners();
    }
  }

  void _terapkan(HasilAmbil hasil) {
    _semua = hasil.daftar;
    sumber = hasil.sumber;
    waktuData = hasil.waktu;
    pesanGalat = hasil.pesanGalat;
    notifyListeners();
    // Ambil foto resep dari API Wikipedia (sekali, lalu disimpan 7 hari).
    GambarService.instance.perbarui(_semua);
    // Bahan belanja lama yang belum punya harga ikut diberi harga.
    BelanjaStore.instance.lengkapiHarga(_semua);
  }

  bool apakahFavorit(int id) => _favorit.contains(id);

  void toggleFavorit(int id) {
    if (!_favorit.remove(id)) {
      _favorit.add(id);
    }
    Penyimpanan.prefs.setStringList(
      _kunciFavorit,
      _favorit.map((e) => '$e').toList(),
    );
    notifyListeners();
  }

  /// Mencari resep berdasarkan nama, asal, provinsi, atau bahan,
  /// dengan filter kategori.
  List<Resep> cari(String kata, {String? kategori}) {
    final q = kata.trim().toLowerCase();
    return _semua.where((r) {
      final cocokKategori = kategori == null || r.kategori == kategori;
      final cocokKata =
          q.isEmpty ||
          r.nama.toLowerCase().contains(q) ||
          r.asal.toLowerCase().contains(q) ||
          r.provinsi.toLowerCase().contains(q) ||
          r.bahan.any((b) => b.toLowerCase().contains(q));
      return cocokKategori && cocokKata;
    }).toList();
  }

  /// Resep yang cocok untuk tag cuaca (hujan, panas, sejuk, cerah).
  /// Resep populer didahulukan.
  List<Resep> rekomendasiCuaca(String tag) {
    final hasil = _semua.where((r) => r.cuaca.contains(tag)).toList()
      ..sort((a, b) => (b.populer ? 1 : 0).compareTo(a.populer ? 1 : 0));
    return hasil;
  }

  /// Resep khas provinsi pengguna.
  List<Resep> khasProvinsi(String provinsi) =>
      _semua.where((r) => r.provinsi == provinsi).toList();

  /// Resep dari provinsi lain yang masih satu pulau.
  List<Resep> satuPulau(String provinsi) {
    final pulau = pulauDari(provinsi);
    if (pulau == null) return [];
    return _semua
        .where((r) => r.provinsi != provinsi && pulauDari(r.provinsi) == pulau)
        .toList();
  }
}
