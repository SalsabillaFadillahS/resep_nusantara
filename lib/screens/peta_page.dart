import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../config/api_config.dart';
import '../data/lokasi_store.dart';
import '../data/resep_store.dart';
import '../models/resep.dart';
import '../theme/app_theme.dart';
import '../widgets/gambar_resep.dart';
import '../widgets/resep_card.dart';

/// Halaman Peta Kuliner: menjelajah asal makanan Nusantara di peta
/// (OpenStreetMap lewat paket flutter_map, tanpa API key).
///
/// - Setiap titik = kota asal resep. Ketuk titik untuk melihat resepnya.
/// - Titik biru = lokasi pengguna (dari GPS atau kota yang dipilih).
/// - Daftar bawah = kuliner terdekat dari lokasi pengguna.
class PetaPage extends StatefulWidget {
  const PetaPage({super.key});

  @override
  State<PetaPage> createState() => _PetaPageState();
}

/// Satu titik di peta: satu kota dengan beberapa resep.
class _TitikKuliner {
  final String kota;
  final String provinsi;
  final LatLng posisi;
  final List<Resep> resep;
  _TitikKuliner(this.kota, this.provinsi, this.posisi, this.resep);
}

class _PetaPageState extends State<PetaPage> {
  static const _tengahIndonesia = LatLng(-2.5, 118.0);

  /// Batas wilayah Indonesia, dari Sabang (Aceh) sampai Merauke (Papua).
  static final _batasIndonesia = LatLngBounds(
    const LatLng(6.2, 94.8),
    const LatLng(-11.0, 141.1),
  );

  void _lihatSeluruhIndonesia() => _peta.fitCamera(
    CameraFit.bounds(
      bounds: _batasIndonesia,
      padding: const EdgeInsets.all(24),
    ),
  );
  static const _jarak = Distance();

  final _peta = MapController();
  String? _kategori; // null = semua kategori

  LatLng? get _posisiSaya {
    final l = LokasiStore.instance.lokasi;
    return l == null ? null : LatLng(l.lat, l.lon);
  }

  List<_TitikKuliner> _kelompokkan(List<Resep> semua) {
    final hasil = <String, _TitikKuliner>{};
    for (final r in semua) {
      if (!r.adaDiPeta) continue;
      if (_kategori != null && r.kategori != _kategori) continue;
      final kunci = '${r.lat},${r.lon}';
      hasil
          .putIfAbsent(
            kunci,
            () => _TitikKuliner(
              r.kotaAsal ?? r.asal,
              r.provinsi,
              LatLng(r.lat!, r.lon!),
              [],
            ),
          )
          .resep
          .add(r);
    }
    return hasil.values.toList();
  }

  /// Jarak (km) dari lokasi pengguna, atau null jika lokasi belum ada.
  double? _jarakKm(LatLng titik) {
    final saya = _posisiSaya;
    if (saya == null) return null;
    return _jarak.as(LengthUnit.Kilometer, saya, titik);
  }

  String _teksJarak(double? km) {
    if (km == null) return '';
    if (km < 1) return 'kurang dari 1 km';
    return '${km.round()} km';
  }

