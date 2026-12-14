import 'package:flutter/material.dart';

import '../navigasi.dart';
import '../services/notifikasi_service.dart';
import 'beranda_page.dart';
import 'daftar_resep_page.dart';
import 'favorit_page.dart';
import 'pengingat_page.dart';
import 'sekitarku_page.dart';

/// Kerangka utama aplikasi: lima tab yang dipilih lewat BottomNavigationBar.
/// UAS: ditambah tab Sekitarku dan Jadwal.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  @override
  void initState() {
    super.initState();
    // Jika aplikasi dibuka dengan mengetuk notifikasi, buka halaman tujuannya.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final payload = NotifikasiService.instance.payloadAwal;
      if (payload != null) {
        NotifikasiService.instance.payloadAwal = null;
        bukaDariNotifikasi(payload);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    const halaman = <Widget>[
      BerandaPage(),
      DaftarResepPage(),
      SekitarkuPage(),
      PengingatPage(),
      FavoritPage(),
    ];

    return ValueListenableBuilder<int>(
      valueListenable: tabAktif,
      builder: (context, indeks, _) => Scaffold(
        // IndexedStack menjaga state tiap tab saat berpindah.
        body: IndexedStack(index: indeks, children: halaman),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: indeks,
          onTap: (i) => tabAktif.value = i,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home),
              label: 'Beranda',
            ),
            BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Jelajah'),
            BottomNavigationBarItem(
              icon: Icon(Icons.near_me_outlined),
              activeIcon: Icon(Icons.near_me),
              label: 'Sekitarku',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.alarm_outlined),
              activeIcon: Icon(Icons.alarm),
              label: 'Jadwal',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.favorite_border),
              activeIcon: Icon(Icons.favorite),
              label: 'Favorit',
            ),
          ],
        ),
      ),
    );
  }
}
