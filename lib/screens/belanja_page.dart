import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/belanja_store.dart';
import '../models/item_belanja.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';

/// Halaman 7 (UAS): Daftar Belanja.
///
/// Tab "Daftar": bahan dari halaman Detail dikumpulkan per resep lengkap
/// dengan perkiraan harga, subtotal per resep, dan total belanja. Harga bisa
/// diubah dengan mengetuknya. Bahan dicentang saat sudah dibeli, lalu tombol
/// "Selesai belanja" memindahkannya ke riwayat.
///
/// Tab "Riwayat": catatan setiap kali belanja (tanggal, barang, total uang)
/// dan ringkasan pengeluaran bulan ini.
class BelanjaPage extends StatefulWidget {
  const BelanjaPage({super.key});

  @override
  State<BelanjaPage> createState() => _BelanjaPageState();
}

class _BelanjaPageState extends State<BelanjaPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tab = TabController(length: 2, vsync: this)
    ..addListener(() => setState(() {}));

  final store = BelanjaStore.instance;

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  Future<bool> _konfirmasi(String judul, String isi, String tombol) async {
    final ya = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(judul),
        content: Text(isi),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(tombol),
          ),
        ],
      ),
    );
    return ya == true;
  }

  Future<void> _selesaiBelanja() async {
    final ya = await _konfirmasi(
      'Selesai belanja?',
      '${store.jumlahDibeli} bahan yang sudah dicentang '
          '(${formatRupiah(store.totalDibeli)}) akan disimpan ke riwayat '
          'dan dihapus dari daftar.',
      'Simpan',
    );
    if (!ya) return;
    final catatan = await store.selesaikanBelanja();
    if (!mounted || catatan == null) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            'Belanja ${formatRupiah(catatan.total)} tersimpan di riwayat.',
          ),
          action: SnackBarAction(
            label: 'Lihat',
            onPressed: () {
              if (mounted) _tab.animateTo(1);
            },
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final diDaftar = _tab.index == 0;
        return Scaffold(
          appBar: AppBar(
            title: const Text('Belanja'),
            actions: [
              if (diDaftar && store.jumlahDibeli > 0)
                IconButton(
                  tooltip: 'Hapus yang sudah dibeli (tanpa riwayat)',
                  onPressed: store.hapusSelesai,
                  icon: const Icon(Icons.playlist_remove),
                ),
              if (diDaftar && store.item.isNotEmpty)
                IconButton(
                  tooltip: 'Hapus semua',
                  onPressed: () async {
                    if (await _konfirmasi(
                      'Hapus semua?',
                      'Seluruh daftar belanja akan dikosongkan.',
                      'Hapus',
                    )) {
                      await store.hapusSemua();
                    }
                  },
                  icon: const Icon(Icons.delete_sweep_outlined),
                ),
              if (!diDaftar && store.riwayat.isNotEmpty)
                IconButton(
                  tooltip: 'Hapus semua riwayat',
                  onPressed: () async {
                    if (await _konfirmasi(
                      'Hapus semua riwayat?',
                      'Catatan pengeluaran yang sudah lalu akan hilang.',
                      'Hapus',
                    )) {
                      await store.hapusSemuaRiwayat();
                    }
                  },
                  icon: const Icon(Icons.delete_sweep_outlined),
                ),
            ],
            bottom: TabBar(
              controller: _tab,
              labelColor: AppColors.primer,
              indicatorColor: AppColors.primer,
              unselectedLabelColor: AppColors.teksRedup,
              tabs: [
                Tab(
                  icon: Badge(
                    isLabelVisible: store.jumlahBelum > 0,
                    label: Text('${store.jumlahBelum}'),
                    child: const Icon(Icons.shopping_basket_outlined),
                  ),
                  text: 'Daftar',
                ),
                const Tab(icon: Icon(Icons.history), text: 'Riwayat'),
              ],
            ),
          ),
          body: TabBarView(
            controller: _tab,
            children: [
              _TabDaftar(onSelesai: _selesaiBelanja),
              const _TabRiwayat(),
            ],
          ),
        );
      },
    );
  }
}

// ===================================================================
// TAB DAFTAR
// ===================================================================

class _TabDaftar extends StatelessWidget {
  final VoidCallback onSelesai;
  const _TabDaftar({required this.onSelesai});

