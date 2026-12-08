import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/kategori.dart';
import '../models/resep.dart';
import '../providers/resep_provider.dart';
import '../theme/tema.dart';
import '../utils/format.dart';
import '../utils/validator.dart';
import '../widgets/tombol_proses.dart';

/// Formulir tambah dan ubah resep. Resep yang tersimpan dikembalikan ke
/// halaman pemanggil lewat `Navigator.pop`.
class HalamanFormResep extends StatefulWidget {
  const HalamanFormResep({super.key, this.resepAwal});

  /// Null berarti menulis resep baru.
  final Resep? resepAwal;

  @override
  State<HalamanFormResep> createState() => _HalamanFormResepState();
}

class _HalamanFormResepState extends State<HalamanFormResep> {
  final _formKey = GlobalKey<FormState>();

  late final Resep? _awal = widget.resepAwal;
  late final _judul = TextEditingController(text: _awal?.judul);
  late final _deskripsi = TextEditingController(text: _awal?.deskripsi);
  late final _daerah = TextEditingController(text: _awal?.daerah);
  late final _waktu = TextEditingController(text: _angka(_awal?.waktuMenit));
  late final _porsi = TextEditingController(text: _angka(_awal?.porsi));
  late final _gambar = TextEditingController(text: _awal?.gambar);
  late final _bahan = TextEditingController(text: _awal?.bahan.join('\n'));
  late final _langkah = TextEditingController(text: _awal?.langkah.join('\n'));

  late String? _kategori = _awal?.kategori;
  late String _kesulitan = _awal?.kesulitan ?? daftarKesulitan.first;
  bool _adaPerubahan = false;
  bool _sedangProses = false;

  static String _angka(int? nilai) =>
      nilai == null || nilai == 0 ? '' : '$nilai';

