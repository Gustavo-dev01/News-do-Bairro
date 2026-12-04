import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../core/theme/app_theme.dart';

class MediaPickerService {
  static final ImagePicker _picker = ImagePicker();

  static Future<XFile?> pickPhoto(
    BuildContext context, {
    required ImageSource source,
  }) async {
    // Na web o próprio navegador pede a permissão (câmera/arquivos);
    // os pedidos nativos do Android/iOS não se aplicam.
    if (kIsWeb) return _pick(context, source);

    PermissionStatus status;
    if (source == ImageSource.camera) {
      status = await Permission.camera.request();
    } else {
      status = await Permission.photos.request();
      if (!status.isGranted && !status.isLimited && !status.isPermanentlyDenied) {
        final storageStatus = await Permission.storage.request();
        if (storageStatus.isGranted ||
            storageStatus.isLimited ||
            storageStatus.isPermanentlyDenied) {
          status = storageStatus;
        }
      }
    }

    if (!context.mounted) return null;

    if (status.isPermanentlyDenied) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            source == ImageSource.camera
                ? 'Permissão da câmera negada. Libere nas configurações do aparelho.'
                : 'Permissão de fotos negada. Libere nas configurações do aparelho.',
          ),
          backgroundColor: AppColors.error,
          action: const SnackBarAction(
            label: 'Abrir ajustes',
            textColor: Colors.white,
            onPressed: openAppSettings,
          ),
        ),
      );
      return null;
    }

    if (!status.isGranted && !status.isLimited) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            source == ImageSource.camera
                ? 'É necessário permitir o uso da câmera para tirar foto.'
                : 'É necessário permitir o acesso às fotos do dispositivo.',
          ),
          backgroundColor: AppColors.error,
        ),
      );
      return null;
    }

    return _pick(context, source);
  }

  static Future<XFile?> _pick(BuildContext context, ImageSource source) async {
    try {
      return await _picker.pickImage(
        source: source,
        imageQuality: 80,
        maxWidth: 1600,
      );
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Não foi possível abrir ${source == ImageSource.camera ? 'a câmera' : 'a galeria'}.',
            ),
            backgroundColor: AppColors.error,
          ),
        );
      }
      return null;
    }
  }
}
