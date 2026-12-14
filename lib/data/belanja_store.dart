import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../models/item_belanja.dart';
import '../models/resep.dart';
import 'penyimpanan.dart';

/// Daftar belanja bahan resep + riwayat belanja, disimpan permanen
/// (ChangeNotifier).
///
/// Setiap bahan punya perkiraan harga dari data resep. Saat pengguna menekan
/// "Selesai belanja", bahan yang sudah dicentang dipindah ke [riwayat]
/// lengkap dengan tanggal dan total uang yang dikeluarkan.
class BelanjaStore extends ChangeNotifier {
  BelanjaStore._();
  static final BelanjaStore instance = BelanjaStore._();

  static const _kunci = 'daftar_belanja';
  static const _kunciRiwayat = 'riwayat_belanja';

  final List<ItemBelanja> _item = [];
  final List<RiwayatBelanja> _riwayat = [];

  List<ItemBelanja> get item => List.unmodifiable(_item);
  int get jumlahBelum => _item.where((i) => !i.selesai).length;
  int get jumlahDibeli => _item.where((i) => i.selesai).length;

  /// Perkiraan total semua bahan di daftar.
  int get totalSemua => _item.fold(0, (a, i) => a + i.harga);

  /// Total bahan yang sudah dicentang (sudah dibeli).
  int get totalDibeli =>
      _item.where((i) => i.selesai).fold(0, (a, i) => a + i.harga);

  /// Sisa uang yang masih perlu disiapkan.
  int get totalSisa => totalSemua - totalDibeli;

  /// Riwayat belanja, yang terbaru di atas.
  List<RiwayatBelanja> get riwayat => List.unmodifiable(_riwayat);

  /// Total pengeluaran seluruh riwayat.
  int get totalPengeluaran => _riwayat.fold(0, (a, r) => a + r.total);

  /// Total pengeluaran pada bulan yang sama dengan [waktu].
  int pengeluaranBulan(DateTime waktu) => _riwayat
      .where((r) => r.waktu.year == waktu.year && r.waktu.month == waktu.month)
      .fold(0, (a, r) => a + r.total);

  /// Item dikelompokkan per resep, sesuai urutan ditambahkan.
  Map<String, List<ItemBelanja>> get perResep {
    final hasil = <String, List<ItemBelanja>>{};
    for (final i in _item) {
      hasil.putIfAbsent(i.namaResep, () => []).add(i);
    }
    return hasil;
  }

  void muat() {
    try {
      final daftar =
          json.decode(Penyimpanan.prefs.getString(_kunci) ?? '[]') as List;
      _item
        ..clear()
        ..addAll(
          daftar.map((e) => ItemBelanja.fromJson(e as Map<String, dynamic>)),
        );
    } catch (_) {}
    try {
      final daftar = json.decode(
        Penyimpanan.prefs.getString(_kunciRiwayat) ?? '[]',
      ) as List;
      _riwayat
        ..clear()
        ..addAll(
          daftar.map((e) => RiwayatBelanja.fromJson(e as Map<String, dynamic>)),
        );
    } catch (_) {}
  }

  Future<void> _simpan() async {
    await Penyimpanan.prefs.setString(
      _kunci,
      json.encode(_item.map((i) => i.toJson()).toList()),
    );
    notifyListeners();
  }

  Future<void> _simpanRiwayat() async {
    await Penyimpanan.prefs.setString(
      _kunciRiwayat,
      json.encode(_riwayat.map((r) => r.toJson()).toList()),
    );
  }

  /// Menambah semua bahan resep beserta perkiraan harganya.
  /// Mengembalikan jumlah bahan baru.
  Future<int> tambahDariResep(Resep resep) async {
    var id = DateTime.now().millisecondsSinceEpoch;
    var jumlah = 0;
    for (var n = 0; n < resep.bahan.length; n++) {
      final bahan = resep.bahan[n];
      final harga = resep.hargaBahan(n);
      final i = _item.indexWhere(
        (e) => e.namaResep == resep.nama && e.teks == bahan,
      );
      if (i >= 0) {
        // Bahan lama yang belum punya harga ikut diberi harga.
        if (_item[i].harga == 0 && harga > 0) {
          _item[i] = _item[i].salin(harga: harga);
        }
        continue;
      }
      _item.add(
        ItemBelanja(id: id++, teks: bahan, namaResep: resep.nama, harga: harga),
      );
      jumlah++;
    }
    await _simpan();
    return jumlah;
  }

  /// Mengisi harga bahan yang masih Rp0 (misal ditambahkan sebelum ada
  /// fitur harga) memakai data resep terbaru.
  Future<void> lengkapiHarga(List<Resep> semuaResep) async {
    var berubah = false;
    for (var i = 0; i < _item.length; i++) {
      final it = _item[i];
      if (it.harga > 0) continue;
      for (final r in semuaResep) {
        if (r.nama != it.namaResep) continue;
        final n = r.bahan.indexOf(it.teks);
        if (n >= 0 && r.hargaBahan(n) > 0) {
          _item[i] = it.salin(harga: r.hargaBahan(n));
          berubah = true;
        }
        break;
      }
    }
    if (berubah) await _simpan();
  }

  Future<void> toggle(ItemBelanja item) async {
    final i = _item.indexWhere((e) => e.id == item.id);
    if (i < 0) return;
    _item[i] = _item[i].salin(selesai: !_item[i].selesai);
    await _simpan();
  }

  /// Mengubah harga satu bahan (misal sesuai harga di pasar).
  Future<void> ubahHarga(ItemBelanja item, int harga) async {
    final i = _item.indexWhere((e) => e.id == item.id);
    if (i < 0) return;
    _item[i] = _item[i].salin(harga: harga < 0 ? 0 : harga);
    await _simpan();
  }

  Future<void> hapus(ItemBelanja item) async {
    _item.removeWhere((e) => e.id == item.id);
    await _simpan();
  }

  Future<void> hapusResep(String namaResep) async {
    _item.removeWhere((e) => e.namaResep == namaResep);
    await _simpan();
  }

  Future<void> hapusSelesai() async {
    _item.removeWhere((e) => e.selesai);
    await _simpan();
  }

  Future<void> hapusSemua() async {
    _item.clear();
    await _simpan();
  }

  /// Memindahkan bahan yang sudah dicentang ke riwayat belanja.
  /// Mengembalikan catatan riwayat baru, atau null jika belum ada yang
  /// dicentang.
  Future<RiwayatBelanja?> selesaikanBelanja() async {
    final dibeli = _item.where((i) => i.selesai).toList();
    if (dibeli.isEmpty) return null;
    final sekarang = DateTime.now();
    final catatan = RiwayatBelanja(
      id: sekarang.millisecondsSinceEpoch,
      waktu: sekarang,
      item: dibeli,
    );
    _riwayat.insert(0, catatan);
    _item.removeWhere((i) => i.selesai);
    await _simpanRiwayat();
    await _simpan();
    return catatan;
  }

  Future<void> hapusRiwayat(RiwayatBelanja catatan) async {
    _riwayat.removeWhere((r) => r.id == catatan.id);
    await _simpanRiwayat();
    notifyListeners();
  }

  Future<void> hapusSemuaRiwayat() async {
    _riwayat.clear();
    await _simpanRiwayat();
    notifyListeners();
  }
}
