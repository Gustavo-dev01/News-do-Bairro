import 'dart:io';

import 'package:flutter/widgets.dart';

bool localImageExists(String path) {
  try {
    return File(path).existsSync();
  } catch (_) {
    return false;
  }
}

Widget buildLocalImage(
  String path, {
  required BoxFit fit,
  double? width,
  double? height,
  int? cacheWidth,
  ImageErrorWidgetBuilder? errorBuilder,
}) =>
    Image.file(
      File(path),
      fit: fit,
      width: width,
      height: height,
      cacheWidth: cacheWidth,
      errorBuilder: errorBuilder,
    );
