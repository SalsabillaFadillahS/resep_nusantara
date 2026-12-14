# Resep Nusantara 2.0 (UAS)

Lanjutan proyek UTS "Resep Nusantara". Versi UAS menambahkan **data dinamis dari API**,
**lokasi dinamis (GPS / pilih kota)**, **cuaca real-time dan rekomendasi resep sesuai cuaca**,
**notifikasi** (otomatis, terjadwal, harian, dan timer), serta halaman-halaman baru.

## Ringkasan perubahan UTS → UAS

| Aspek | UTS | UAS |
| --- | --- | --- |
| Sumber data | File JSON lokal (10 resep) | API (JSON di GitHub) + cache offline + data bawaan cadangan (26 resep) |
| Lokasi | Tidak ada | GPS (geolocator) + reverse geocoding (BigDataCloud) atau pilih kota manual |
| Cuaca | Tidak ada | Open-Meteo: suhu, kondisi, kelembapan, angin, prakiraan 5 hari |
| Rekomendasi | Populer & terbaru | + sesuai cuaca (hujan/panas/sejuk/cerah) + khas provinsi pengguna |
| Notifikasi | Tidak ada | Cuaca otomatis, jadwal masak, pengingat pagi harian, timer masak |
| Favorit | Hilang saat aplikasi ditutup | Tersimpan permanen (shared_preferences) |
| Halaman | 4 | 8 (Beranda, Jelajah, Detail, Favorit, **Sekitarku, Jadwal Masak, Daftar Belanja, Pengaturan**) |
| Navigasi bawah | 3 tab | 5 tab |

## Struktur folder

```
lib/
├─ main.dart                 # inisialisasi, routes
├─ navigasi.dart             # navigator global, tab aktif, buka halaman dari notifikasi
├─ config/api_config.dart    # URL API resep, cuaca, nama lokasi
├─ data/
│  ├─ penyimpanan.dart       # shared_preferences
│  ├─ resep_repository.dart  # API → cache → data bawaan
│  ├─ resep_store.dart       # data resep, favorit permanen, rekomendasi
│  ├─ lokasi_store.dart      # lokasi + cuaca + notifikasi cuaca otomatis
│  ├─ pengingat_store.dart   # jadwal masak + timer
│  ├─ belanja_store.dart     # daftar belanja
│  └─ data_wilayah.dart      # daftar kota, pulau, normalisasi nama provinsi
├─ models/                   # resep, cuaca, lokasi, pengingat, item_belanja
├─ services/                 # notifikasi, lokasi (GPS), cuaca (Open-Meteo)
├─ screens/                  # 8 halaman
├─ theme/app_theme.dart
├─ utils/format.dart         # format tanggal & jam Indonesia
└─ widgets/                  # resep_card, kartu_cuaca
assets/data/resep.json       # data bawaan (cadangan offline)
api/resep.json               # file yang diunggah ke GitHub sebagai API
android_config/              # potongan konfigurasi Android
```

## Cara memasang di Android Studio

1. **Buat proyek baru** (lebih aman daripada menimpa proyek UTS):
   `flutter create resep_nusantara`, lalu buka di Android Studio.
2. **Salin** folder `lib/`, `assets/`, dan `test/` dari zip ini ke proyek tersebut (timpa yang lama).
3. **Ganti `pubspec.yaml`** dengan file `pubspec.yaml` dari zip ini, lalu klik **Pub get**
   (atau jalankan `flutter pub get`).
4. **AndroidManifest**: buka `android/app/src/main/AndroidManifest.xml`, lalu tempel bagian (A) dan (B)
   dari `android_config/AndroidManifest_tambahan.xml` sesuai petunjuk di file itu.
5. **Gradle**: ikuti `android_config/build_gradle_tambahan.txt` untuk `android/app/build.gradle.kts`.
6. Jalankan di emulator atau HP: `flutter run`.

## Mengaktifkan API resep (data dinamis)

1. Buat repositori **publik** di GitHub bernama `resep-nusantara-api`.
2. Unggah file `api/resep.json` ke repositori itu (cabang `main`).
3. Buka `lib/config/api_config.dart`, ganti `GANTI_USERNAME` dengan username GitHub-mu.
4. Uji URL di browser:
   `https://raw.githubusercontent.com/USERNAME/resep-nusantara-api/main/resep.json`
5. Untuk membuktikan data dinamis: tambah atau ubah resep di GitHub, lalu tarik layar Beranda ke bawah
   (data baru muncul tanpa membangun ulang aplikasi; cache GitHub bisa butuh beberapa menit).

Selama URL belum diatur atau tidak ada internet, aplikasi tetap jalan memakai data tersimpan / bawaan
dan menampilkan keterangan "Mode offline".

## Menguji fitur di emulator

- **Lokasi**: di emulator, buka `...` (Extended Controls) → *Location*, isi koordinat (misal Malang
  -7.9666, 112.6326), klik *Set Location*. Atau pakai tombol **Pilih kota**.
- **Notifikasi**: Pengaturan → *Kirim notifikasi uji*. Untuk jadwal, buat jadwal 1–2 menit dari sekarang.
- **Mode offline**: matikan internet emulator, lalu buka ulang aplikasi.

## Sumber data

- Resep: file JSON milik sendiri di GitHub.
- Cuaca: [Open-Meteo](https://open-meteo.com) (gratis, tanpa API key).
- Nama lokasi: [BigDataCloud reverse geocoding](https://www.bigdatacloud.com) (gratis, tanpa API key).
