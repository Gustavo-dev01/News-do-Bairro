import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/state/app_state.dart';
import '../../../shared/services/content_moderation_service.dart';
import '../../../shared/widgets/app_cancel_button.dart';
import '../../../shared/widgets/mobile_container.dart';

class CreateAnnouncementScreen extends StatefulWidget {
  final AppState appState;

  const CreateAnnouncementScreen({super.key, required this.appState});

  @override
  State<CreateAnnouncementScreen> createState() => _CreateAnnouncementScreenState();
}

class _CreateAnnouncementScreenState extends State<CreateAnnouncementScreen> {
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  String _selectedCategory = 'Geral / Aviso';
  bool _isUrgent = false;
  bool _isPublishing = false;

  final List<String> _categories = [
    'Geral / Aviso',
    'Cachorro Perdido / Pets',
    'Reunião de Moradores',
    'Segurança / Alerta',
    'Doações & Trocas',
    'Feira Comunitária',
  ];

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  void _publish() {
    final title = _titleController.text.trim();
    final content = _contentController.text.trim();

    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor, digite o título do comunicado.'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    final moderation = ContentModerationService.validateFields({
      'Título': title,
      'Conteúdo': content,
    });
    if (moderation.isBlocked) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(moderation.reason!),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    setState(() => _isPublishing = true);

    Future.delayed(const Duration(milliseconds: 800), () {
      if (!mounted) return;
      widget.appState.createAnnouncement(
        title: _isUrgent ? 'URGENTE: $title' : title,
        content: content.isEmpty ? 'Aviso comunitário aos vizinhos.' : content,
        category: _selectedCategory,
      );

      setState(() => _isPublishing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Comunicado publicado com sucesso no mural do bairro!'),
          backgroundColor: AppColors.success,
        ),
      );
      context.go('/ocorrencias');
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.appState.user;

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
          title: const Column(
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  'Novo Comunicado',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.primary),
                ),
              ),
              Text(
                'Sem marcação no mapa',
                style: TextStyle(fontSize: 10, color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Author Identity Card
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
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.person, color: Colors.white, size: 24),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user.name,
                            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                          ),
                          Text(
                            'Publicando para: ${user.neighborhood}',
                            style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.badgeBlueBg,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
                        'Morador Verificado',
                        style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.badgeBlueText),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),

              // Categories
              const Text(
                'Tipo de Publicação',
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
                'Título do Comunicado',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _titleController,
                decoration: const InputDecoration(
                  hintText: 'Ex: Cãozinho vira-lata encontrado próximo à praça',
                  hintStyle: TextStyle(fontSize: 13),
                ),
              ),

              const SizedBox(height: 16),

              // Message content
              const Text(
                'Mensagem / Conteúdo',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _contentController,
                maxLines: 5,
                decoration: const InputDecoration(
                  hintText: 'Descreva os detalhes do comunicado para seus vizinhos...',
                  hintStyle: TextStyle(fontSize: 13),
                ),
              ),

              const SizedBox(height: 18),

              // Urgent toggle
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
                        color: const Color(0xFFFEE2E2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.campaign, color: AppColors.secondary, size: 20),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Alerta Urgente',
                            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                          ),
                          Text(
                            'Destaca a publicação no topo do mural comunitário.',
                            style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    Switch(
                      value: _isUrgent,
                      activeThumbColor: AppColors.secondary,
                      onChanged: (val) => setState(() => _isUrgent = val),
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
                // Botão Principal Publicar Comunicado (48px de altura, cor Laranja #E63946)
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
                      _isPublishing ? 'Publicando Comunicado...' : 'Publicar Comunicado',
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
