import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/state/app_state.dart';
import '../../../shared/services/media_picker_service.dart';
import '../../../shared/widgets/app_cancel_button.dart';
import '../../../shared/widgets/local_image.dart';
import '../../../shared/widgets/mobile_container.dart';

class EditProfileScreen extends StatefulWidget {
  final AppState appState;

  const EditProfileScreen({super.key, required this.appState});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  late TextEditingController _streetController;

  late String _selectedNeighborhood;
  late bool _notifyUrgent;
  late bool _notifyPolls;
  late bool _notifyMyReports;
  String? _avatarPath;
  bool _isSaving = false;

  final List<String> _neighborhoodOptions = [
    'Jardim das Flores & Centro',
    'Vila Nova',
    'Parque dos Ipês',
    'Jardim Paulista',
    'Vila Mariana',
  ];

  @override
  void initState() {
    super.initState();
    final user = widget.appState.user;
    _nameController = TextEditingController(text: user.name);
    _emailController = TextEditingController(text: user.email);
    _phoneController = TextEditingController(text: user.phone);
    _streetController = TextEditingController(text: user.street);

    _selectedNeighborhood = _neighborhoodOptions.contains(user.neighborhood)
        ? user.neighborhood
        : _neighborhoodOptions.first;

    _notifyUrgent = user.notifyUrgent;
    _notifyPolls = user.notifyPolls;
    _notifyMyReports = user.notifyMyReports;
    _avatarPath = user.avatarPath;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _streetController.dispose();
    super.dispose();
  }

  Future<void> _pickAvatar() async {
    final picked = await MediaPickerService.pickPhoto(
      context,
      source: ImageSource.gallery,
    );
    if (picked == null || !mounted) return;
    setState(() => _avatarPath = picked.path);
    widget.appState.updateAvatar(picked.path);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Foto de perfil atualizada!'),
        backgroundColor: AppColors.success,
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _saveProfile() {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor, informe seu nome completo.'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    final email = _emailController.text.trim();
    String? problem;
    if (!AppState.isValidEmail(email)) {
      problem = 'Digite um e-mail válido.';
    } else if (email.toLowerCase() != widget.appState.user.email.toLowerCase() &&
        widget.appState.emailExists(email)) {
      problem = 'Este e-mail já está em uso por outra conta.';
    } else {
      final digits = _phoneController.text.replaceAll(RegExp(r'\D'), '');
      if (digits.isNotEmpty && (digits.length < 10 || digits.length > 11)) {
        problem = 'Digite um telefone com DDD válido.';
      }
    }
    if (problem != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(problem), backgroundColor: AppColors.error),
      );
      return;
    }

    setState(() => _isSaving = true);

