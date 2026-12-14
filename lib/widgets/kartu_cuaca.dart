import 'package:flutter/material.dart';

import '../data/lokasi_store.dart';
import '../models/cuaca.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';

/// Kartu cuaca ringkas untuk Beranda.
/// Menampilkan lokasi, suhu, kondisi, dan saran masak sesuai cuaca.
class KartuCuacaRingkas extends StatelessWidget {
  final VoidCallback onTap;
  const KartuCuacaRingkas({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final store = LokasiStore.instance;
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final cuaca = store.cuaca;
        final lokasi = store.lokasi;

        // Belum ada lokasi: ajak pengguna mengaktifkan lokasi.
        if (cuaca == null || lokasi == null) {
          final memuat = store.status == StatusLokasi.memuat;
          return Card(
            color: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const Icon(
                    Icons.location_on_outlined,
                    size: 36,
                    color: AppColors.primer,
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Aktifkan lokasi untuk rekomendasi resep '
                      'sesuai cuaca di daerahmu.',
                      style: TextStyle(color: AppColors.teks, height: 1.4),
                    ),
                  ),
                  const SizedBox(width: 8),
                  memuat
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(strokeWidth: 2.5),
                        )
                      : FilledButton(
                          onPressed: store.gunakanGps,
                          child: const Text('Aktifkan'),
                        ),
                ],
              ),
            ),
          );
        }

        final info = cuaca.info;
        return InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Ink(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [info.warna, info.warna.withAlpha(185)],
              ),
            ),
            child: Row(
              children: [
                Icon(info.ikon, size: 48, color: Colors.white),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${cuaca.suhu.round()}°C • ${info.label}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${lokasi.nama} • diperbarui ${formatJam(cuaca.diambil)}',
                        style: TextStyle(
                          color: Colors.white.withAlpha(225),
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        saranCuaca(cuaca.tagResep),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: Colors.white),
              ],
            ),
          ),
        );
      },
    );
  }
}
