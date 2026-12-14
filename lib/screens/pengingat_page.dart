import 'package:flutter/material.dart';

import '../data/pengingat_store.dart';
import '../data/resep_store.dart';
import '../models/pengingat.dart';
import '../models/resep.dart';
import '../services/notifikasi_service.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';

/// Halaman 6 (UAS): Jadwal Masak.
/// Pengguna membuat jadwal memasak; aplikasi mengirim notifikasi pada
/// waktunya (sekali atau setiap hari). Timer masak yang berjalan juga
/// ditampilkan di sini.
class PengingatPage extends StatelessWidget {
  const PengingatPage({super.key});

  @override
  Widget build(BuildContext context) {
    final store = PengingatStore.instance;

    return Scaffold(
      appBar: AppBar(title: const Text('Jadwal Masak')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => tampilkanFormPengingat(context),
        backgroundColor: AppColors.primer,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.alarm_add),
        label: const Text('Tambah jadwal'),
      ),
      body: ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          final jadwal = store.jadwal;
          final timer = store.timerAktif;

          if (jadwal.isEmpty && timer.isEmpty) {
            return const _Kosong();
          }

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
            children: [
              if (timer.isNotEmpty) ...[
                const _Judul('Timer berjalan'),
                ...timer.entries.map((e) {
                  final resep = ResepStore.instance.cariId(e.key);
                  return Card(
                    color: Colors.white,
                    elevation: 0,
                    child: ListTile(
                      leading: const Icon(Icons.timer, color: AppColors.primer),
                      title: Text(resep?.nama ?? 'Resep #${e.key}'),
                      subtitle: Text('Selesai pukul ${formatJam(e.value)}'),
                      trailing: IconButton(
                        tooltip: 'Batalkan timer',
                        onPressed: () => store.batalkanTimer(e.key),
                        icon: const Icon(Icons.close),
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 8),
              ],
              if (jadwal.isNotEmpty) ...[
                _Judul('Jadwal (${store.jumlahAktif} aktif)'),
                ...jadwal.map((p) => _KartuJadwal(pengingat: p)),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _KartuJadwal extends StatelessWidget {
  final Pengingat pengingat;
  const _KartuJadwal({required this.pengingat});

  @override
  Widget build(BuildContext context) {
    final p = pengingat;
    final lewat = p.terlewat;
    final waktuTeks = p.harian
        ? 'Setiap hari pukul ${formatJam(p.waktu)}'
        : formatTanggalJam(p.waktu);

    return Card(
      color: lewat ? const Color(0xFFF3ECE6) : Colors.white,
      elevation: lewat ? 0 : 1,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: ListTile(
        contentPadding: const EdgeInsets.fromLTRB(16, 6, 8, 6),
        leading: CircleAvatar(
          backgroundColor: lewat
              ? AppColors.teksRedup
              : AppColors.primer.withAlpha(35),
          child: Icon(
            p.harian ? Icons.repeat : Icons.alarm,
            color: lewat ? Colors.white : AppColors.primer,
          ),
        ),
        title: Text(
          p.namaResep,
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: lewat ? AppColors.teksRedup : AppColors.teks,
          ),
        ),
        subtitle: Text(
          [
            waktuTeks,
            if (lewat) 'Sudah lewat',
            if (p.catatan.isNotEmpty) p.catatan,
          ].join('\n'),
        ),
        isThreeLine: lewat || p.catatan.isNotEmpty,
        onTap: () {
          final resep = ResepStore.instance.cariId(p.resepId);
          if (resep != null) {
            Navigator.pushNamed(context, '/detail', arguments: resep);
          }
        },
        trailing: IconButton(
          tooltip: 'Hapus jadwal',
          icon: const Icon(Icons.delete_outline),
          onPressed: () async {
            await PengingatStore.instance.hapus(p);
            if (!context.mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Jadwal ${p.namaResep} dihapus')),
            );
          },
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
    padding: const EdgeInsets.fromLTRB(4, 8, 4, 8),
    child: Text(
      teks,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w800,
        color: AppColors.teks,
      ),
    ),
  );
}

class _Kosong extends StatelessWidget {
  const _Kosong();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.alarm_off, size: 64, color: AppColors.teksRedup),
            SizedBox(height: 12),
            Text(
              'Belum ada jadwal masak',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.teks,
              ),
            ),
            SizedBox(height: 4),
            Text(
              'Buat jadwal dan aplikasi akan mengingatkanmu lewat notifikasi.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.teksRedup),
            ),
          ],
        ),
      ),
    );
  }
}

/// Lembar form untuk membuat jadwal masak.
/// Dipakai dari halaman Jadwal dan dari halaman Detail resep.
Future<void> tampilkanFormPengingat(BuildContext context, {Resep? resep}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: AppColors.latar,
    builder: (context) => _FormPengingat(resepAwal: resep),
  );
}

class _FormPengingat extends StatefulWidget {
  final Resep? resepAwal;
  const _FormPengingat({this.resepAwal});

