import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../providers/sesi_provider.dart';
import '../routes/rute.dart';
import '../theme/tema.dart';
import '../utils/pesan_error.dart';
import '../utils/validator.dart';
import '../widgets/kolom_sandi.dart';
import '../widgets/tombol_proses.dart';

class HalamanLogin extends StatefulWidget {
  const HalamanLogin({super.key});

  @override
  State<HalamanLogin> createState() => _HalamanLoginState();
}

class _HalamanLoginState extends State<HalamanLogin> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _sandiController = TextEditingController();
  bool _sedangProses = false;

  @override
  void dispose() {
    _emailController.dispose();
    _sandiController.dispose();
    super.dispose();
  }

  Future<void> _masuk() async {
    if (_sedangProses || !_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _sedangProses = true);
    try {
      // Bila berhasil, Gerbang langsung mengganti halaman ini dengan beranda.
      await context.read<SesiProvider>().masuk(
        _emailController.text.trim(),
        _sandiController.text,
      );
    } catch (galat) {
      _tampilkanPesan(pesanError(galat));
    } finally {
      if (mounted) setState(() => _sedangProses = false);
    }
  }

  Future<void> _lupaSandi() async {
    final email = _emailController.text.trim();
    if (validasiEmail(email) != null) {
      _tampilkanPesan('Isi kolom email dulu, lalu tekan Lupa kata sandi.');
      return;
    }
    try {
      await context.read<SesiProvider>().kirimResetSandi(email);
      _tampilkanPesan(
        'Jika $email terdaftar, tautan atur ulang sandi akan dikirim ke sana.',
      );
    } catch (galat) {
      _tampilkanPesan(pesanError(galat));
    }
  }

  void _tampilkanPesan(String pesan) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(pesan)));
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final tinggiLayar = MediaQuery.sizeOf(context).height;

    return Scaffold(
      body: AnnotatedRegion(
        value: SystemUiOverlayStyle.light, // ikon status putih di atas foto
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: tinggiLayar * 0.34,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset('assets/gambar/urap.jpg', fit: BoxFit.cover),
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          stops: [0.35, 1],
                          colors: [Color(0x006E2806), Color(0xFF6E2806)],
                        ),
                      ),
                    ),
                    Positioned(
                      left: jarakTepi,
                      right: jarakTepi,
                      bottom: 20,
                      child: Text(
                        'Resep Nusantara',
                        style: tema.textTheme.headlineMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.all(jarakTepi),
                  child: Form(
                    key: _formKey,
                    // Pesan galat hilang begitu isiannya dibetulkan.
                    autovalidateMode: AutovalidateMode.onUserInteractionIfError,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Masuk untuk membuka resep, favorit, dan catatan Anda.',
                          style: tema.textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 20),
                        TextFormField(
                          key: const Key('login_email'),
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          autocorrect: false,
                          validator: validasiEmail,
                          decoration: const InputDecoration(
                            labelText: 'Email',
                            prefixIcon: Icon(Icons.mail_outline),
                          ),
                        ),
                        const SizedBox(height: 14),
                        KolomSandi(
                          key: const Key('login_sandi'),
                          controller: _sandiController,
                          label: 'Kata sandi',
                          validator: (n) => validasiWajib(n, 'Kata sandi'),
                          aksiKeyboard: TextInputAction.done,
                          onSelesai: _masuk,
                        ),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: _lupaSandi,
                            child: const Text('Lupa kata sandi'),
                          ),
                        ),
                        const SizedBox(height: 4),
                        TombolProses(
                          label: 'Masuk',
                          sedangProses: _sedangProses,
                          onPressed: _masuk,
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton(
                            onPressed: () =>
                                Navigator.pushNamed(context, Rute.registrasi),
                            child: const Text('Buat akun baru'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
