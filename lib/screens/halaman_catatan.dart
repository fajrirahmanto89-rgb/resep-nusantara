import 'package:flutter/material.dart';

import '../theme/tema.dart';

/// Data yang dikirim ke [HalamanCatatan].
class ArgumenCatatan {
  const ArgumenCatatan({required this.judulResep, required this.catatan});

  final String judulResep;
  final String catatan;
}

/// Menulis catatan pribadi. Hasilnya dikembalikan ke halaman detail lewat
/// `Navigator.pop(context, teks)`.
class HalamanCatatan extends StatefulWidget {
  const HalamanCatatan({super.key, required this.argumen});

  final ArgumenCatatan argumen;

  @override
  State<HalamanCatatan> createState() => _HalamanCatatanState();
}

class _HalamanCatatanState extends State<HalamanCatatan> {
  late final _controller = TextEditingController(text: widget.argumen.catatan);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Catatan'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, _controller.text),
            child: const Text('Simpan'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(jarakTepi),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(widget.argumen.judulResep),
              const SizedBox(height: 12),
              Expanded(
                child: TextField(
                  controller: _controller,
                  autofocus: true,
                  expands: true,
                  maxLines: null,
                  maxLength: 500,
                  textAlignVertical: TextAlignVertical.top,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    hintText: 'Misalnya: cabai dikurangi setengah, tambah daun jeruk.',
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
