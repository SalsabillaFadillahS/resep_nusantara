/// Fungsi bantu format tanggal dan jam dalam Bahasa Indonesia
/// (tanpa paket tambahan).
const _namaHari = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
const _namaHariPanjang = [
  'Senin',
  'Selasa',
  'Rabu',
  'Kamis',
  'Jumat',
  'Sabtu',
  'Minggu',
];
const _namaBulan = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'Mei',
  'Jun',
  'Jul',
  'Agu',
  'Sep',
  'Okt',
  'Nov',
  'Des',
];

String duaDigit(int n) => n.toString().padLeft(2, '0');

/// Contoh: 16:05
String formatJam(DateTime w) => '${duaDigit(w.hour)}:${duaDigit(w.minute)}';

/// Contoh: Sab, 21 Nov 2026
String formatTanggal(DateTime w) =>
    '${_namaHari[w.weekday - 1]}, ${w.day} ${_namaBulan[w.month - 1]} ${w.year}';

/// Contoh: Sab, 21 Nov 2026 • 16:05
String formatTanggalJam(DateTime w) => '${formatTanggal(w)} • ${formatJam(w)}';

/// Contoh: Sabtu
String namaHari(DateTime w) => _namaHariPanjang[w.weekday - 1];

/// Nama hari pendek untuk prakiraan cuaca: "Hari ini", "Besok", atau "Sen".
String labelHariPrakiraan(DateTime tanggal) {
  final sekarang = DateTime.now();
  final hariIni = DateTime(sekarang.year, sekarang.month, sekarang.day);
  final selisih = DateTime(
    tanggal.year,
    tanggal.month,
    tanggal.day,
  ).difference(hariIni).inDays;
  if (selisih == 0) return 'Hari ini';
  if (selisih == 1) return 'Besok';
  return _namaHari[tanggal.weekday - 1];
}

/// Sapaan sesuai jam.
String sapaanWaktu([DateTime? w]) {
  final jam = (w ?? DateTime.now()).hour;
  if (jam >= 4 && jam < 11) return 'Selamat pagi';
  if (jam >= 11 && jam < 15) return 'Selamat siang';
  if (jam >= 15 && jam < 18) return 'Selamat sore';
  return 'Selamat malam';
}

/// Contoh: 125000 -> "Rp125.000"
String formatRupiah(int nilai) {
  final teks = nilai.abs().toString();
  final buf = StringBuffer();
  for (var i = 0; i < teks.length; i++) {
    if (i > 0 && (teks.length - i) % 3 == 0) buf.write('.');
    buf.write(teks[i]);
  }
  return '${nilai < 0 ? '-' : ''}Rp$buf';
}

/// Contoh: Desember 2026
String formatBulanTahun(DateTime w) {
  const bulan = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];
  return '${bulan[w.month - 1]} ${w.year}';
}
