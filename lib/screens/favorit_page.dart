import 'package:flutter/material.dart';

import '../data/resep_store.dart';
import '../theme/app_theme.dart';
import '../widgets/resep_card.dart';

/// Halaman 4: Resep favorit yang ditandai pengguna.
class FavoritPage extends StatelessWidget {
  const FavoritPage({super.key});

  @override
  Widget build(BuildContext context) {
    final store = ResepStore.instance;

    return Scaffold(
      appBar: AppBar(title: const Text('Resep Favorit')),
      body: ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          final daftar = store.daftarFavorit;
          if (daftar.isEmpty) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.favorite_border,
                    size: 64,
                    color: AppColors.teksRedup,
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Belum ada resep favorit',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.teks,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Ketuk ikon hati pada resep untuk menyimpannya.',
                    style: TextStyle(color: AppColors.teksRedup),
                  ),
                ],
              ),
            );
          }
          return ResepGrid(daftar: daftar);
        },
      ),
    );
  }
}
