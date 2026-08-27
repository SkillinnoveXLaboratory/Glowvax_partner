import 'package:flutter/material.dart';

class Responsive {
  Responsive._();

  static double width(BuildContext context) => MediaQuery.sizeOf(context).width;

  static double horizontalPadding(BuildContext context) {
    final w = width(context);
    if (w >= 600) return 32;
    if (w >= 400) return 20;
    return 16;
  }

  static int gridCrossAxisCount(BuildContext context) => width(context) >= 600 ? 3 : 2;

  static double gridAspectRatio(BuildContext context) {
    return width(context) >= 400 ? 1.35 : 1.2;
  }
}
