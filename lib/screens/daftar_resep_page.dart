import 'package:flutter/material.dart';

import '../data/resep_store.dart';
import '../theme/app_theme.dart';
import '../widgets/resep_card.dart';

/// Halaman 2: Daftar resep berdasarkan kategori, dengan pencarian.
/// UAS: ikut diperbarui saat data baru datang dari API, bisa ditarik ke
/// bawah untuk memuat ulang, dan pencarian mencakup provinsi.
/// Dipakai sebagai tab "Jelajah" (tanpa kategori awal) dan sebagai halaman
/// yang dibuka dari kategori di Beranda (dengan kategori awal).
class DaftarResepPage extends StatefulWidget {
  final String? kategori;
  const DaftarResepPage({super.key, this.kategori});

  @override
  State<DaftarResepPage> createState() => _DaftarResepPageState();
}

class _DaftarResepPageState extends State<DaftarResepPage> {
  String _kata = '';
  String? _kategoriTerpilih;

  @override
  void initState() {
    super.initState();
    _kategoriTerpilih = widget.kategori;
  }

  @override
  Widget build(BuildContext context) {
    final store = ResepStore.instance;

    return Scaffold(
      appBar: AppBar(title: Text(widget.kategori ?? 'Jelajah Resep')),
      body: ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          final hasil = store.cari(_kata, kategori: _kategoriTerpilih);
          return Column(
            children: [
              // Kolom pencarian
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: TextField(
                  onChanged: (nilai) => setState(() => _kata = nilai),
                  cursorColor: AppColors.primer,
                  decoration: InputDecoration(
                    hintText: 'Cari nama, daerah, atau bahan',
                    prefixIcon: const Icon(
                      Icons.search,
                      color: AppColors.primer,
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(vertical: 0),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(28),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),

              // Filter kategori
              SizedBox(
                height: 44,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    _chipKategori('Semua', null),
                    ...store.kategori.map((k) => _chipKategori(k, k)),
                  ],
                ),
              ),

              // Jumlah hasil
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '${hasil.length} resep',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.teksRedup,
                    ),
                  ),
                ),
              ),

              // Hasil (tarik ke bawah untuk memuat ulang dari API)
              Expanded(
                child: RefreshIndicator(
                  color: AppColors.primer,
                  onRefresh: store.muat,
                  child: hasil.isEmpty
                      ? ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          children: const [
                            SizedBox(height: 120),
                            Center(
                              child: Text(
                                'Resep tidak ditemukan',
                                style: TextStyle(color: AppColors.teksRedup),
                              ),
                            ),
                          ],
                        )
                      : ResepGrid(daftar: hasil),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _chipKategori(String label, String? nilai) {
    final terpilih = _kategoriTerpilih == nilai;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: terpilih,
        selectedColor: AppColors.primer,
        backgroundColor: Colors.white,
        labelStyle: TextStyle(
          color: terpilih ? Colors.white : AppColors.teks,
          fontWeight: FontWeight.w600,
        ),
        showCheckmark: false,
        onSelected: (_) => setState(() => _kategoriTerpilih = nilai),
      ),
    );
  }
}
