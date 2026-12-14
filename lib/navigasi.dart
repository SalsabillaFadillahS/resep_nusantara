import 'package:flutter/material.dart';

import 'data/akun_store.dart';
import 'data/resep_store.dart';

/// Kunci navigator global, dipakai untuk membuka halaman dari notifikasi.
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

/// Indeks tab yang aktif di BottomNavigationBar.
/// 0 Beranda, 1 Jelajah, 2 Sekitarku, 3 Jadwal, 4 Favorit.
final ValueNotifier<int> tabAktif = ValueNotifier<int>(0);

class TabIndeks {
  static const beranda = 0;
  static const jelajah = 1;
  static const sekitarku = 2;
  static const jadwal = 3;
  static const favorit = 4;
}

/// Dipanggil ketika pengguna mengetuk notifikasi.
/// Payload "resep:5" membuka detail resep, "tab:sekitarku" membuka tab Sekitarku.
void bukaDariNotifikasi(String? payload) {
  final nav = navigatorKey.currentState;
  if (payload == null || nav == null) return;
  // Belum login: jangan buka halaman apa pun dari notifikasi.
  if (!AkunStore.instance.sudahMasuk) return;

  if (payload.startsWith('resep:')) {
    final id = int.tryParse(payload.substring(6));
    final resep = id == null ? null : ResepStore.instance.cariId(id);
    if (resep != null) nav.pushNamed('/detail', arguments: resep);
  } else if (payload == 'tab:sekitarku') {
    nav.popUntil((route) => route.isFirst);
    tabAktif.value = TabIndeks.sekitarku;
  }
}
