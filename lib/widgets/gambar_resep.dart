import 'package:flutter/material.dart';

import '../config/api_config.dart';
import '../models/resep.dart';
import '../services/gambar_service.dart';
import '../theme/app_theme.dart';

/// Foto resep dari API Wikipedia. Selama foto dimuat, atau jika tidak ada
/// internet / foto tidak ditemukan, yang tampil adalah ikon kategori
/// seperti sebelumnya.
class GambarResep extends StatelessWidget {
  final Resep resep;
  final double ukuranIkon;
  final double? lebar;
  final double? tinggi;
  final BorderRadius? sudut;

  /// Warna ikon putih di atas latar warna kategori (untuk header Detail).
  final bool ikonTerang;

  const GambarResep({
    super.key,
    required this.resep,
    this.ukuranIkon = 36,
    this.lebar,
    this.tinggi,
    this.sudut,
    this.ikonTerang = false,
  });

  @override
  Widget build(BuildContext context) {
    final info = infoKategori(resep.kategori);

    final cadangan = Container(
      width: lebar,
      height: tinggi,
      color: ikonTerang ? info.warna : info.warna.withAlpha(40),
      alignment: Alignment.center,
      child: Icon(
        info.ikon,
        size: ukuranIkon,
        color: ikonTerang ? Colors.white.withAlpha(220) : info.warna,
      ),
    );

    final isi = ListenableBuilder(
      listenable: GambarService.instance,
      builder: (context, _) {
        final url = GambarService.instance.urlUntuk(resep);
        if (url == null) return cadangan;
        // Foto didekode seukuran tampilannya saja supaya hemat memori.
        final dpr = MediaQuery.devicePixelRatioOf(context);
        final lebarPiksel = (lebar != null && lebar!.isFinite)
            ? (lebar! * dpr).round()
            : null;
        return Image.network(
          url,
          width: lebar,
          height: tinggi,
          fit: BoxFit.cover,
          cacheWidth: lebarPiksel,
          headers: ApiConfig.headerWikimedia,
          frameBuilder: (context, child, frame, sinkron) {
            if (sinkron) return child;
            // Foto muncul perlahan setelah selesai dimuat.
            return Stack(
              fit: StackFit.passthrough,
              children: [
                cadangan,
                AnimatedOpacity(
                  opacity: frame == null ? 0 : 1,
                  duration: const Duration(milliseconds: 300),
                  child: child,
                ),
              ],
            );
          },
          errorBuilder: (context, error, stack) => cadangan,
        );
      },
    );

    if (sudut == null) return isi;
    return ClipRRect(borderRadius: sudut!, child: isi);
  }
}
