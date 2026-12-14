import 'package:flutter/material.dart';

import '../data/akun_store.dart';
import '../theme/app_theme.dart';

/// Halaman masuk dan daftar akun.
/// Satu halaman dengan dua mode: Masuk dan Daftar.
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _form = GlobalKey<FormState>();
  final _nama = TextEditingController();
  final _email = TextEditingController();
  final _sandi = TextEditingController();
  final _ulangSandi = TextEditingController();

  bool _modeDaftar = false;
  bool _sandiTerlihat = false;
  bool _memproses = false;

  /// Setelah tombol ditekan sekali, pesan galat diperbarui sambil mengetik.
  AutovalidateMode _validasi = AutovalidateMode.disabled;
  String? _galat;

  @override
  void dispose() {
    _nama.dispose();
    _email.dispose();
    _sandi.dispose();
    _ulangSandi.dispose();
    super.dispose();
  }

  void _gantiMode() {
    setState(() {
      _modeDaftar = !_modeDaftar;
      _galat = null;
      _validasi = AutovalidateMode.disabled;
    });
    _form.currentState?.reset();
  }

  Future<void> _kirim() async {
    FocusScope.of(context).unfocus();
    if (!_form.currentState!.validate()) {
      setState(() => _validasi = AutovalidateMode.onUserInteraction);
      return;
    }

    setState(() {
      _memproses = true;
      _galat = null;
    });
    final akun = AkunStore.instance;
    final galat = _modeDaftar
        ? await akun.daftar(
            nama: _nama.text,
            email: _email.text,
            sandi: _sandi.text,
          )
        : await akun.masuk(email: _email.text, sandi: _sandi.text);
    if (!mounted) return;

    if (galat != null) {
      setState(() {
        _memproses = false;
        _galat = galat;
      });
      return;
    }
    Navigator.of(context).pushReplacementNamed('/');
  }

  String? _cekEmail(String? v) {
    final teks = v?.trim() ?? '';
    if (teks.isEmpty) return 'Email wajib diisi';
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(teks)) {
      return 'Format email tidak valid';
    }
    return null;
  }

  String? _cekSandi(String? v) {
    if (v == null || v.isEmpty) return 'Kata sandi wajib diisi';
    if (_modeDaftar && v.length < 6) return 'Minimal 6 karakter';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _form,
                autovalidateMode: _validasi,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const _Logo(),
                    const SizedBox(height: 28),
                    Text(
                      _modeDaftar ? 'Buat akun baru' : 'Selamat datang!',
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        color: AppColors.teks,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _modeDaftar
                          ? 'Daftar untuk menyimpan favorit, jadwal masak, '
                                'dan daftar belanjamu.'
                          : 'Masuk untuk mulai menjelajah resep Nusantara.',
                      style: const TextStyle(
                        fontSize: 15,
                        color: AppColors.teksRedup,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 24),
                    if (_modeDaftar) ...[
                      TextFormField(
                        controller: _nama,
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.next,
                        decoration: _dekorasi(
                          'Nama lengkap',
                          Icons.person_outline,
                        ),
                        validator: (v) => (v?.trim().isEmpty ?? true)
                            ? 'Nama wajib diisi'
                            : null,
                      ),
                      const SizedBox(height: 14),
                    ],
                    TextFormField(
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      autocorrect: false,
                      decoration: _dekorasi('Email', Icons.mail_outline),
                      validator: _cekEmail,
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _sandi,
                      obscureText: !_sandiTerlihat,
                      textInputAction: _modeDaftar
                          ? TextInputAction.next
                          : TextInputAction.done,
                      onFieldSubmitted: (_) => _modeDaftar ? null : _kirim(),
                      decoration: _dekorasi('Kata sandi', Icons.lock_outline)
                          .copyWith(
                            suffixIcon: IconButton(
                              tooltip: _sandiTerlihat
                                  ? 'Sembunyikan kata sandi'
                                  : 'Tampilkan kata sandi',
                              onPressed: () => setState(
                                () => _sandiTerlihat = !_sandiTerlihat,
                              ),
                              icon: Icon(
                                _sandiTerlihat
                                    ? Icons.visibility_off_outlined
                                    : Icons.visibility_outlined,
                              ),
                            ),
                          ),
                      validator: _cekSandi,
                    ),
                    if (_modeDaftar) ...[
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _ulangSandi,
                        obscureText: !_sandiTerlihat,
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) => _kirim(),
                        decoration: _dekorasi(
                          'Ulangi kata sandi',
                          Icons.lock_reset,
                        ),
                        validator: (v) =>
                            v != _sandi.text ? 'Kata sandi tidak sama' : null,
                      ),
                    ],
                    if (_galat != null) ...[
                      const SizedBox(height: 16),
                      _KotakGalat(_galat!),
                    ],
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: _memproses ? null : _kirim,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.primer,
                        minimumSize: const Size.fromHeight(52),
                        textStyle: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      child: _memproses
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: Colors.white,
                              ),
                            )
                          : Text(_modeDaftar ? 'Daftar' : 'Masuk'),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          _modeDaftar
                              ? 'Sudah punya akun?'
                              : 'Belum punya akun?',
                          style: const TextStyle(color: AppColors.teksRedup),
                        ),
                        TextButton(
                          onPressed: _memproses ? null : _gantiMode,
                          child: Text(
                            _modeDaftar ? 'Masuk' : 'Daftar sekarang',
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppColors.primer,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _dekorasi(String label, IconData ikon) => InputDecoration(
    labelText: label,
    prefixIcon: Icon(ikon),
    filled: true,
    fillColor: Colors.white,
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: Colors.brown.shade100),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: AppColors.primer, width: 2),
    ),
  );
}

class _Logo extends StatelessWidget {
  const _Logo();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 88,
          height: 88,
          decoration: BoxDecoration(
            color: AppColors.primer,
            borderRadius: BorderRadius.circular(26),
            boxShadow: [
              BoxShadow(
                color: AppColors.primer.withValues(alpha: 0.3),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: const Icon(
            Icons.restaurant_menu,
            color: Colors.white,
            size: 46,
          ),
        ),
        const SizedBox(height: 14),
        const Text(
          'Resep Nusantara',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.primer,
          ),
        ),
      ],
    );
  }
}

class _KotakGalat extends StatelessWidget {
  final String pesan;
  const _KotakGalat(this.pesan);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.red.shade100),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline, color: Colors.red.shade700),
          const SizedBox(width: 10),
          Expanded(
            child: Text(pesan, style: TextStyle(color: Colors.red.shade800)),
          ),
        ],
      ),
    );
  }
}
