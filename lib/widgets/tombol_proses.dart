import 'package:flutter/material.dart';

/// Tombol utama formulir yang berubah menjadi indikator saat diproses, agar
/// tidak ditekan dua kali.
class TombolProses extends StatelessWidget {
  const TombolProses({
    super.key,
    required this.label,
    required this.sedangProses,
    required this.onPressed,
  });

  final String label;
  final bool sedangProses;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: FilledButton(
        onPressed: sedangProses ? null : onPressed,
        child: sedangProses
            ? const SizedBox.square(
                dimension: 20,
                child: CircularProgressIndicator(strokeWidth: 2.5),
              )
            : Text(label),
      ),
    );
  }
}
