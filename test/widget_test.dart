import 'package:flutter_test/flutter_test.dart';
import 'package:resep_nusantara/models/cuaca.dart';
import 'package:resep_nusantara/models/resep.dart';

/// Uji sederhana logika data (tanpa plugin).
void main() {
  test('Resep.fromJson membaca data lama (tanpa provinsi & cuaca)', () {
    final r = Resep.fromJson({
      'id': 1,
      'nama': 'Nasi Goreng',
      'kategori': 'Makanan Utama',
      'asal': 'Jawa',
      'deskripsi': '-',
      'durasi_menit': 20,
      'porsi': 2,
      'tingkat': 'Mudah',
      'bahan': ['nasi'],
      'langkah': ['goreng'],
    });
    expect(r.provinsi, 'Jawa');
    expect(r.cuaca, isEmpty);
  });

  test('Kode cuaca WMO diubah menjadi kondisi', () {
    expect(kondisiDariKode(0), KondisiCuaca.cerah);
    expect(kondisiDariKode(3), KondisiCuaca.berawan);
    expect(kondisiDariKode(63), KondisiCuaca.hujan);
    expect(kondisiDariKode(95), KondisiCuaca.badai);
  });
}
