/// Satu jadwal masak yang akan dikirim sebagai notifikasi.
class Pengingat {
  /// Dipakai juga sebagai id notifikasi.
  final int id;
  final int resepId;
  final String namaResep;
  final DateTime waktu;
  final bool harian;
  final String catatan;

  const Pengingat({
    required this.id,
    required this.resepId,
    required this.namaResep,
    required this.waktu,
    required this.harian,
    this.catatan = '',
  });

  /// Jadwal sekali yang waktunya sudah lewat.
  bool get terlewat => !harian && waktu.isBefore(DateTime.now());

  /// Waktu notifikasi berikutnya (untuk pengurutan).
  DateTime get berikutnya {
    if (!harian) return waktu;
    final now = DateTime.now();
    var w = DateTime(now.year, now.month, now.day, waktu.hour, waktu.minute);
    if (!w.isAfter(now)) w = w.add(const Duration(days: 1));
    return w;
  }

  factory Pengingat.fromJson(Map<String, dynamic> json) => Pengingat(
    id: (json['id'] as num).toInt(),
    resepId: (json['resep_id'] as num).toInt(),
    namaResep: json['nama_resep'] as String,
    waktu: DateTime.parse(json['waktu'] as String),
    harian: json['harian'] as bool? ?? false,
    catatan: json['catatan'] as String? ?? '',
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'resep_id': resepId,
    'nama_resep': namaResep,
    'waktu': waktu.toIso8601String(),
    'harian': harian,
    'catatan': catatan,
  };
}
