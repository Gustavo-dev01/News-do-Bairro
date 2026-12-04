import 'package:flutter/widgets.dart';

import 'local_image_io.dart' if (dart.library.js_interop) 'local_image_web.dart' as impl;

/// Exibe uma imagem escolhida pelo usuário (câmera/galeria).
///
/// No celular o caminho é um arquivo local; na web é um endereço `blob:`
/// gerado pelo navegador. Este widget escolhe a forma correta em cada caso.
class LocalImage extends StatelessWidget {
  final String path;
  final BoxFit fit;
  final double? width;
  final double? height;
  final int? cacheWidth;
  final ImageErrorWidgetBuilder? errorBuilder;

  const LocalImage(
    this.path, {
    super.key,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.cacheWidth,
    this.errorBuilder,
  });

  /// Indica se a imagem ainda está disponível (arquivo existe no celular).
  static bool exists(String? path) => path != null && path.isNotEmpty && impl.localImageExists(path);

  @override
  Widget build(BuildContext context) => impl.buildLocalImage(
        path,
        fit: fit,
        width: width,
        height: height,
        cacheWidth: cacheWidth,
        errorBuilder: errorBuilder,
      );
}
