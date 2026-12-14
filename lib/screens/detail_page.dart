import 'package:flutter/material.dart';

import '../data/belanja_store.dart';
import '../data/pengingat_store.dart';
import '../data/resep_store.dart';
import '../models/resep.dart';
import '../services/notifikasi_service.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../widgets/gambar_resep.dart';
import 'pengingat_page.dart';

/// Halaman 3: Detail resep (info singkat, deskripsi, bahan, dan langkah).
/// UAS: ditambah tombol daftar belanja, jadwal masak (notifikasi terjadwal),
/// timer masak, provinsi, dan label cuaca yang cocok.
class DetailPage extends StatelessWidget {
  final Resep resep;
  const DetailPage({super.key, required this.resep});

  @override
  Widget build(BuildContext context) {
    final info = infoKategori(resep.kategori);
    final store = ResepStore.instance;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 220,
            backgroundColor: info.warna,
            foregroundColor: Colors.white,
            actions: [
              ListenableBuilder(
                listenable: store,
                builder: (context, _) => IconButton(
                  onPressed: () => store.toggleFavorit(resep.id),
                  icon: Icon(
                    store.apakahFavorit(resep.id)
                        ? Icons.favorite
                        : Icons.favorite_border,
                  ),
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                resep.nama,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  shadows: [Shadow(blurRadius: 8, color: Colors.black87)],
                ),
              ),
              // Foto dari API Wikipedia + gradasi gelap agar judul terbaca.
              background: Stack(
                fit: StackFit.expand,
                children: [
                  GambarResep(resep: resep, ukuranIkon: 96, ikonTerang: true),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black38,
                          Colors.transparent,
                          Colors.black54,
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // Info singkat
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _infoChip(Icons.schedule, '${resep.durasiMenit} menit'),
                    _infoChip(Icons.people_outline, '${resep.porsi} porsi'),
                    _infoChip(Icons.bar_chart, resep.tingkat),
                    _infoChip(
                      Icons.place_outlined,
                      resep.provinsi == resep.asal
                          ? resep.asal
                          : '${resep.asal}, ${resep.provinsi}',
                    ),
                  ],
                ),
                if (resep.cuaca.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text(
                    'Cocok saat cuaca: ${resep.cuaca.join(', ')}',
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.teksRedup,
                    ),
                  ),
                ],
                const SizedBox(height: 16),

                // Aksi (UAS)
                _TombolAksi(resep: resep),
                const SizedBox(height: 12),
                _KartuTimer(resep: resep),
                const SizedBox(height: 16),
                Text(
                  resep.deskripsi,
                  style: const TextStyle(
                    fontSize: 15,
                    height: 1.5,
                    color: AppColors.teks,
                  ),
                ),
                const SizedBox(height: 24),

                // Bahan
                const _JudulBagian('Bahan-bahan'),
                if (resep.totalHarga > 0)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Text(
                      'Perkiraan belanja: ${formatRupiah(resep.totalHarga)}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: AppColors.primer,
                      ),
                    ),
                  ),
                ...resep.bahan.asMap().entries.map(
                  (e) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.check_circle_outline,
                          size: 20,
                          color: AppColors.sekunder,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            e.value,
                            style: const TextStyle(
                              fontSize: 15,
                              color: AppColors.teks,
                            ),
                          ),
                        ),
                        if (resep.hargaBahan(e.key) > 0) ...[
                          const SizedBox(width: 8),
                          Text(
                            formatRupiah(resep.hargaBahan(e.key)),
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.teksRedup,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Langkah
                const _JudulBagian('Langkah memasak'),
                ...List.generate(
                  resep.langkah.length,
                  (i) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CircleAvatar(
                          radius: 14,
                          backgroundColor: AppColors.primer,
                          child: Text(
                            '${i + 1}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            resep.langkah[i],
                            style: const TextStyle(
                              fontSize: 15,
                              height: 1.5,
                              color: AppColors.teks,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoChip(IconData ikon, String teks) {
    return Chip(
      avatar: Icon(ikon, size: 18, color: AppColors.primer),
      label: Text(teks),
      backgroundColor: Colors.white,
      side: BorderSide(color: AppColors.primer.withAlpha(60)),
    );
  }
}

class _JudulBagian extends StatelessWidget {
  final String teks;
  const _JudulBagian(this.teks);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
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

/// Tombol tambah ke daftar belanja dan jadwalkan masak.
class _TombolAksi extends StatelessWidget {
  final Resep resep;
  const _TombolAksi({required this.resep});

  Future<void> _tambahBelanja(BuildContext context) async {
    final jumlah = await BelanjaStore.instance.tambahDariResep(resep);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          jumlah == 0
              ? 'Semua bahan sudah ada di daftar belanja'
              : '$jumlah bahan ditambahkan ke daftar belanja',
        ),
        action: SnackBarAction(
          label: 'Lihat',
          onPressed: () => Navigator.pushNamed(context, '/belanja'),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => _tambahBelanja(context),
            icon: const Icon(Icons.add_shopping_cart),
            label: const Text('Belanja'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: FilledButton.icon(
            onPressed: () => tampilkanFormPengingat(context, resep: resep),
            icon: const Icon(Icons.alarm_add),
            label: const Text('Jadwalkan'),
          ),
        ),
      ],
    );
  }
}

/// Timer masak: notifikasi muncul ketika durasi memasak selesai.
class _KartuTimer extends StatelessWidget {
  final Resep resep;
  const _KartuTimer({required this.resep});

  Future<void> _mulai(BuildContext context) async {
    await NotifikasiService.instance.mintaIzin();
    final selesai = await PengingatStore.instance.mulaiTimer(resep);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Timer berjalan. Notifikasi muncul pukul ${formatJam(selesai)}.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = PengingatStore.instance;
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final selesai = store.timerUntuk(resep.id);
        return Card(
          margin: EdgeInsets.zero,
          elevation: 0,
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: AppColors.primer.withAlpha(60)),
          ),
          child: ListTile(
            leading: Icon(
              selesai == null ? Icons.timer_outlined : Icons.timer,
              color: AppColors.primer,
            ),
            title: Text(
              selesai == null
                  ? 'Timer masak ${resep.durasiMenit} menit'
                  : 'Timer berjalan',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            subtitle: Text(
              selesai == null
                  ? 'Dapatkan notifikasi saat masakan selesai'
                  : 'Selesai pukul ${formatJam(selesai)}',
            ),
            trailing: selesai == null
                ? TextButton(
                    onPressed: () => _mulai(context),
                    child: const Text('Mulai'),
                  )
                : TextButton(
                    onPressed: () => store.batalkanTimer(resep.id),
                    child: const Text('Batalkan'),
                  ),
          ),
        );
      },
    );
  }
}
