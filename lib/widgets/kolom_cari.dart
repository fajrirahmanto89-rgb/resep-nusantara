import 'package:flutter/material.dart';

/// Kolom pencarian dengan tombol hapus.
class KolomCari extends StatefulWidget {
  const KolomCari({super.key, required this.petunjuk, required this.onBerubah});

  final String petunjuk;
  final ValueChanged<String> onBerubah;

  @override
  State<KolomCari> createState() => _KolomCariState();
}

class _KolomCariState extends State<KolomCari> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _ubah(String nilai) {
    setState(() {}); // tombol hapus muncul atau hilang
    widget.onBerubah(nilai);
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      onChanged: _ubah,
      onTapOutside: (_) => FocusScope.of(context).unfocus(),
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: widget.petunjuk,
        prefixIcon: const Icon(Icons.search),
        contentPadding: const EdgeInsets.symmetric(vertical: 14),
        suffixIcon: _controller.text.isEmpty
            ? null
            : IconButton(
                tooltip: 'Hapus pencarian',
                icon: const Icon(Icons.close),
                onPressed: () {
                  _controller.clear();
                  _ubah('');
                },
              ),
      ),
    );
  }
}