  Future<void> _ubahHarga(BuildContext context, ItemBelanja item) async {
    final kontrol = TextEditingController(
      text: item.harga == 0 ? '' : item.harga.toString(),
    );
    final hasil = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ubah harga'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(item.teks, style: const TextStyle(color: AppColors.teksRedup)),
            const SizedBox(height: 12),
            TextField(
              controller: kontrol,
              autofocus: true,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(
                prefixText: 'Rp ',
                labelText: 'Harga',
                border: OutlineInputBorder(),
              ),
              onSubmitted: (t) => Navigator.pop(context, int.tryParse(t) ?? 0),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.pop(context, int.tryParse(kontrol.text) ?? 0),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    if (hasil != null) await BelanjaStore.instance.ubahHarga(item, hasil);
  }

  @override
  Widget build(BuildContext context) {
    final store = BelanjaStore.instance;
    final total = store.item.length;
    if (total == 0) {
      return const _Kosong(
        ikon: Icons.shopping_basket_outlined,
        judul: 'Daftar belanja kosong',
        isi:
            'Buka resep lalu ketuk tombol "Belanja" untuk menambahkan bahan '
            'beserta perkiraan harganya.',
      );
    }
    final selesai = store.jumlahDibeli;

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            children: [
              // Progres belanja
              Text(
                '$selesai dari $total bahan sudah dibeli',
                style: const TextStyle(color: AppColors.teksRedup),
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: selesai / total,
                  minHeight: 8,
                  color: AppColors.sekunder,
                  backgroundColor: Colors.white,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Harga adalah perkiraan. Ketuk harga untuk mengubahnya.',
                style: TextStyle(fontSize: 12, color: AppColors.teksRedup),
              ),
              ...store.perResep.entries.map(
                (e) => _KartuResepBelanja(
                  namaResep: e.key,
                  item: e.value,
                  onUbahHarga: (i) => _ubahHarga(context, i),
                ),
              ),
            ],
          ),
        ),
        _BarTotal(onSelesai: onSelesai),
      ],
    );
  }
}

class _KartuResepBelanja extends StatelessWidget {
  final String namaResep;
  final List<ItemBelanja> item;
  final void Function(ItemBelanja) onUbahHarga;

  const _KartuResepBelanja({
    required this.namaResep,
    required this.item,
    required this.onUbahHarga,
  });

  @override
  Widget build(BuildContext context) {
    final store = BelanjaStore.instance;
    final subtotal = item.fold(0, (a, i) => a + i.harga);

    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(top: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Column(
        children: [
          ListTile(
            title: Text(
              namaResep,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                color: AppColors.teks,
              ),
            ),
            subtitle: Text(
              'Subtotal ${formatRupiah(subtotal)}',
              style: const TextStyle(
                color: AppColors.primer,
                fontWeight: FontWeight.w700,
              ),
            ),
            trailing: IconButton(
              tooltip: 'Hapus resep ini',
              onPressed: () => store.hapusResep(namaResep),
              icon: const Icon(Icons.close),
            ),
          ),
          ...item.map(
            (i) => Row(
              children: [
                Checkbox(
                  value: i.selesai,
                  onChanged: (_) => store.toggle(i),
                  activeColor: AppColors.sekunder,
                ),
                Expanded(
                  child: GestureDetector(
                    onTap: () => store.toggle(i),
                    child: Text(
                      i.teks,
                      style: TextStyle(
                        fontSize: 14,
                        decoration: i.selesai
                            ? TextDecoration.lineThrough
                            : null,
                        color: i.selesai ? AppColors.teksRedup : AppColors.teks,
                      ),
                    ),
                  ),
                ),
                // Harga per bahan (ketuk untuk ubah)
                InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () => onUbahHarga(i),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    child: Text(
                      i.harga == 0 ? 'Rp –' : formatRupiah(i.harga),
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        decoration: TextDecoration.underline,
                        decorationStyle: TextDecorationStyle.dotted,
                        color: i.selesai ? AppColors.teksRedup : AppColors.teks,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
        ],
      ),
    );
  }
}

/// Bar bawah: total belanja, yang sudah dibeli, dan tombol selesai.
class _BarTotal extends StatelessWidget {
  final VoidCallback onSelesai;
  const _BarTotal({required this.onSelesai});

  @override
  Widget build(BuildContext context) {
    final store = BelanjaStore.instance;
    return Material(
      color: Colors.white,
      elevation: 8,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _baris(
                'Sudah dibeli',
                formatRupiah(store.totalDibeli),
                AppColors.sekunder,
              ),
              _baris(
                'Belum dibeli',
                formatRupiah(store.totalSisa),
                AppColors.teksRedup,
              ),
              const Divider(height: 14),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Total belanja',
                          style: TextStyle(color: AppColors.teksRedup),
                        ),
                        Text(
                          formatRupiah(store.totalSemua),
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: AppColors.teks,
                          ),
                        ),
                      ],
                    ),
                  ),
                  FilledButton.icon(
                    onPressed: store.jumlahDibeli == 0 ? null : onSelesai,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.sekunder,
                    ),
                    icon: const Icon(Icons.check),
                    label: const Text('Selesai belanja'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _baris(String label, String nilai, Color warna) => Row(
    children: [
      Text(label, style: const TextStyle(color: AppColors.teksRedup)),
      const Spacer(),
      Text(
        nilai,
        style: TextStyle(fontWeight: FontWeight.w700, color: warna),
      ),
    ],
  );
}

// ===================================================================
// TAB RIWAYAT
// ===================================================================

class _TabRiwayat extends StatelessWidget {
  const _TabRiwayat();

