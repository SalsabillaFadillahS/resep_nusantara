import 'package:flutter/material.dart';

import '../data/resep_store.dart';
import '../models/resep.dart';
import '../theme/app_theme.dart';
import 'gambar_resep.dart';

/// Kartu satu resep: ikon kategori, judul, info singkat, dan tombol favorit.
class ResepCard extends StatelessWidget {
  final Resep resep;
  const ResepCard({super.key, required this.resep});

  @override
  Widget build(BuildContext context) {
    final store = ResepStore.instance;

    return Card(
      elevation: 1,
      margin: EdgeInsets.zero,
      color: Colors.white,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: () => Navigator.pushNamed(context, '/detail', arguments: resep),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              GambarResep(
                resep: resep,
                lebar: 72,
                tinggi: 72,
                sudut: BorderRadius.circular(14),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      resep.nama,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.teks,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${resep.kategori} • ${resep.asal}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.teksRedup,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(
                          Icons.schedule,
                          size: 14,
                          color: AppColors.teksRedup,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${resep.durasiMenit} menit',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.teksRedup,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              ListenableBuilder(
                listenable: store,
                builder: (context, _) {
                  final favorit = store.apakahFavorit(resep.id);
                  return IconButton(
                    onPressed: () => store.toggleFavorit(resep.id),
                    icon: Icon(
                      favorit ? Icons.favorite : Icons.favorite_border,
                      color: AppColors.primer,
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Daftar kartu resep yang responsif: satu kolom di layar sempit,
/// dua kolom atau lebih di layar lebar (tablet / landscape).
class ResepGrid extends StatelessWidget {
  final List<Resep> daftar;
  const ResepGrid({super.key, required this.daftar});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 480,
        mainAxisExtent: 100,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
      ),
      itemCount: daftar.length,
      itemBuilder: (context, index) => ResepCard(resep: daftar[index]),
    );
  }
}
