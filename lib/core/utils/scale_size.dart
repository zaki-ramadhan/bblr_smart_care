import 'package:flutter/material.dart';

abstract final class ScaleSize {
  static double textScaleFactor(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final double val = width / 390.0;
    return val.clamp(0.82, 1.20);
  }
}
