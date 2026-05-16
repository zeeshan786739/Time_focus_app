import 'package:flutter/material.dart';

double contentMaxWidth(BuildContext context) {
  final w = MediaQuery.sizeOf(context).width;
  if (w > 1200) return 720;
  if (w > 800) return 640;
  return w;
}

EdgeInsets screenPadding(BuildContext context) {
  final w = MediaQuery.sizeOf(context).width;
  final h = MediaQuery.sizeOf(context).height;
  final base = w < 600 ? 20.0 : 28.0;
  return EdgeInsets.fromLTRB(base, h * 0.02 + 8, base, 24);
}

bool isWideLayout(BuildContext context) => MediaQuery.sizeOf(context).width >= 900;
