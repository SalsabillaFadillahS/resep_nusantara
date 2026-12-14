import '../data/akun_store.dart';

import 'package:flutter/material.dart';

import '../data/belanja_store.dart';
import '../data/lokasi_store.dart';
import '../data/resep_repository.dart';
import '../data/resep_store.dart';
import '../models/resep.dart';
import '../navigasi.dart';
import '../theme/app_theme.dart';
import '../widgets/gambar_resep.dart';
import '../utils/format.dart';
import '../widgets/kartu_cuaca.dart';
import '../widgets/resep_card.dart';

/// Halaman 1: Beranda.
/// Sapaan, kartu cuaca (UAS), pencarian, kategori, resep populer,
/// dan resep terbaru. Tarik ke bawah untuk memuat ulang data dari API.
class BerandaPage extends StatelessWidget {
  const BerandaPage({super.key});

  Future<void> _segarkan() async {
    final lokasi = LokasiStore.instance;
    await Future.wait([
      ResepStore.instance.muat(),
      if (lokasi.lokasi != null) lokasi.segarkan(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final store = ResepStore.instance;

    return Scaffold(
      body: SafeArea(
        child: ListenableBuilder(
          listenable: store,
          builder: (context, _) => RefreshIndicator(
            color: AppColors.primer,
            onRefresh: _segarkan,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.only(bottom: 24),
              children: [
                // Sapaan + tombol daftar belanja dan pengaturan
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 8, 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${sapaanWaktu()}${_nama()} 👋',
                              style: const TextStyle(
                                fontSize: 15,
                                color: AppColors.teksRedup,
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Mau masak apa hari ini?',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                                color: AppColors.teks,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Peta Kuliner',
                        onPressed: () => Navigator.pushNamed(context, '/peta'),
                        icon: const Icon(
                          Icons.map_outlined,
                          color: AppColors.teks,
                        ),
                      ),
                      const _TombolBelanja(),
                      IconButton(
                        tooltip: 'Pengaturan',
                        onPressed: () =>
                            Navigator.pushNamed(context, '/pengaturan'),
                        icon: const Icon(
                          Icons.settings_outlined,
                          color: AppColors.teks,
                        ),
                      ),
                    ],
                  ),
                ),

                // Status data (offline / memuat)
                _StatusData(store: store),

                // Kartu cuaca (UAS)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                  child: KartuCuacaRingkas(
                    onTap: () => tabAktif.value = TabIndeks.sekitarku,
                  ),
                ),

                // Kolom pencarian: mengetuk membuka tab Jelajah
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                  child: TextField(
                    readOnly: true,
                    onTap: () => tabAktif.value = TabIndeks.jelajah,
                    decoration: InputDecoration(
                      hintText: 'Cari nama, daerah, atau bahan',
                      prefixIcon: const Icon(
                        Icons.search,
                        color: AppColors.primer,
                      ),
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(vertical: 0),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(28),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),

                // Kategori
                const _JudulBagian('Kategori'),
                SizedBox(
                  height: 96,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    children: store.kategori
                        .map((k) => _KategoriItem(nama: k))
                        .toList(),
                  ),
                ),

                // Resep populer
                const _JudulBagian('Resep populer'),
                SizedBox(
                  height: 170,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: store.populer.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 12),
                    itemBuilder: (context, i) =>
                        _KartuPopuler(resep: store.populer[i]),
                  ),
                ),

                // Resep terbaru
                const _JudulBagian('Resep terbaru'),
                ...store.terbaru.map(
                  (r) => Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                    child: ResepCard(resep: r),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Ikon keranjang dengan jumlah bahan yang belum dibeli.
class _TombolBelanja extends StatelessWidget {
  const _TombolBelanja();

  @override
  Widget build(BuildContext context) {
    final belanja = BelanjaStore.instance;
    return ListenableBuilder(
      listenable: belanja,
      builder: (context, _) => IconButton(
        tooltip: 'Daftar belanja',
        onPressed: () => Navigator.pushNamed(context, '/belanja'),
        icon: Badge(
          isLabelVisible: belanja.jumlahBelum > 0,
          label: Text('${belanja.jumlahBelum}'),
          child: const Icon(
            Icons.shopping_basket_outlined,
            color: AppColors.teks,
          ),
        ),
      ),
    );
  }
}

/// Info asal data: dari server, cache (offline), atau data bawaan.
class _StatusData extends StatelessWidget {
  final ResepStore store;
  const _StatusData({required this.store});

  @override
  Widget build(BuildContext context) {
    if (store.sedangMemuat) {
      return const Padding(
        padding: EdgeInsets.symmetric(horizontal: 16),
        child: LinearProgressIndicator(minHeight: 3),
      );
    }
    if (store.sumber == SumberData.api) return const SizedBox.shrink();

    final teks = store.sumber == SumberData.cache
        ? 'Mode offline: menampilkan data tersimpan'
              '${store.waktuData != null ? ' (${formatTanggalJam(store.waktuData!)})' : ''}.'
        : 'Menampilkan data bawaan aplikasi.';
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
      child: Material(
        color: const Color(0xFFFFE9D6),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 4, 4, 4),
          child: Row(
            children: [
              const Icon(Icons.cloud_off, size: 18, color: AppColors.primer),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  teks,
                  style: const TextStyle(fontSize: 12, color: AppColors.teks),
                ),
              ),
              TextButton(onPressed: store.muat, child: const Text('Coba lagi')),
            ],
          ),
        ),
      ),
    );
  }
}

class _JudulBagian extends StatelessWidget {
  final String teks;
  const _JudulBagian(this.teks);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
      child: Text(
        teks,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w800,
          color: AppColors.teks,
        ),
      ),
    );
  }
}

class _KategoriItem extends StatelessWidget {
  final String nama;
  const _KategoriItem({required this.nama});

  @override
  Widget build(BuildContext context) {
    final info = infoKategori(nama);
    return Padding(
      padding: const EdgeInsets.only(right: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => Navigator.pushNamed(context, '/daftar', arguments: nama),
        child: SizedBox(
          width: 84,
          child: Column(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: info.warna.withAlpha(40),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(info.ikon, color: info.warna, size: 30),
              ),
              const SizedBox(height: 6),
              Text(
                nama,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.teks,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Kartu kecil untuk daftar horizontal resep populer.
class _KartuPopuler extends StatelessWidget {
  final Resep resep;
  const _KartuPopuler({required this.resep});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 150,
      child: Card(
        margin: EdgeInsets.zero,
        color: Colors.white,
        elevation: 1,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: InkWell(
          onTap: () =>
              Navigator.pushNamed(context, '/detail', arguments: resep),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GambarResep(
                resep: resep,
                tinggi: 84,
                lebar: double.infinity,
                ukuranIkon: 42,
              ),
              Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      resep.nama,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: AppColors.teks,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${resep.durasiMenit} menit • ${resep.asal}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.teksRedup,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Nama depan pengguna untuk sapaan, misalnya ", Salsa".
String _nama() {
  final akun = AkunStore.instance.aktif;
  return akun == null ? '' : ', ${akun.namaDepan}';
}
