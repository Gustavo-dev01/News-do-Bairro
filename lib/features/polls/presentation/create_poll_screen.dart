import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/state/app_state.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/services/content_moderation_service.dart';
import '../../../shared/widgets/app_cancel_button.dart';
import '../../../shared/widgets/mobile_container.dart';

class CreatePollScreen extends StatefulWidget {
  final AppState appState;

  const CreatePollScreen({super.key, required this.appState});

  @override
  State<CreatePollScreen> createState() => _CreatePollScreenState();
}

class _CreatePollScreenState extends State<CreatePollScreen> {
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final List<TextEditingController> _optionControllers = [
    TextEditingController(),
    TextEditingController(),
  ];

  String _selectedEntity = 'Comunidade do Bairro';
  String _selectedDeadline = 'Encerra em 5 dias';
  bool _isPublishing = false;

  static const _entities = [
    'Comunidade do Bairro',
    'Associação de Moradores',
    'Segurança & Trânsito',
    'Infraestrutura & Lazer',
  ];

  static const _deadlines = [
    'Encerra em 3 dias',
    'Encerra em 5 dias',
    'Encerra em 7 dias',
    'Encerra em 15 dias',
  ];

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    for (final c in _optionControllers) {
      c.dispose();
    }
    super.dispose();
  }

  void _addOption() {
    if (_optionControllers.length >= 5) return;
    setState(() => _optionControllers.add(TextEditingController()));
  }

  void _removeOption(int index) {
    if (_optionControllers.length <= 2) return;
    final c = _optionControllers.removeAt(index);
    c.dispose();
    setState(() {});
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: AppColors.error),
    );
  }

  void _publish() {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      _showError('Por favor, informe a pergunta da enquete.');
      return;
    }

    final options = _optionControllers
        .map((c) => c.text.trim())
        .where((t) => t.isNotEmpty)
        .toList();

    if (options.length < 2) {
      _showError('Informe pelo menos 2 opções de voto.');
      return;
    }

    final fieldsToCheck = <String, String>{
      'Pergunta': title,
      'Descrição': _descriptionController.text.trim(),
    };
    for (var i = 0; i < options.length; i++) {
      fieldsToCheck['Opção ${i + 1}'] = options[i];
    }
    final moderation = ContentModerationService.validateFields(fieldsToCheck);
    if (moderation.isBlocked) {
      _showError(moderation.reason!);
      return;
    }

    setState(() => _isPublishing = true);

    Future.delayed(const Duration(milliseconds: 600), () {
      if (!mounted) return;
      final desc = _descriptionController.text.trim();
      final messenger = ScaffoldMessenger.of(context);
      if (context.canPop()) {
        context.pop();
      } else {
        context.go('/enquetes');
      }
      widget.appState.createPoll(
        title: title,
        description: desc.isEmpty
            ? 'Enquete aberta por ${widget.appState.user.name} para decisão dos moradores.'
            : desc,
        entity: '$_selectedEntity • ${widget.appState.user.neighborhood}',
        deadline: _selectedDeadline,
        optionTitles: options,
      );
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Enquete publicada para votação do bairro!'),
          backgroundColor: AppColors.success,
        ),
      );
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
              'Nova Enquete',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.primary),
            ),
          ),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Pergunta da Enquete',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _titleController,
                decoration: const InputDecoration(
                  hintText: 'Ex: Qual horário prefere para a feira do bairro?',
                  hintStyle: TextStyle(fontSize: 13),
                  filled: true,
                  fillColor: Colors.white,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Contexto / Detalhes',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _descriptionController,
                maxLines: 3,
                decoration: const InputDecoration(
                  hintText: 'Explique o motivo da votação para ajudar os vizinhos a decidir...',
                  hintStyle: TextStyle(fontSize: 13),
                  filled: true,
                  fillColor: Colors.white,
                ),
              ),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Opções de Voto',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                  ),
                  if (_optionControllers.length < 5)
                    TextButton.icon(
                      onPressed: _addOption,
                      icon: const Icon(Icons.add_circle_outline, size: 16, color: AppColors.primary),
                      label: const Text(
                        'Adicionar opção',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.primary),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              for (int i = 0; i < _optionControllers.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _optionControllers[i],
                          decoration: InputDecoration(
                            hintText: 'Opção ${i + 1}',
                            hintStyle: const TextStyle(fontSize: 13),
                            prefixIcon: const Icon(Icons.radio_button_unchecked, size: 18, color: AppColors.textSecondary),
                            filled: true,
                            fillColor: Colors.white,
                          ),
                        ),
                      ),
                      if (_optionControllers.length > 2) ...[
                        const SizedBox(width: 6),
                        IconButton(
                          icon: const Icon(Icons.close, size: 18, color: AppColors.error),
                          onPressed: () => _removeOption(i),
                          tooltip: 'Remover opção',
                        ),
                      ],
                    ],
                  ),
                ),
              const SizedBox(height: 12),
              const Text(
                'Tema / Responsável',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _entities.map((e) {
                  final selected = _selectedEntity == e;
                  return ChoiceChip(
                    label: Text(e),
                    selected: selected,
                    onSelected: (_) => setState(() => _selectedEntity = e),
                    selectedColor: AppColors.primary,
                    backgroundColor: Colors.white,
                    labelStyle: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: selected ? Colors.white : AppColors.textPrimary,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                      side: BorderSide(color: selected ? AppColors.primary : AppColors.outline),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 18),
              const Text(
                'Prazo da Votação',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _deadlines.map((d) {
                  final selected = _selectedDeadline == d;
                  return ChoiceChip(
                    label: Text(d.replaceFirst('Encerra em ', '')),
                    selected: selected,
                    onSelected: (_) => setState(() => _selectedDeadline = d),
                    selectedColor: AppColors.primary,
                    backgroundColor: Colors.white,
                    labelStyle: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: selected ? Colors.white : AppColors.textPrimary,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                      side: BorderSide(color: selected ? AppColors.primary : AppColors.outline),
                    ),
                  );
                }).toList(),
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
                        : const Icon(Icons.how_to_vote_rounded, size: 18),
                    label: Text(
                      _isPublishing ? 'Publicando Enquete...' : 'Publicar Enquete',
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 48,
                  width: double.infinity,
                  child: AppCancelButton(
                    onPressed: () {
                      if (context.canPop()) {
                        context.pop();
                      } else {
                        context.go('/enquetes');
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
