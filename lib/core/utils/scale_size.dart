import 'package:flutter/material.dart';

abstract final class ScaleSize {
  static double textScaleFactor(BuildContext context) {
    // Gunakan View.of(context) agar aman diakses di tingkat root/builder (sebelum MaterialApp terbuat)
    final view = View.of(context);
    final width = view.physicalSize.width / view.devicePixelRatio;
    
    if (width <= 360) {
      // Mengecilkan ukuran teks untuk HP layar kecil (iPhone SE, dll)
      return (width / 360.0).clamp(0.85, 1.0);
    } else if (width > 450) {
      // Membesarkan ukuran teks untuk tablet / layar lipat
      return (width / 450.0).clamp(1.0, 1.15);
    }
    // HP ukuran standar (360px - 450px) tetap menggunakan ukuran asli (1.0)
    return 1.0;
  }
}
