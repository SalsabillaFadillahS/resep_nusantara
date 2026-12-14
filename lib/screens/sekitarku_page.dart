import 'package:flutter/material.dart';

import '../data/data_wilayah.dart';
import '../data/lokasi_store.dart';
import '../data/resep_store.dart';
import '../models/cuaca.dart';
import '../models/lokasi.dart';
import '../models/resep.dart';
import '../services/notifikasi_service.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../widgets/resep_card.dart';

/// Halaman 5 (UAS): Sekitarku.
/// Lokasi dinamis (GPS atau pilih kota), cuaca saat ini dan prakiraan
/// 5 hari, rekomendasi resep sesuai cuaca, serta kuliner khas provinsi
/// pengguna. Rekomendasi juga bisa dikirim sebagai notifikasi.
class SekitarkuPage extends StatelessWidget {
  const SekitarkuPage({super.key});

  @override
  Widget build(BuildContext context) {
    final store = LokasiStore.instance;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sekitarku'),
        actions: [
          IconButton(
            tooltip: 'Peta Kuliner',
            onPressed: () => Navigator.pushNamed(context, '/peta'),
            icon: const Icon(Icons.map_outlined),
          ),
          IconButton(
            tooltip: 'Ganti lokasi',
            onPressed: () => _pilihLokasi(context),
            icon: const Icon(Icons.edit_location_alt_outlined),
          ),
          IconButton(
            tooltip: 'Perbarui',
            onPressed: store.segarkan,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: Listenable.merge([store, ResepStore.instance]),
        builder: (context, _) {
          final cuaca = store.cuaca;
          final lokasi = store.lokasi;

          if (cuaca == null || lokasi == null) {
            if (store.status == StatusLokasi.memuat) {
              return const Center(child: CircularProgressIndicator());
            }
            return _Awal(
              pesan: store.pesanGalat,
              onGps: store.gunakanGps,
              onPilih: () => _pilihLokasi(context),
            );
          }

          return RefreshIndicator(
            color: AppColors.primer,
            onRefresh: store.segarkan,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              children: [
                if (store.status == StatusLokasi.memuat)
                  const Padding(
                    padding: EdgeInsets.only(bottom: 8),
                    child: LinearProgressIndicator(minHeight: 3),
                  ),
                if (store.pesanGalat != null)
                  _Peringatan(pesan: store.pesanGalat!),
                _KartuCuacaBesar(lokasi: lokasi, cuaca: cuaca),
                const SizedBox(height: 12),
                // Pintasan ke Peta Kuliner
                Card(
                  color: Colors.white,
                  elevation: 0,
                  margin: EdgeInsets.zero,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 4,
                    ),
                    leading: const CircleAvatar(
                      backgroundColor: Color(0x22C4511F),
                      child: Icon(Icons.map, color: AppColors.primer),
                    ),
                    title: const Text(
                      'Jelajahi Peta Kuliner',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                    subtitle: Text(
                      'Cari makanan khas di sekitar ${lokasi.nama} dan seluruh Nusantara',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.pushNamed(context, '/peta'),
                  ),
                ),
                const SizedBox(height: 16),
                _Prakiraan(harian: cuaca.harian),
                const SizedBox(height: 8),
                _Rekomendasi(cuaca: cuaca),
                _KhasDaerah(lokasi: lokasi),
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: () => _kirimNotifikasi(context),
                  icon: const Icon(Icons.notifications_active_outlined),
                  label: const Text('Kirim rekomendasi ke notifikasi'),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Data cuaca: Open-Meteo.com • Nama lokasi: BigDataCloud',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 11, color: AppColors.teksRedup),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _kirimNotifikasi(BuildContext context) async {
    final izin = await NotifikasiService.instance.mintaIzin();
    final terkirim = await LokasiStore.instance.kirimNotifikasiRekomendasi();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          !izin
              ? 'Izin notifikasi belum diberikan.'
              : terkirim
              ? 'Notifikasi rekomendasi dikirim.'
              : 'Cuaca belum tersedia.',
        ),
      ),
    );
  }
}

/// Lembar pilihan lokasi: GPS atau daftar kota.
Future<void> _pilihLokasi(BuildContext context) {
  final store = LokasiStore.instance;
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    backgroundColor: AppColors.latar,
    builder: (context) => SafeArea(
      child: ListView(
        shrinkWrap: true,
        children: [
          ListTile(
            leading: const Icon(Icons.my_location, color: AppColors.primer),
            title: const Text(
              'Gunakan lokasi saya (GPS)',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            subtitle: const Text('Cuaca mengikuti posisi HP-mu'),
            onTap: () {
              Navigator.pop(context);
              store.gunakanGps();
            },
          ),
          const Divider(height: 1),
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Text(
              'Atau pilih kota',
              style: TextStyle(color: AppColors.teksRedup),
            ),
          ),
          ...daftarKota.map(
            (kota) => ListTile(
              leading: const Icon(Icons.location_city_outlined),
              title: Text(kota.nama),
              subtitle: Text(kota.provinsi),
              selected:
                  store.lokasi?.nama == kota.nama &&
                  !(store.lokasi?.dariGps ?? true),
              onTap: () {
                Navigator.pop(context);
                store.pilihKota(kota);
              },
            ),
          ),
        ],
      ),
    ),
  );
}

class _Awal extends StatelessWidget {
  final String? pesan;
  final VoidCallback onGps;
  final VoidCallback onPilih;
  const _Awal({this.pesan, required this.onGps, required this.onPilih});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.travel_explore, size: 72, color: AppColors.primer),
            const SizedBox(height: 16),
            const Text(
              'Temukan resep yang pas untuk cuaca dan daerahmu',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppColors.teks,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              pesan ?? 'Izinkan akses lokasi, atau pilih kotamu secara manual.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.teksRedup),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: onGps,
              icon: const Icon(Icons.my_location),
              label: const Text('Gunakan lokasi saya'),
            ),
            TextButton(onPressed: onPilih, child: const Text('Pilih kota')),
          ],
        ),
      ),
    );
  }
}

