import 'package:flutter/material.dart';

/// Kolom kata sandi dengan tombol tampilkan/sembunyikan.
class KolomSandi extends StatefulWidget {
  const KolomSandi({
    super.key,
    required this.controller,
    required this.label,
    required this.validator,
    this.aksiKeyboard = TextInputAction.next,
    this.onSelesai,
  });

  final TextEditingController controller;
  final String label;
  final FormFieldValidator<String> validator;
  final TextInputAction aksiKeyboard;
  final VoidCallback? onSelesai;

  @override
  State<KolomSandi> createState() => _KolomSandiState();
}

class _KolomSandiState extends State<KolomSandi> {
  bool _tersembunyi = true;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      obscureText: _tersembunyi,
      enableSuggestions: false,
      autocorrect: false,
      textInputAction: widget.aksiKeyboard,
      onFieldSubmitted: (_) => widget.onSelesai?.call(),
      validator: widget.validator,
      decoration: InputDecoration(
        labelText: widget.label,
        prefixIcon: const Icon(Icons.lock_outline),
        suffixIcon: IconButton(
          tooltip: _tersembunyi ? 'Tampilkan sandi' : 'Sembunyikan sandi',
          icon: Icon(
            _tersembunyi
                ? Icons.visibility_outlined
                : Icons.visibility_off_outlined,
          ),
          onPressed: () => setState(() => _tersembunyi = !_tersembunyi),
        ),
      ),
    );
  }
}