  @override
  void dispose() {
    for (final c in [
      _judul, _deskripsi, _daerah, _waktu, //
      _porsi, _gambar, _bahan, _langkah,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _simpan() async {
    if (_sedangProses) return;
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Periksa lagi kolom yang ditandai merah.'),
          ),
        );
      return;
    }
    setState(() => _sedangProses = true);

    final resep = Resep(
      id: _awal?.id ?? buatId(),
      judul: _judul.text.trim(),
      deskripsi: _deskripsi.text.trim(),
      kategori: _kategori!,
      daerah: _daerah.text.trim(),
      gambar: _gambar.text.trim(),
      waktuMenit: int.parse(_waktu.text),
      porsi: int.parse(_porsi.text),
      kesulitan: _kesulitan,
      bahan: barisKeDaftar(_bahan.text),
      langkah: barisKeDaftar(_langkah.text),
      sumber: _awal?.sumber ?? SumberResep.pribadi,
      tautanSumber: _awal?.tautanSumber,
      diperbarui: DateTime.now(),
    );

    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await context.read<ResepProvider>().simpanResep(resep);
      navigator.pop(resep);
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Resep gagal disimpan di ponsel. Coba lagi.'),
        ),
      );
      if (mounted) setState(() => _sedangProses = false);
    }
  }

  Future<void> _konfirmasiKeluar() async {
    final navigator = Navigator.of(context);
    final buang = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Buang perubahan?'),
        content: const Text('Isian yang belum disimpan akan hilang.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: const Text('Lanjut menulis'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: const Text('Buang'),
          ),
        ],
      ),
    );
    if (buang == true) navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    const jarak = SizedBox(height: 16);
    return PopScope<Object?>(
      canPop: !_adaPerubahan,
      onPopInvokedWithResult: (sudahKeluar, _) {
        if (!sudahKeluar) _konfirmasiKeluar();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(_awal == null ? 'Tulis resep' : 'Ubah resep'),
        ),
        body: SafeArea(
          child: Form(
            key: _formKey,
            // Pesan galat hilang begitu isiannya dibetulkan.
            autovalidateMode: AutovalidateMode.onUserInteractionIfError,
            onChanged: _tandaiBerubah,
            // SingleChildScrollView (bukan ListView) agar semua kolom tetap
            // ada saat divalidasi, termasuk yang sedang di luar layar.
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(jarakTepi),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextFormField(
                    key: const Key('form_judul'),
                    controller: _judul,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    validator: (n) => validasiWajib(n, 'Nama masakan'),
                    decoration: const InputDecoration(
                      labelText: 'Nama masakan',
                    ),
                  ),
                  jarak,
                  DropdownButtonFormField<String>(
                    key: const Key('form_kategori'),
                    initialValue: _kategori,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Kategori'),
                    items: [
                      for (final k in daftarKategori)
                        DropdownMenuItem(value: k.nama, child: Text(k.nama)),
                    ],
                    onChanged: (n) => _kategori = n,
                    validator: (n) => n == null ? 'Pilih satu kategori' : null,
                  ),
                  jarak,
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _KolomAngka(
                          key: const Key('form_waktu'),
                          controller: _waktu,
                          label: 'Waktu',
                          satuan: 'menit',
                          maks: 2880,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _KolomAngka(
                          key: const Key('form_porsi'),
                          controller: _porsi,
                          label: 'Porsi',
                          satuan: 'orang',
                          maks: 100,
                        ),
                      ),
                    ],
                  ),
                  jarak,
                  Text(
                    'Tingkat kesulitan',
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  RadioGroup<String>(
                    groupValue: _kesulitan,
                    onChanged: _pilihKesulitan,
                    child: Wrap(
                      children: [
                        for (final tingkat in daftarKesulitan)
                          InkWell(
                            borderRadius: BorderRadius.circular(8),
                            onTap: () => _pilihKesulitan(tingkat),
                            child: Padding(
                              padding: const EdgeInsets.only(right: 14),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Radio<String>(value: tingkat),
                                  Text(tingkat),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  jarak,
                  TextFormField(
                    key: const Key('form_bahan'),
                    controller: _bahan,
                    minLines: 4,
                    maxLines: 12,
                    textCapitalization: TextCapitalization.sentences,
                    validator: (n) => validasiWajib(n, 'Bahan'),
                    decoration: const InputDecoration(
                      labelText: 'Bahan',
                      alignLabelWithHint: true,
                      helperText:
                          'Satu bahan per baris. Akhiri dengan titik dua untuk '
                          'subjudul, misalnya "Bumbu halus:".',
                    ),
                  ),
                  jarak,
                  TextFormField(
                    key: const Key('form_langkah'),
                    controller: _langkah,
                    minLines: 4,
                    maxLines: 12,
                    textCapitalization: TextCapitalization.sentences,
                    validator: (n) => validasiWajib(n, 'Cara membuat'),
                    decoration: const InputDecoration(
                      labelText: 'Cara membuat',
                      alignLabelWithHint: true,
                      helperText: 'Satu langkah per baris, tanpa nomor.',
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Boleh dikosongkan',
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _deskripsi,
                    minLines: 1,
                    maxLines: 3,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      labelText: 'Deskripsi singkat',
                    ),
                  ),
                  jarak,
                  TextFormField(
                    controller: _daerah,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(labelText: 'Asal daerah'),
                  ),
                  jarak,
                  TextFormField(
                    controller: _gambar,
                    keyboardType: TextInputType.url,
                    autocorrect: false,
                    validator: validasiUrlGambar,
                    decoration: const InputDecoration(
                      labelText: 'Tautan foto',
                      hintText: 'https://',
                    ),
                  ),
                  const SizedBox(height: 28),
                  TombolProses(
                    label: 'Simpan resep',
                    sedangProses: _sedangProses,
                    onPressed: _simpan,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _tandaiBerubah() {
    if (!_adaPerubahan) setState(() => _adaPerubahan = true);
  }

  void _pilihKesulitan(String? nilai) {
    setState(() => _kesulitan = nilai!);
    _tandaiBerubah();
  }
}

class _KolomAngka extends StatelessWidget {
  const _KolomAngka({
    super.key,
    required this.controller,
    required this.label,
    required this.satuan,
    required this.maks,
  });

  final TextEditingController controller;
  final String label;
  final String satuan;
  final int maks;

  @override
  Widget build(BuildContext context) => TextFormField(
    controller: controller,
    keyboardType: TextInputType.number,
    textInputAction: TextInputAction.next,
    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
    validator: (n) => validasiAngka(n, maks: maks),
    decoration: InputDecoration(labelText: label, suffixText: satuan),
  );
}