class _Peringatan extends StatelessWidget {
  final String pesan;
  const _Peringatan({required this.pesan});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFE9D6),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline, color: AppColors.primer, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              pesan,
              style: const TextStyle(fontSize: 13, color: AppColors.teks),
            ),
          ),
        ],
      ),
    );
  }
}

class _KartuCuacaBesar extends StatelessWidget {
  final Lokasi lokasi;
  final Cuaca cuaca;
  const _KartuCuacaBesar({required this.lokasi, required this.cuaca});

  @override
  Widget build(BuildContext context) {
    final info = cuaca.info;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [info.warna, info.warna.withAlpha(170)],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                lokasi.dariGps ? Icons.my_location : Icons.location_city,
                color: Colors.white,
                size: 18,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  lokasi.provinsi.isEmpty
                      ? lokasi.nama
                      : '${lokasi.nama}, ${lokasi.provinsi}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Text(
                '${cuaca.suhu.round()}°',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 64,
                  fontWeight: FontWeight.w300,
                  height: 1,
                ),
              ),
              const Spacer(),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Icon(info.ikon, color: Colors.white, size: 48),
                  const SizedBox(height: 4),
                  Text(
                    info.label,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 16,
            runSpacing: 8,
            children: [
              _detail(Icons.thermostat, 'Terasa ${cuaca.terasa.round()}°C'),
              _detail(Icons.water_drop_outlined, '${cuaca.kelembapan}%'),
              _detail(Icons.air, '${cuaca.angin.round()} km/j'),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            '${namaHari(cuaca.diambil)}, diperbarui pukul ${formatJam(cuaca.diambil)}',
            style: TextStyle(color: Colors.white.withAlpha(210), fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _detail(IconData ikon, String teks) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(ikon, size: 16, color: Colors.white),
      const SizedBox(width: 4),
      Text(teks, style: const TextStyle(color: Colors.white)),
    ],
  );
}

class _Prakiraan extends StatelessWidget {
  final List<CuacaHarian> harian;
  const _Prakiraan({required this.harian});

  @override
  Widget build(BuildContext context) {
    if (harian.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _Judul('Prakiraan 5 hari'),
        SizedBox(
          height: 128,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: harian.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (context, i) {
              final h = harian[i];
              final info = infoKondisi(h.kondisi);
              return Container(
                width: 84,
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      labelHariPrakiraan(h.tanggal),
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: AppColors.teks,
                        fontSize: 12,
                      ),
                    ),
                    Icon(info.ikon, color: info.warna, size: 28),
                    Text(
                      '${h.suhuMaks.round()}° / ${h.suhuMin.round()}°',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.teks,
                      ),
                    ),
                    Text(
                      h.peluangHujan == null
                          ? info.label
                          : '☔ ${h.peluangHujan}%',
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.teksRedup,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _Rekomendasi extends StatelessWidget {
  final Cuaca cuaca;
  const _Rekomendasi({required this.cuaca});

  @override
  Widget build(BuildContext context) {
    final daftar = ResepStore.instance.rekomendasiCuaca(cuaca.tagResep);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _Judul('Cocok untuk cuaca ini'),
        Text(
          saranCuaca(cuaca.tagResep),
          style: const TextStyle(color: AppColors.teksRedup),
        ),
        const SizedBox(height: 10),
        ..._daftarKartu(
          daftar.take(4).toList(),
          kosong: 'Belum ada resep untuk cuaca ini.',
        ),
      ],
    );
  }
}

class _KhasDaerah extends StatelessWidget {
  final Lokasi lokasi;
  const _KhasDaerah({required this.lokasi});

  @override
  Widget build(BuildContext context) {
    final store = ResepStore.instance;
    final provinsi = lokasi.provinsi;
    if (provinsi.isEmpty) return const SizedBox.shrink();

    final khas = store.khasProvinsi(provinsi);
    final pulau = pulauDari(provinsi);
    final tetangga = store.satuPulau(provinsi);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Judul('Kuliner khas $provinsi'),
        ..._daftarKartu(
          khas,
          kosong: 'Belum ada resep khas $provinsi di data kami.',
        ),
        if (khas.length < 2 && tetangga.isNotEmpty && pulau != null) ...[
          _Judul('Masih satu pulau ($pulau)'),
          ..._daftarKartu(tetangga.take(3).toList(), kosong: ''),
        ],
      ],
    );
  }
}

List<Widget> _daftarKartu(List<Resep> daftar, {required String kosong}) {
  if (daftar.isEmpty) {
    return [
      if (kosong.isNotEmpty)
        Text(kosong, style: const TextStyle(color: AppColors.teksRedup)),
    ];
  }
  return daftar
      .map(
        (r) => Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: ResepCard(resep: r),
        ),
      )
      .toList();
}

class _Judul extends StatelessWidget {
  final String teks;
  const _Judul(this.teks);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 12, bottom: 8),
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
