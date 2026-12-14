import 'package:flutter/material.dart';

import 'data/akun_store.dart';
import 'data/belanja_store.dart';
import 'data/lokasi_store.dart';
import 'data/penyimpanan.dart';
import 'data/pengingat_store.dart';
import 'data/resep_store.dart';
import 'models/resep.dart';
import 'navigasi.dart';
import 'screens/belanja_page.dart';
import 'screens/daftar_resep_page.dart';
import 'screens/detail_page.dart';
import 'screens/login_page.dart';
import 'screens/main_shell.dart';
import 'screens/pengaturan_page.dart';
import 'screens/peta_page.dart';
import 'services/gambar_service.dart';
import 'services/notifikasi_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Penyimpanan lokal dan notifikasi
  await Penyimpanan.init();
  AkunStore.instance.muat();
  GambarService.instance.muatCache();
  await NotifikasiService.instance.init(onTap: bukaDariNotifikasi);

  // 2. Data tersimpan ditampilkan dulu agar aplikasi cepat terbuka
  await ResepStore.instance.muatAwal();
  PengingatStore.instance.muat();
  BelanjaStore.instance.muat();
  LokasiStore.instance.muatTersimpan();

  runApp(const ResepApp());

  // 3. Setelah tampil, ambil data terbaru dari internet (API resep & cuaca)
  ResepStore.instance.muat();
  if (LokasiStore.instance.lokasi != null) {
    LokasiStore.instance.segarkan();
  }
}

class ResepApp extends StatelessWidget {
  const ResepApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,
      debugShowCheckedModeBanner: false,
      title: 'Resep Nusantara',
      theme: AppTheme.terang,
      // Belum login → halaman masuk dulu.
      initialRoute: AkunStore.instance.sudahMasuk ? '/' : '/login',
      routes: {
        // Halaman utama dengan BottomNavigationBar (5 tab)
        '/': (context) => const MainShell(),
        // Halaman masuk / daftar akun
        '/login': (context) => const LoginPage(),
        // Daftar resep per kategori (argumen: nama kategori)
        '/daftar': (context) {
          final kategori =
              ModalRoute.of(context)!.settings.arguments as String?;
          return DaftarResepPage(kategori: kategori);
        },
        // Detail resep (argumen: objek Resep)
        '/detail': (context) {
          final resep = ModalRoute.of(context)!.settings.arguments as Resep;
          return DetailPage(resep: resep);
        },
        // UAS: halaman baru
        '/belanja': (context) => const BelanjaPage(),
        '/pengaturan': (context) => const PengaturanPage(),
        '/peta': (context) => const PetaPage(),
      },
    );
  }
}
