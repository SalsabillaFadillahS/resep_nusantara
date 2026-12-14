import 'package:flutter/material.dart';

import '../config/api_config.dart';
import '../data/akun_store.dart';
import '../data/lokasi_store.dart';
import '../data/pengingat_store.dart';
import '../data/resep_repository.dart';
import '../data/resep_store.dart';
import '../services/notifikasi_service.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';

/// Halaman 8 (UAS): Pengaturan & Informasi.
/// Informasi sumber data, muat ulang data API, pengaturan notifikasi,
/// dan tentang aplikasi.
class PengaturanPage extends StatelessWidget {
  const PengaturanPage({super.key});

  String _teksSumber(ResepStore s) {
    final waktu = s.waktuData == null
        ? ''
        : ' • ${formatTanggalJam(s.waktuData!)}';
    return switch (s.sumber) {
      SumberData.api => 'Server (API)$waktu',
      SumberData.cache => 'Tersimpan di HP (offline)$waktu',
      SumberData.bawaan => 'Data bawaan aplikasi',
    };
  }

  @override
  Widget build(BuildContext context) {
    final resep = ResepStore.instance;
    final lokasi = LokasiStore.instance;
    final pengingat = PengingatStore.instance;

    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan & Info')),
      body: ListenableBuilder(
        listenable: Listenable.merge([resep, lokasi, pengingat]),
        builder: (context, _) => ListView(
          children: [
            const _Judul('Akun'),
            const _KartuAkun(),
            const _Judul('Data resep'),
            ListTile(
              leading: const Icon(Icons.cloud_outlined),
              title: Text('${resep.semua.length} resep'),
              subtitle: Text(_teksSumber(resep)),
              trailing: resep.sedangMemuat
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2.5),
                    )
                  : IconButton(
                      tooltip: 'Muat ulang dari server',
                      onPressed: resep.muat,
                      icon: const Icon(Icons.refresh),
                    ),
            ),
            if (resep.pesanGalat != null)
              ListTile(
                leading: const Icon(Icons.info_outline),
                title: Text(resep.pesanGalat!),
                subtitle: ApiConfig.urlResepSiap
                    ? null
                    : const Text('Atur urlResep di lib/config/api_config.dart'),
              ),

            const _Judul('Notifikasi'),
            SwitchListTile(
              secondary: const Icon(Icons.cloud_queue),
              title: const Text('Notifikasi cuaca otomatis'),
              subtitle: const Text(
                'Rekomendasi resep saat hujan atau panas terik (maks. 1x sehari)',
              ),
              value: lokasi.notifOtomatis,
              onChanged: (v) async {
                if (v) await NotifikasiService.instance.mintaIzin();
                await lokasi.aturNotifOtomatis(v);
              },
            ),
            SwitchListTile(
              secondary: const Icon(Icons.wb_twilight),
              title: const Text('Pengingat pagi (06.00)'),
              subtitle: const Text('Ajakan melihat rekomendasi masak harian'),
              value: pengingat.pengingatPagi,
              onChanged: (v) async {
                if (v) await NotifikasiService.instance.mintaIzin();
                await pengingat.aturPengingatPagi(v);
              },
            ),
            ListTile(
              leading: const Icon(Icons.notifications_outlined),
              title: const Text('Kirim notifikasi uji'),
              subtitle: const Text('Pastikan notifikasi muncul di HP-mu'),
              onTap: () async {
                await NotifikasiService.instance.mintaIzin();
                await NotifikasiService.instance.tampilkan(
                  id: NotifikasiService.idUji,
                  judul: 'Notifikasi Resep Nusantara aktif ✅',
                  isi: 'Kamu akan menerima pengingat masak dan info cuaca.',
                );
              },
            ),

            const _Judul('Tentang'),
            ListTile(
              leading: const Icon(Icons.restaurant_menu),
              title: const Text('Resep Nusantara'),
              subtitle: const Text('Versi 2.0 (UAS Mobile Programming)'),
              onTap: () => showAboutDialog(
                context: context,
                applicationName: 'Resep Nusantara',
                applicationVersion: '2.0.0',
                applicationIcon: const Icon(
                  Icons.restaurant_menu,
                  color: AppColors.primer,
                  size: 40,
                ),
                children: const [
                  Text(
                    'Aplikasi resep masakan, camilan, dan minuman khas '
                    'Nusantara dengan rekomendasi sesuai cuaca dan lokasi, '
                    'jadwal masak, timer, dan daftar belanja.\n\n'
                    'Sumber data: API resep (GitHub), Open-Meteo (cuaca), '
                    'BigDataCloud (nama lokasi).',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Judul extends StatelessWidget {
  final String teks;
  const _Judul(this.teks);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
    child: Text(
      teks,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w800,
        color: AppColors.primer,
        letterSpacing: 0.5,
      ),
    ),
  );
}

/// Info akun yang sedang masuk dan tombol keluar.
class _KartuAkun extends StatelessWidget {
  const _KartuAkun();

  Future<void> _keluar(BuildContext context) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Keluar dari akun?'),
        content: const Text(
          'Kamu perlu masuk lagi untuk memakai aplikasi. '
          'Favorit dan daftar belanja tetap tersimpan di HP ini.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
    if (yakin != true || !context.mounted) return;
    await AkunStore.instance.keluar();
    if (!context.mounted) return;
    Navigator.of(context).pushNamedAndRemoveUntil('/login', (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final akun = AkunStore.instance.aktif;
    if (akun == null) return const SizedBox.shrink();
    return Column(
      children: [
        ListTile(
          leading: CircleAvatar(
            backgroundColor: AppColors.primer,
            foregroundColor: Colors.white,
            child: Text(
              akun.namaDepan.isEmpty ? '?' : akun.namaDepan[0].toUpperCase(),
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          title: Text(akun.nama),
          subtitle: Text(akun.email),
        ),
        ListTile(
          leading: const Icon(Icons.logout, color: Colors.red),
          title: const Text('Keluar', style: TextStyle(color: Colors.red)),
          onTap: () => _keluar(context),
        ),
      ],
    );
  }
}
