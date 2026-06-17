import 'package:flutter/material.dart';

abstract final class ScaleSize {
  static double textScaleFactor(BuildContext context) {
    // Gunakan View.of(context) agar aman diakses di tingkat root/builder (sebelum MaterialApp terbuat)
    final view = View.of(context);
    final width = view.physicalSize.width / view.devicePixelRatio;
    
    if (width <= 360) {
      // Mengecilkan ukuran teks untuk HP layar kecil (iPhone SE, dll)
      return (width / 360.0).clamp(0.73, 0.88);
    } else if (width > 450) {
      // Membesarkan ukuran teks untuk tablet / layar lipat
      return (width / 450.0).clamp(0.88, 1.03);
    }
    // HP ukuran standar (360px - 450px) diturunkan ke 0.88 agar teks lebih pas dan nyaman dibaca
    return 0.88;
  }
}
