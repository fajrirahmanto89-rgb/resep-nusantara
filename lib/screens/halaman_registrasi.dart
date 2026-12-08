import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/sesi_provider.dart';
import '../theme/tema.dart';
import '../utils/pesan_error.dart';
import '../utils/validator.dart';
import '../widgets/kolom_sandi.dart';
import '../widgets/tombol_proses.dart';

class HalamanRegistrasi extends StatefulWidget {
  const HalamanRegistrasi({super.key});

  @override
  State<HalamanRegistrasi> createState() => _HalamanRegistrasiState();
}

class _HalamanRegistrasiState extends State<HalamanRegistrasi> {
  final _formKey = GlobalKey<FormState>();
  final _namaController = TextEditingController();
  final _asalController = TextEditingController();
  final _emailController = TextEditingController();
  final _sandiController = TextEditingController();
  final _konfirmasiController = TextEditingController();
  bool _sedangProses = false;

  @override
  void dispose() {
    _namaController.dispose();
    _asalController.dispose();
    _emailController.dispose();
    _sandiController.dispose();
    _konfirmasiController.dispose();
    super.dispose();
  }

  Future<void> _daftar() async {
    if (_sedangProses || !_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _sedangProses = true);

    final sesi = context.read<SesiProvider>();
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await sesi.daftar(
        nama: _namaController.text.trim(),
        asal: _asalController.text.trim(),
        email: _emailController.text.trim(),
        sandi: _sandiController.text,
      );
      navigator.popUntil((rute) => rute.isFirst);
    } catch (galat) {
      messenger.showSnackBar(SnackBar(content: Text(pesanError(galat))));
      // Akun sudah jadi dan hanya profilnya yang gagal terkirim: lanjutkan ke
      // beranda. Profil dibuat ulang otomatis saat aplikasi dibuka lagi.
      if (sesi.uid != null) navigator.popUntil((rute) => rute.isFirst);
    } finally {
      if (mounted) setState(() => _sedangProses = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Buat akun')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(jarakTepi),
          child: Form(
            key: _formKey,
            // Pesan galat hilang begitu isiannya dibetulkan.
            autovalidateMode: AutovalidateMode.onUserInteractionIfError,
            child: Column(
              children: [
                TextFormField(
                  controller: _namaController,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  maxLength: 60,
                  validator: validasiNama,
                  decoration: const InputDecoration(
                    labelText: 'Nama',
                    prefixIcon: Icon(Icons.person_outline),
                    counterText: '',
                  ),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _asalController,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Asal daerah (boleh kosong)',
                    prefixIcon: Icon(Icons.place_outlined),
                  ),
                ),
                const SizedBox(height: 14),
                TextFormField(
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
                  controller: _sandiController,
                  label: 'Kata sandi (minimal 8 karakter)',
                  validator: validasiSandi,
                ),
                const SizedBox(height: 14),
                KolomSandi(
                  controller: _konfirmasiController,
                  label: 'Ulangi kata sandi',
                  validator: (n) =>
                      validasiKonfirmasiSandi(n, _sandiController.text),
                  aksiKeyboard: TextInputAction.done,
                ),
                const SizedBox(height: 10),
                // FormField membuat Checkbox ikut diperiksa oleh Form.
                FormField<bool>(
                  initialValue: false,
                  validator: (setuju) => setuju == true
                      ? null
                      : 'Centang persetujuan untuk melanjutkan',
                  builder: (field) => CheckboxListTile(
                    value: field.value,
                    onChanged: field.didChange,
                    isError: field.hasError,
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                    title: const Text(
                      'Saya setuju nama, email, dan resep saya disimpan di '
                      'Firebase.',
                    ),
                    subtitle: field.hasError
                        ? Text(
                            field.errorText!,
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.error,
                            ),
                          )
                        : null,
                  ),
                ),
                const SizedBox(height: 18),
                TombolProses(
                  label: 'Daftar',
                  sedangProses: _sedangProses,
                  onPressed: _daftar,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