  @override
  Widget build(BuildContext context) {
    final store = BelanjaStore.instance;
    final riwayat = store.riwayat;
    if (riwayat.isEmpty) {
      return const _Kosong(
        ikon: Icons.receipt_long_outlined,
        judul: 'Belum ada riwayat belanja',
        isi:
            'Centang bahan yang sudah dibeli di tab Daftar, lalu ketuk '
            '"Selesai belanja". Catatannya akan muncul di sini.',
      );
    }

    final sekarang = DateTime.now();
    final bulanIni = store.pengeluaranBulan(sekarang);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        // Ringkasan pengeluaran
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppColors.primer, Color(0xFFE07A3F)],
            ),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Pengeluaran ${formatBulanTahun(sekarang)}',
                style: const TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 4),
              Text(
                formatRupiah(bulanIni),
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${riwayat.length} kali belanja • total semua '
                '${formatRupiah(store.totalPengeluaran)}',
                style: const TextStyle(color: Colors.white),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        ...riwayat.map((r) => _KartuRiwayat(catatan: r)),
      ],
    );
  }
}

class _KartuRiwayat extends StatelessWidget {
  final RiwayatBelanja catatan;
  const _KartuRiwayat({required this.catatan});

  @override
  Widget build(BuildContext context) {
    final resep = catatan.daftarResep;
    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(top: 10),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: ExpansionTile(
        shape: const Border(),
        leading: const CircleAvatar(
          backgroundColor: Color(0x222E7D32),
          child: Icon(Icons.receipt_long, color: AppColors.sekunder),
        ),
        title: Text(
          formatTanggalJam(catatan.waktu),
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            color: AppColors.teks,
          ),
        ),
        subtitle: Text(
          '${catatan.item.length} barang • ${resep.join(', ')}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: Text(
          formatRupiah(catatan.total),
          style: const TextStyle(
            fontWeight: FontWeight.w800,
            color: AppColors.primer,
          ),
        ),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
        children: [
          ...catatan.perResep.entries.expand(
            (e) => [
              Padding(
                padding: const EdgeInsets.only(top: 8, bottom: 4),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    e.key,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      color: AppColors.teks,
                    ),
                  ),
                ),
              ),
              ...e.value.map(
                (i) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('•  '),
                      Expanded(child: Text(i.teks)),
                      const SizedBox(width: 8),
                      Text(formatRupiah(i.harga)),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const Divider(),
          Row(
            children: [
              TextButton.icon(
                onPressed: () => BelanjaStore.instance.hapusRiwayat(catatan),
                icon: const Icon(Icons.delete_outline, size: 18),
                label: const Text('Hapus catatan'),
              ),
              const Spacer(),
              Text(
                'Total ${formatRupiah(catatan.total)}',
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Kosong extends StatelessWidget {
  final IconData ikon;
  final String judul;
  final String isi;
  const _Kosong({required this.ikon, required this.judul, required this.isi});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(ikon, size: 64, color: AppColors.teksRedup),
            const SizedBox(height: 12),
            Text(
              judul,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.teks,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              isi,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.teksRedup),
            ),
          ],
        ),
      ),
    );
  }
}