  @override
  State<_FormPengingat> createState() => _FormPengingatState();
}

class _FormPengingatState extends State<_FormPengingat> {
  late int? _resepId;
  late DateTime _tanggal;
  late TimeOfDay _jam;
  bool _harian = false;
  bool _menyimpan = false;
  final _catatan = TextEditingController();

  @override
  void initState() {
    super.initState();
    final semua = ResepStore.instance.semua;
    _resepId = widget.resepAwal?.id ?? (semua.isEmpty ? null : semua.first.id);
    // Bawaan: satu jam dari sekarang
    final nanti = DateTime.now().add(const Duration(hours: 1));
    _tanggal = DateTime(nanti.year, nanti.month, nanti.day);
    _jam = TimeOfDay(hour: nanti.hour, minute: 0);
  }

  @override
  void dispose() {
    _catatan.dispose();
    super.dispose();
  }

  DateTime get _waktu => DateTime(
    _tanggal.year,
    _tanggal.month,
    _tanggal.day,
    _jam.hour,
    _jam.minute,
  );

  Future<void> _pilihTanggal() async {
    final now = DateTime.now();
    final hasil = await showDatePicker(
      context: context,
      initialDate: _tanggal,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: now.add(const Duration(days: 365)),
    );
    if (hasil != null) setState(() => _tanggal = hasil);
  }

  Future<void> _pilihJam() async {
    final hasil = await showTimePicker(context: context, initialTime: _jam);
    if (hasil != null) setState(() => _jam = hasil);
  }

  Future<void> _simpan() async {
    final resep = _resepId == null
        ? null
        : ResepStore.instance.cariId(_resepId!);
    if (resep == null) return;

    if (!_harian && !_waktu.isAfter(DateTime.now())) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih waktu yang belum lewat.')),
      );
      return;
    }

    setState(() => _menyimpan = true);
    await NotifikasiService.instance.mintaIzin();
    final p = await PengingatStore.instance.tambah(
      resep: resep,
      waktu: _waktu,
      harian: _harian,
      catatan: _catatan.text.trim(),
    );
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    Navigator.pop(context);
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          p.harian
              ? 'Pengingat ${p.namaResep} setiap hari pukul ${formatJam(p.waktu)}'
              : 'Pengingat ${p.namaResep}: ${formatTanggalJam(p.waktu)}',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final semua = ResepStore.instance.semua;

    return Padding(
      // Menghindari keyboard menutupi form
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Jadwal masak baru',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: AppColors.teks,
              ),
            ),
            const SizedBox(height: 16),

            // Pilih resep
            const Text('Resep', style: TextStyle(color: AppColors.teksRedup)),
            DropdownButton<int>(
              isExpanded: true,
              value: _resepId,
              items: semua
                  .map(
                    (r) => DropdownMenuItem(value: r.id, child: Text(r.nama)),
                  )
                  .toList(),
              onChanged: (id) => setState(() => _resepId = id),
            ),
            const SizedBox(height: 8),

            // Tanggal & jam
            Card(
              color: Colors.white,
              elevation: 0,
              margin: EdgeInsets.zero,
              child: Column(
                children: [
                  ListTile(
                    enabled: !_harian,
                    leading: const Icon(Icons.event),
                    title: const Text('Tanggal'),
                    trailing: Text(
                      _harian ? 'Setiap hari' : formatTanggal(_tanggal),
                    ),
                    onTap: _pilihTanggal,
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.schedule),
                    title: const Text('Jam'),
                    trailing: Text(
                      '${duaDigit(_jam.hour)}:${duaDigit(_jam.minute)}',
                    ),
                    onTap: _pilihJam,
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    secondary: const Icon(Icons.repeat),
                    title: const Text('Ulangi setiap hari'),
                    value: _harian,
                    onChanged: (v) => setState(() => _harian = v),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            TextField(
              controller: _catatan,
              decoration: const InputDecoration(
                labelText: 'Catatan (opsional)',
                hintText: 'Misal: beli santan dulu',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),

            FilledButton.icon(
              onPressed: _menyimpan || _resepId == null ? null : _simpan,
              icon: _menyimpan
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.notifications_active),
              label: const Text('Simpan & aktifkan notifikasi'),
            ),
          ],
        ),
      ),
    );
  }
}
