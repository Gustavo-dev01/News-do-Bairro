import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/state/app_state.dart';
import '../../../shared/widgets/app_cancel_button.dart';
import '../../../shared/widgets/local_image.dart';
import '../../../shared/widgets/mobile_container.dart';
import '../../../shared/widgets/location_picker_screen.dart';
import '../../../shared/services/location_service.dart';
import '../../../shared/services/media_picker_service.dart';
import '../../../shared/services/content_moderation_service.dart';
import 'package:latlong2/latlong.dart';

class CreateOccurrenceScreen extends StatefulWidget {
  final AppState appState;

  const CreateOccurrenceScreen({super.key, required this.appState});

  @override
  State<CreateOccurrenceScreen> createState() => _CreateOccurrenceScreenState();
}

class _CreateOccurrenceScreenState extends State<CreateOccurrenceScreen> {
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _addressController = TextEditingController();
  LatLng? _position;
  bool _locating = false;

  String _selectedCategory = 'Buraco no Asfalto';
  bool _isAnonymous = false;
  bool _isPublishing = false;
  final List<XFile> _selectedPhotos = [];

  final List<String> _categories = [
    'Buraco no Asfalto',
    'Iluminação Pública',
    'Entulho e Limpeza',
    'Vazamento de Água',
    'Sinalização Viária',
    'Praças e Parques',
  ];

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _useGpsLocation() async {
    setState(() => _locating = true);
    try {
      final pos = await LocationService.currentPosition();
      final address = await LocationService.addressFor(pos);
      if (!mounted) return;
      setState(() {
        _position = pos;
        _addressController.text = address;
      });
      _toast('Localização GPS capturada!', AppColors.success);
    } catch (e) {
      if (mounted) _toast(e.toString(), AppColors.error);
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  Future<void> _pickOnMap() async {
    final result = await Navigator.of(context).push<LocationResult>(
      PageRouteBuilder<LocationResult>(
        transitionDuration: const Duration(milliseconds: 240),
        reverseTransitionDuration: const Duration(milliseconds: 200),
        pageBuilder: (context, animation, secondaryAnimation) =>
            LocationPickerScreen(initial: _position),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
            reverseCurve: Curves.easeInCubic,
          );
          return FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0.06, 0),
                end: Offset.zero,
              ).animate(curved),
              child: child,
            ),
          );
        },
      ),
    );
    if (result != null && mounted) {
      setState(() {
        _position = result.position;
        _addressController.text = result.address;
      });
    }
  }

  void _toast(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: color, duration: const Duration(seconds: 2)),
    );
  }

  Future<void> _showPhotoSourceSheet() async {
    if (_selectedPhotos.length >= 3) {
      _toast('Limite máximo de 3 fotos atingido.', AppColors.error);
      return;
    }

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFFCBD5E1),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Adicionar foto',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Escolha de onde deseja enviar a imagem:',
                  style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 12),
                ListTile(
                  leading: const Icon(Icons.photo_camera_outlined, color: AppColors.primary),
                  title: const Text('Câmera', style: TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: const Text('Tirar uma foto agora'),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    _pickPhoto(ImageSource.camera);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.photo_library_outlined, color: AppColors.primary),
                  title: const Text('Galeria de Fotos', style: TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: const Text('Selecionar foto do dispositivo'),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    _pickPhoto(ImageSource.gallery);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _pickPhoto(ImageSource source) async {
    final picked = await MediaPickerService.pickPhoto(context, source: source);
    if (picked != null && mounted) {
      setState(() => _selectedPhotos.add(picked));
      _toast('Foto adicionada! Total: ${_selectedPhotos.length}', AppColors.success);
    }
  }

  void _publish() {
    final title = _titleController.text.trim();
    final description = _descriptionController.text.trim();

    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor, informe o título da ocorrência.'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    final moderation = ContentModerationService.validateFields({
      'Título': title,
      'Descrição': description,
      'Endereço': _addressController.text.trim(),
    });
    if (moderation.isBlocked) {
      _toast(moderation.reason!, AppColors.error);
      return;
    }

    setState(() => _isPublishing = true);

    Future.delayed(const Duration(milliseconds: 900), () {
      if (!mounted) return;
      widget.appState.createOccurrence(
        title: title,
        description: description.isEmpty ? 'Sem descrição complementar.' : description,
        category: _selectedCategory,
        address: _addressController.text.trim().isEmpty ? 'Endereço não especificado' : _addressController.text.trim(),
        isAnonymous: _isAnonymous,
        photoCount: _selectedPhotos.length,
        latitude: _position?.latitude,
        longitude: _position?.longitude,
      );

      setState(() => _isPublishing = false);
      context.go('/sucesso-envio');
    });
  }

  @override
  Widget build(BuildContext context) {
    return MobileContainer(
      maxWidth: 780,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          scrolledUnderElevation: 1,
          automaticallyImplyLeading: false,
          centerTitle: true,
          title: const FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              'Nova Ocorrência',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.primary),
            ),
          ),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Selector Post Type
              Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.outline),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.pin_drop, size: 16, color: Colors.white),
                            SizedBox(width: 6),
                            Text(
                              'Problema no Mapa',
                              style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Expanded(
                      child: InkWell(
                        onTap: () => context.pushReplacement('/criar-aviso'),
                        borderRadius: BorderRadius.circular(8),
                        child: const Padding(
                          padding: EdgeInsets.symmetric(vertical: 8),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.article_outlined, size: 16, color: AppColors.textSecondary),
                              SizedBox(width: 6),
                              Text(
                                'Somente Texto / Aviso',
                                style: TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),

              // Photos section
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.outline),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Fotos do Local',
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                        ),
                        Text(
                          '${_selectedPhotos.length}/3 selecionada(s)',
                          style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        // Add photo button
                        InkWell(
                          onTap: _showPhotoSourceSheet,
                          borderRadius: BorderRadius.circular(10),
                          child: Container(
                            width: 76,
                            height: 76,
                            decoration: BoxDecoration(
                              color: AppColors.surfaceVariant,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: AppColors.outline, style: BorderStyle.solid),
                            ),
                            child: const Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.add_a_photo, color: AppColors.primary, size: 22),
                                SizedBox(height: 4),
                                Text('Adicionar', style: TextStyle(fontSize: 10, color: AppColors.primary, fontWeight: FontWeight.w600)),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(width: 12),

                        // Preview thumbnails
                        ...List.generate(_selectedPhotos.length, (i) => Padding(
                          padding: const EdgeInsets.only(right: 10),
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Container(
                                width: 76,
                                height: 76,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE2E8F0),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: AppColors.outline),
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(9),
                                  child: LocalImage(
                                    _selectedPhotos[i].path,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, _, _) => const Icon(
                                      Icons.image,
                                      color: Color(0xFF64748B),
                                      size: 28,
                                    ),
                                  ),
                                ),
                              ),
                              Positioned(
                                top: -6,
                                right: -6,
                                child: GestureDetector(
                                  onTap: () => setState(() => _selectedPhotos.removeAt(i)),
                                  child: Container(
                                    width: 20,
                                    height: 20,
                                    decoration: const BoxDecoration(
                                      color: AppColors.error,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(Icons.close, size: 12, color: Colors.white),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),

              // Category Selector
              const Text(
                'Categoria da Ocorrência',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _categories.map((cat) {
                  final isSelected = _selectedCategory == cat;
                  return ChoiceChip(
                    label: Text(cat),
                    selected: isSelected,
                    onSelected: (val) => setState(() => _selectedCategory = cat),
                    selectedColor: AppColors.primary,
                    backgroundColor: Colors.white,
                    labelStyle: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: isSelected ? Colors.white : AppColors.textPrimary,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                      side: BorderSide(color: isSelected ? AppColors.primary : AppColors.outline),
                    ),
                  );
                }).toList(),
              ),

              const SizedBox(height: 18),

              // Title input
              const Text(
                'Título do Relato',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _titleController,
                decoration: const InputDecoration(
                  hintText: 'Ex: Cratera perigosa no asfalto em frente à padaria',
                  hintStyle: TextStyle(fontSize: 13),
                ),
              ),

              const SizedBox(height: 16),

              // Description input
              const Text(
                'Descrição Detalhada',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _descriptionController,
                maxLines: 3,
                decoration: const InputDecoration(
                  hintText: 'Explique a gravidade do problema, risco para pedestres ou motoristas...',
                  hintStyle: TextStyle(fontSize: 13),
                ),
              ),

              const SizedBox(height: 16),

              // Address input with GPS button
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Localização',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                  ),
                  TextButton.icon(
                    onPressed: _locating ? null : _useGpsLocation,
                    icon: const Icon(Icons.my_location, size: 14, color: AppColors.primary),
                    label: Text(
                      _locating ? 'Buscando...' : 'Usar GPS atual',
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.primary),
                    ),
                  ),
                ],
              ),
              TextField(
                controller: _addressController,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.pin_drop, color: AppColors.secondary),
                  hintText: 'Endereço com rua e número de referência',
                  hintStyle: TextStyle(fontSize: 13),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                height: 44,
                child: OutlinedButton.icon(
                  onPressed: _pickOnMap,
                  icon: const Icon(Icons.map_outlined, size: 18),
                  label: Text(
                    _position == null ? 'Escolher no mapa' : 'Ajustar local no mapa',
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    side: const BorderSide(color: AppColors.primary),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
              if (_position != null)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    'Coordenadas: ${LocationService.coordsLabel(_position!)}',
                    style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                  ),
                ),

              const SizedBox(height: 18),

              // Anonymous toggle
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.outline),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceVariant,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.visibility_off, color: AppColors.textSecondary, size: 20),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Publicar anonimamente',
                            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                          ),
                          Text(
                            'Seu nome será ocultado no feed público da comunidade.',
                            style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    Switch(
                      value: _isAnonymous,
                      activeThumbColor: AppColors.secondary,
                      onChanged: (val) => setState(() => _isAnonymous = val),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),
            ],
          ),
        ),
        bottomNavigationBar: SafeArea(
          child: Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: AppColors.outline)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Botão Principal Publicar Ocorrência (48px de altura, cor Laranja #E63946)
                SizedBox(
                  height: 48,
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _isPublishing ? null : _publish,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.secondary,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    icon: _isPublishing
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          )
                        : const Icon(Icons.send_rounded, size: 18),
                    label: Text(
                      _isPublishing ? 'Publicando Ocorrência...' : 'Publicar Ocorrência',
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                // Botão Cancelar visível e suave abaixo do botão de publicar
                SizedBox(
                  height: 48,
                  width: double.infinity,
                  child: AppCancelButton(
                    onPressed: () {
                      if (context.canPop()) {
                        context.pop();
                      } else {
                        context.go('/ocorrencias');
                      }
                    },
                    label: 'Cancelar',
                    height: 48,
                    borderRadius: 12,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    backgroundColor: const Color(0xFFF1F5F9),
                    borderColor: const Color(0xFF94A3B8),
                    textColor: const Color(0xFF1E293B),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
