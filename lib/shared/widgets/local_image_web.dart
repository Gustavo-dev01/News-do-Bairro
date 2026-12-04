import 'package:flutter/widgets.dart';

// Na web não há sistema de arquivos: o caminho é um endereço blob: válido
// enquanto a página estiver aberta.
bool localImageExists(String path) => true;

Widget buildLocalImage(
  String path, {
  required BoxFit fit,
  double? width,
  double? height,
  int? cacheWidth,
  ImageErrorWidgetBuilder? errorBuilder,
}) =>
    Image.network(
      path,
      fit: fit,
      width: width,
      height: height,
      cacheWidth: cacheWidth,
      errorBuilder: errorBuilder,
    );