  Future<void> _keLokasiSaya() async {
    final store = LokasiStore.instance;
    if (store.lokasi == null || !store.lokasi!.dariGps) {
      await store.gunakanGps();
    }
    final saya = _posisiSaya;
    if (!mounted) return;
    if (saya == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(store.pesanGalat ?? 'Lokasi belum tersedia.')),
      );
      return;
    }
    _peta.move(saya, 9);
  }

  void _bukaTitik(_TitikKuliner titik) {
    _peta.move(titik.posisi, 8);
    final km = _jarakKm(titik.posisi);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: AppColors.latar,
      builder: (context) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.5,
        minChildSize: 0.3,
        maxChildSize: 0.9,
        builder: (context, scroll) => ListView(
          controller: scroll,
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          children: [
            Text(
              'Kuliner khas ${titik.kota}',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: AppColors.teks,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              [
                titik.provinsi,
                '${titik.resep.length} resep',
                if (km != null) '${_teksJarak(km)} dari lokasimu',
              ].join(' • '),
              style: const TextStyle(color: AppColors.teksRedup),
            ),
            const SizedBox(height: 12),
            ...titik.resep.map(
              (r) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: SizedBox(height: 100, child: ResepCard(resep: r)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Peta Kuliner'),
        actions: [
          IconButton(
            tooltip: 'Ke lokasiku',
            onPressed: _keLokasiSaya,
            icon: const Icon(Icons.my_location),
          ),
          IconButton(
            tooltip: 'Lihat seluruh Indonesia',
            onPressed: _lihatSeluruhIndonesia,
            icon: const Icon(Icons.public),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: Listenable.merge([
          ResepStore.instance,
          LokasiStore.instance,
        ]),
        builder: (context, _) {
          final semua = ResepStore.instance.semua;
          final titik = _kelompokkan(semua);
          final saya = _posisiSaya;
          final kategori = ResepStore.instance.kategori;

          // Urutkan titik dari yang paling dekat dengan pengguna.
          final terdekat = [...titik];
          if (saya != null) {
            terdekat.sort(
              (a, b) => _jarakKm(a.posisi)!.compareTo(_jarakKm(b.posisi)!),
            );
          }

          return Column(
            children: [
              // Filter kategori
              SizedBox(
                height: 52,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  children: [
                    _chip(
                      'Semua',
                      _kategori == null,
                      () => setState(() => _kategori = null),
                    ),
                    ...kategori.map(
                      (k) => _chip(
                        k,
                        _kategori == k,
                        () => setState(() => _kategori = k),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: FlutterMap(
                  mapController: _peta,
                  options: MapOptions(
                    initialCenter: saya ?? _tengahIndonesia,
                    initialZoom: saya != null ? 7 : 4.3,
                    initialCameraFit: saya == null
                        ? CameraFit.bounds(
                            bounds: _batasIndonesia,
                            padding: const EdgeInsets.all(24),
                          )
                        : null,
                    minZoom: 3,
                    maxZoom: 17,
                  ),
                  children: [
                    TileLayer(
                      urlTemplate: ApiConfig.urlTilePeta,
                      userAgentPackageName: 'com.example.resep_nusantara',
                    ),
                    MarkerLayer(
                      markers: [
                        ...titik.map(
                          (t) => Marker(
                            point: t.posisi,
                            // Kotak 80x80 berpusat tepat di koordinat:
                            // lingkaran foto di tengah, nama kota di bawahnya.
                            width: 80,
                            height: 80,
                            child: _PenandaKuliner(
                              titik: t,
                              onTap: () => _bukaTitik(t),
                            ),
                          ),
                        ),
                        if (saya != null)
                          Marker(
                            point: saya,
                            width: 26,
                            height: 26,
                            child: const _PenandaSaya(),
                          ),
                      ],
                    ),
                    // Atribusi wajib sesuai aturan OpenStreetMap.
                    Align(
                      alignment: Alignment.bottomLeft,
                      child: Container(
                        margin: const EdgeInsets.all(6),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        color: Colors.white70,
                        child: const Text(
                          '© OpenStreetMap contributors',
                          style: TextStyle(fontSize: 10),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              _DaftarTerdekat(
                titik: terdekat,
                adaLokasi: saya != null,
                namaLokasi: LokasiStore.instance.lokasi?.nama,
                teksJarak: (t) => _teksJarak(_jarakKm(t.posisi)),
                onPilih: _bukaTitik,
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _chip(String label, bool aktif, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: aktif,
        onSelected: (_) => onTap(),
        selectedColor: AppColors.primer.withAlpha(40),
        labelStyle: TextStyle(
          color: aktif ? AppColors.primer : AppColors.teks,
          fontWeight: aktif ? FontWeight.w700 : FontWeight.w500,
        ),
      ),
    );
  }
}

/// Penanda kota: foto salah satu resep + jumlah resep + nama kota.
class _PenandaKuliner extends StatelessWidget {
  final _TitikKuliner titik;
  final VoidCallback onTap;
  const _PenandaKuliner({required this.titik, required this.onTap});

  @override
  Widget build(BuildContext context) {
    // Saat peta diperkecil, penanda ikut mengecil dan nama kota disembunyikan
    // supaya tidak saling menumpuk.
    final zoom = MapCamera.maybeOf(context)?.zoom ?? 7;
    final kecil = zoom < 6.5;
    final ukuran = kecil ? 28.0 : 44.0;
    final lingkaran = Badge(
      isLabelVisible: titik.resep.length > 1,
      label: Text('${titik.resep.length}'),
      backgroundColor: AppColors.sekunder,
      child: Container(
        width: ukuran,
        height: ukuran,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.primer, width: kecil ? 2 : 3),
          boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 4)],
        ),
        child: ClipOval(
          child: GambarResep(
            resep: titik.resep.first,
            ukuranIkon: kecil ? 14 : 20,
            lebar: ukuran,
            tinggi: ukuran,
          ),
        ),
      ),
    );

    return GestureDetector(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Pusat lingkaran = titik koordinat kota.
          Center(child: lingkaran),
          if (!kecil)
            Positioned(
              top: 40 + ukuran / 2 + 2,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 5,
                    vertical: 1,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    titik.kota,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: AppColors.teks,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Titik biru lokasi pengguna.
class _PenandaSaya extends StatelessWidget {
  const _PenandaSaya();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.blue,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 4),
        boxShadow: [
          BoxShadow(color: Colors.blue.withAlpha(90), blurRadius: 10),
        ],
      ),
    );
  }
}

/// Daftar horizontal kuliner terdekat dari lokasi pengguna.
class _DaftarTerdekat extends StatelessWidget {
  final List<_TitikKuliner> titik;
  final bool adaLokasi;
  final String? namaLokasi;
  final String Function(_TitikKuliner) teksJarak;
  final void Function(_TitikKuliner) onPilih;

  const _DaftarTerdekat({
    required this.titik,
    required this.adaLokasi,
    required this.namaLokasi,
    required this.teksJarak,
    required this.onPilih,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.latar,
      padding: const EdgeInsets.only(top: 10, bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              adaLokasi
                  ? 'Kuliner terdekat dari ${namaLokasi ?? 'lokasimu'}'
                  : 'Jelajahi kuliner Nusantara',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppColors.teks,
              ),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 76,
            child: titik.isEmpty
                ? const Center(
                    child: Text(
                      'Tidak ada resep untuk kategori ini.',
                      style: TextStyle(color: AppColors.teksRedup),
                    ),
                  )
                : ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: titik.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 10),
                    itemBuilder: (context, i) {
                      final t = titik[i];
                      final jarak = teksJarak(t);
                      return Material(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () => onPilih(t),
                          child: SizedBox(
                            width: 220,
                            child: Row(
                              children: [
                                GambarResep(
                                  resep: t.resep.first,
                                  lebar: 76,
                                  tinggi: 76,
                                  ukuranIkon: 28,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        t.kota,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w800,
                                          color: AppColors.teks,
                                        ),
                                      ),
                                      Text(
                                        t.resep.map((r) => r.nama).join(', '),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: AppColors.teksRedup,
                                        ),
                                      ),
                                      if (jarak.isNotEmpty)
                                        Text(
                                          jarak,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.primer,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