    Future.delayed(const Duration(milliseconds: 600), () {
      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      if (context.canPop()) {
        context.pop();
      } else {
        context.go('/perfil');
      }
      widget.appState.updateProfile(
        name: name,
        email: _emailController.text.trim(),
        phone: _phoneController.text.trim(),
        neighborhood: _selectedNeighborhood,
        street: _streetController.text.trim(),
        notifyUrgent: _notifyUrgent,
        notifyPolls: _notifyPolls,
        notifyMyReports: _notifyMyReports,
        avatarPath: _avatarPath,
      );
      messenger.showSnackBar(
        const SnackBar(
          content: Row(
            children: [
              Icon(Icons.check_circle, color: Colors.white, size: 20),
              SizedBox(width: 8),
              Expanded(child: Text('Perfil atualizado com sucesso!')),
            ],
          ),
          backgroundColor: AppColors.success,
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return MobileContainer(
      maxWidth: 720,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          scrolledUnderElevation: 1,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: AppColors.primary),
            onPressed: () {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go('/perfil');
              }
            },
          ),
          centerTitle: true,
          title: const FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              'Editar Perfil',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
                letterSpacing: -0.2,
              ),
            ),
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          children: [
            // Avatar Change Section
            Center(
              child: Column(
                children: [
                  GestureDetector(
                    onTap: _pickAvatar,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Container(
                          width: 88,
                          height: 88,
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(22),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x1A1D3557),
                                blurRadius: 10,
                                offset: Offset(0, 4),
                              ),
                            ],
                          ),
                          child: LocalImage.exists(_avatarPath)
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(22),
                                  child: LocalImage(
                                    _avatarPath!,
                                    fit: BoxFit.cover,
                                    width: 88,
                                    height: 88,
                                  ),
                                )
                              : const Icon(Icons.person_rounded, color: Colors.white, size: 52),
                        ),
                        Positioned(
                          bottom: -4,
                          right: -4,
                          child: Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: AppColors.secondary,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2),
                              boxShadow: const [
                                BoxShadow(
                                  color: Colors.black26,
                                  blurRadius: 4,
                                  offset: Offset(0, 2),
                                ),
                              ],
                            ),
                            child: const Icon(Icons.photo_camera, size: 16, color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Toque na câmera para alterar foto',
                    style: TextStyle(
                      fontSize: 11.5,
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Personal Info Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.outline),
                boxShadow: const [
                  BoxShadow(color: Color(0x06000000), blurRadius: 6, offset: Offset(0, 2)),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Dados do Cidadão',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                      letterSpacing: -0.2,
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Nome Completo',
                    style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                  ),
                  const SizedBox(height: 5),
                  TextField(
                    controller: _nameController,
                    style: const TextStyle(fontSize: 13.5, color: AppColors.textPrimary),
                    decoration: const InputDecoration(
                      contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                      hintText: 'Digite seu nome completo',
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'E-mail Cadastrado',
                    style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                  ),
                  const SizedBox(height: 5),
                  TextField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    style: const TextStyle(fontSize: 13.5, color: AppColors.textPrimary),
                    decoration: const InputDecoration(
                      contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                      hintText: 'seu.email@exemplo.com',
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Telefone / WhatsApp (Para avisos de emergência)',
                    style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                  ),
                  const SizedBox(height: 5),
                  TextField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    style: const TextStyle(fontSize: 13.5, color: AppColors.textPrimary),
                    decoration: const InputDecoration(
                      contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                      hintText: '(11) 98765-4321',
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Location Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.outline),
                boxShadow: const [
                  BoxShadow(color: Color(0x06000000), blurRadius: 6, offset: Offset(0, 2)),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Bairro e Localidade Cadastrada',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                      letterSpacing: -0.2,
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Bairro Principal',
                    style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                  ),
                  const SizedBox(height: 5),
                  DropdownButtonFormField<String>(
                    initialValue: _selectedNeighborhood,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    ),
                    items: _neighborhoodOptions.map((bairro) {
                      return DropdownMenuItem<String>(
                        value: bairro,
                        child: Text(
                          bairro,
                          style: const TextStyle(fontSize: 13, color: AppColors.textPrimary),
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _selectedNeighborhood = val);
                    },
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Você receberá notificações e enquetes prioritárias deste bairro.',
                    style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Endereço Residencial (Rua e Número)',
                    style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                  ),
                  const SizedBox(height: 5),
                  TextField(
                    controller: _streetController,
                    style: const TextStyle(fontSize: 13.5, color: AppColors.textPrimary),
                    decoration: const InputDecoration(
                      contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                      hintText: 'Ex: Rua das Acácias, nº 240',
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Notification Toggles Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.outline),
                boxShadow: const [
                  BoxShadow(color: Color(0x06000000), blurRadius: 6, offset: Offset(0, 2)),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Privacidade e Notificações',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                      letterSpacing: -0.2,
                    ),
                  ),
                  const SizedBox(height: 10),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text(
                      'Alertas urgentes da Defesa Civil',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                    ),
                    subtitle: const Text(
                      'Notificações push de enchentes, temporais e emergências',
                      style: TextStyle(fontSize: 11, color: AppColors.textSecondary, height: 1.25),
                    ),
                    value: _notifyUrgent,
                    activeThumbColor: AppColors.secondary,
                    onChanged: (val) => setState(() => _notifyUrgent = val),
                  ),
                  const Divider(height: 1, color: AppColors.outline),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text(
                      'Novas Enquetes do Bairro',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                    ),
                    subtitle: const Text(
                      'Consultas públicas sobre melhorias locais e praças',
                      style: TextStyle(fontSize: 11, color: AppColors.textSecondary, height: 1.25),
                    ),
                    value: _notifyPolls,
                    activeThumbColor: AppColors.secondary,
                    onChanged: (val) => setState(() => _notifyPolls = val),
                  ),
                  const Divider(height: 1, color: AppColors.outline),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text(
                      'Minhas Ocorrências',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                    ),
                    subtitle: const Text(
                      'Avisos quando a prefeitura responder ou concluir seu relato',
                      style: TextStyle(fontSize: 11, color: AppColors.textSecondary, height: 1.25),
                    ),
                    value: _notifyMyReports,
                    activeThumbColor: AppColors.secondary,
                    onChanged: (val) => setState(() => _notifyMyReports = val),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // BOTÃO PRINCIPAL DE SALVAR PERFIL (48px de altura, cor primária #1D3557)
            SizedBox(
              height: 48,
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _isSaving ? null : _saveProfile,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  elevation: 1,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: _isSaving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : const Icon(Icons.check_circle_outline, size: 20),
                label: Text(
                  _isSaving ? 'Salvando Alterações...' : 'Salvar Alterações',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.2,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 10),

            // BOTÃO CANCELAR COM BORDA SUAVE E VISÍVEL NA BASE
            SizedBox(
              height: 48,
              width: double.infinity,
              child: AppCancelButton(
                onPressed: () {
                  if (context.canPop()) {
                    context.pop();
                  } else {
                    context.go('/perfil');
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

            const SizedBox(height: 28),
          ],
        ),
      ),
    );
  }
}
