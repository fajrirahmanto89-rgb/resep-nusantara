import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/sesi_provider.dart';
import '../theme/tema.dart';
import '../utils/format.dart';
import '../utils/pesan_error.dart';
import '../utils/validator.dart';
import '../widgets/tombol_proses.dart';

class HalamanUbahProfil extends StatefulWidget {
  const HalamanUbahProfil({super.key});

  @override
  State<HalamanUbahProfil> createState() => _HalamanUbahProfilState();
}

class _HalamanUbahProfilState extends State<HalamanUbahProfil> {
  final _formKey = GlobalKey<FormState>();
  late final _nama = TextEditingController(
    text: context.read<SesiProvider>().profil?.nama,
  );
  late final _asal = TextEditingController(
    text: context.read<SesiProvider>().profil?.asal,
  );
  late DateTime? _tanggalLahir = context
      .read<SesiProvider>()
      .profil
      ?.tanggalLahir;
  late final _teksTanggal = TextEditingController(
    text: _tanggalLahir == null ? '' : formatTanggal(_tanggalLahir!),
  );
  bool _sedangProses = false;

  @override
  void dispose() {
    _nama.dispose();
    _asal.dispose();
    _teksTanggal.dispose();
    super.dispose();
  }

  void _aturTanggal(DateTime? tanggal) => setState(() {
    _tanggalLahir = tanggal;
    _teksTanggal.text = tanggal == null ? '' : formatTanggal(tanggal);
  });

  Future<void> _pilihTanggal() async {
    final sekarang = DateTime.now();
    final dipilih = await showDatePicker(
      context: context,
      helpText: 'Pilih tanggal lahir',
      initialDate: _tanggalLahir ?? DateTime(sekarang.year - 20),
      firstDate: DateTime(1920),
      lastDate: sekarang,
    );
    if (dipilih != null && mounted) _aturTanggal(dipilih);
  }

  Future<void> _simpan() async {
    if (_sedangProses || !_formKey.currentState!.validate()) return;
    setState(() => _sedangProses = true);
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await context.read<SesiProvider>().ubahProfil(
        nama: _nama.text.trim(),
        asal: _asal.text.trim(),
        tanggalLahir: _tanggalLahir,
      );
      navigator.pop(true);
    } catch (galat) {
      messenger.showSnackBar(SnackBar(content: Text(pesanError(galat))));
      if (mounted) setState(() => _sedangProses = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ubah profil')),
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
                  controller: _nama,
                  textCapitalization: TextCapitalization.words,
                  maxLength: 60,
                  validator: validasiNama,
                  decoration: const InputDecoration(
                    labelText: 'Nama',
                    counterText: '',
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _asal,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Asal daerah (boleh kosong)',
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  key: const Key('profil_tanggal'),
                  controller: _teksTanggal,
                  readOnly: true,
                  onTap: _pilihTanggal,
                  decoration: InputDecoration(
                    labelText: 'Tanggal lahir (boleh kosong)',
                    suffixIcon: _tanggalLahir == null
                        ? const Icon(Icons.calendar_month_outlined)
                        : IconButton(
                            tooltip: 'Kosongkan tanggal',
                            icon: const Icon(Icons.close),
                            onPressed: () => _aturTanggal(null),
                          ),
                  ),
                ),
                const SizedBox(height: 24),
                TombolProses(
                  label: 'Simpan profil',
                  sedangProses: _sedangProses,
                  onPressed: _simpan,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
