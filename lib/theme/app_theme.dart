import 'package:flutter/material.dart';

/// Palet warna aplikasi: hangat dan mengingatkan pada dapur rumah.
class AppColors {
  static const Color primer = Color(0xFFC4511F); // terakota
  static const Color sekunder = Color(0xFF2E7D32); // hijau daun
  static const Color latar = Color(0xFFFFF8F0); // krem
  static const Color teks = Color(0xFF3E2723); // cokelat tua
  static const Color teksRedup = Color(0xFF8D6E63); // cokelat muda
}

/// Ikon dan warna khas untuk setiap kategori resep.
class KategoriInfo {
  final IconData ikon;
  final Color warna;
  const KategoriInfo(this.ikon, this.warna);
}

KategoriInfo infoKategori(String kategori) {
  switch (kategori) {
    case 'Makanan Utama':
      return const KategoriInfo(Icons.rice_bowl, Color(0xFFC4511F));
    case 'Sup & Soto':
      return const KategoriInfo(Icons.soup_kitchen, Color(0xFF2E7D32));
    case 'Camilan':
      return const KategoriInfo(Icons.cookie, Color(0xFFF9A825));
    case 'Minuman':
      return const KategoriInfo(Icons.local_cafe, Color(0xFF00838F));
    default:
      return const KategoriInfo(Icons.restaurant, Color(0xFF6D4C41));
  }
}

class AppTheme {
  static ThemeData get terang {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primer),
      scaffoldBackgroundColor: AppColors.latar,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.latar,
        surfaceTintColor: Colors.transparent,
        foregroundColor: AppColors.teks,
        elevation: 0,
        titleTextStyle: TextStyle(
          color: AppColors.teks,
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: Colors.white,
        selectedItemColor: AppColors.primer,
        unselectedItemColor: AppColors.teksRedup,
        type: BottomNavigationBarType.fixed,
      ),
    );
  }
}
