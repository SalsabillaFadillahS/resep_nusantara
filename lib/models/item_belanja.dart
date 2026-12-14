/// Satu bahan di daftar belanja.
/// [harga] = perkiraan harga (Rupiah) dari data resep; bisa diubah pengguna
/// sesuai harga yang benar-benar dibayar di pasar.
class ItemBelanja {
  final int id;
  final String teks;
  final String namaResep;
  final int harga;
  final bool selesai;

  const ItemBelanja({
    required this.id,
    required this.teks,
    required this.namaResep,
    this.harga = 0,
    this.selesai = false,
  });

  ItemBelanja salin({bool? selesai, int? harga}) => ItemBelanja(
    id: id,
    teks: teks,
    namaResep: namaResep,
    harga: harga ?? this.harga,
    selesai: selesai ?? this.selesai,
  );

  factory ItemBelanja.fromJson(Map<String, dynamic> json) => ItemBelanja(
    id: (json['id'] as num).toInt(),
    teks: json['teks'] as String,
    namaResep: json['nama_resep'] as String,
    // Data lama (sebelum ada fitur harga) dianggap Rp0.
    harga: (json['harga'] as num?)?.toInt() ?? 0,
    selesai: json['selesai'] as bool? ?? false,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'teks': teks,
    'nama_resep': namaResep,
    'harga': harga,
    'selesai': selesai,
  };
}

/// Satu kali belanja yang sudah selesai (untuk menu Riwayat).
class RiwayatBelanja {
  final int id;
  final DateTime waktu;
  final List<ItemBelanja> item;

  const RiwayatBelanja({
    required this.id,
    required this.waktu,
    required this.item,
  });

  int get total => item.fold(0, (a, i) => a + i.harga);

  /// Nama resep yang bahannya dibeli, sesuai urutan.
  List<String> get daftarResep => item.map((i) => i.namaResep).toSet().toList();

  /// Item dikelompokkan per resep.
  Map<String, List<ItemBelanja>> get perResep {
    final hasil = <String, List<ItemBelanja>>{};
    for (final i in item) {
      hasil.putIfAbsent(i.namaResep, () => []).add(i);
    }
    return hasil;
  }

  factory RiwayatBelanja.fromJson(Map<String, dynamic> json) => RiwayatBelanja(
    id: (json['id'] as num).toInt(),
    waktu: DateTime.parse(json['waktu'] as String),
    item: (json['item'] as List)
        .map((e) => ItemBelanja.fromJson(e as Map<String, dynamic>))
        .toList(),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'waktu': waktu.toIso8601String(),
    'item': item.map((i) => i.toJson()).toList(),
  };
}
