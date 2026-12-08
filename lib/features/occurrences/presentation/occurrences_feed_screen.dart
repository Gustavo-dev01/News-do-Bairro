import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/state/app_state.dart';
import '../../../models/occurrence.dart';
import '../../../shared/widgets/app_bottom_nav.dart';
import '../../../shared/widgets/mobile_container.dart';

class OccurrencesFeedScreen extends StatefulWidget {
  final AppState appState;

  const OccurrencesFeedScreen({super.key, required this.appState});

  @override
  State<OccurrencesFeedScreen> createState() => _OccurrencesFeedScreenState();
}

class _OccurrencesFeedScreenState extends State<OccurrencesFeedScreen> {
  String _selectedTab = 'recentes'; // 'recentes', 'minhas', 'resolvidas'
  String _sortBy = 'recent'; // 'recent', 'supported'
  bool _isLoadingSkeleton = false;
  bool _showOfflineBanner = false;
  final Map<String, TextEditingController> _commentControllers = {};

  @override
  void initState() {
    super.initState();
    widget.appState.addListener(_onStateChanged);
  }

  @override
  void dispose() {
    widget.appState.removeListener(_onStateChanged);
    for (var c in _commentControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _onStateChanged() {
    if (mounted) setState(() {});
  }

  void _triggerSkeletonSimulation() {
    setState(() => _isLoadingSkeleton = true);
    Future.delayed(const Duration(milliseconds: 1200), () {
      if (mounted) setState(() => _isLoadingSkeleton = false);
    });
  }

  void _showDeleteConfirmation(Occurrence occ) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFFFEE2E2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.delete_forever, color: AppColors.error, size: 28),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'Apagar ocorrência?',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.primary),
              ),
            ),
          ],
        ),
        content: Text(
          'Deseja realmente apagar o relato "${occ.title}"? Ele sairá do mapa e do feed comunitário.',
          style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
        ),
        actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        actions: [
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 44,
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(ctx),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Color(0xFFCBD5E1), width: 1.4),
                      backgroundColor: const Color(0xFFF8FAFC),
                      foregroundColor: const Color(0xFF334155),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      elevation: 0,
                    ),
                    child: const Text(
                      'Não',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF334155),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: SizedBox(
                  height: 44,
                  child: FilledButton(
                    onPressed: () {
                      widget.appState.deleteOccurrence(occ.id);
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Ocorrência apagada com sucesso!'),
                          backgroundColor: AppColors.primary,
                        ),
                      );
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.error,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      elevation: 0,
                    ),
                    child: const Text(
                      'Sim',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showCreateFabOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'O que você deseja publicar?',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(ctx),
                ),
              ],
            ),
            const SizedBox(height: 14),
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEE2E2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.pin_drop, color: AppColors.secondary),
              ),
              title: const Text(
                'Reportar Problema no Mapa',
                style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.textPrimary),
              ),
              subtitle: const Text(
                'Buracos, lâmpadas apagadas, entulho ou vazamentos com foto e GPS.',
                style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
              ),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: const BorderSide(color: AppColors.outline),
              ),
              onTap: () {
                Navigator.pop(ctx);
                context.push('/criar-ocorrencia');
              },
            ),
            const SizedBox(height: 10),
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFDBEAFE),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.article_rounded, color: AppColors.primary),
              ),
              title: const Text(
                'Publicar Comunicado ou Aviso',
                style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.textPrimary),
              ),
              subtitle: const Text(
                'Mensagem para o bairro: reuniões, pets perdidos ou feiras comunitárias.',
                style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
              ),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: const BorderSide(color: AppColors.outline),
              ),
              onTap: () {
                Navigator.pop(ctx);
                context.push('/criar-aviso');
              },
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    List<Occurrence> filteredList = List.from(widget.appState.occurrences);

    if (_selectedTab == 'minhas') {
      filteredList = filteredList.where((o) => o.authorName == widget.appState.user.name || o.authorName.contains('(Você)')).toList();
    } else if (_selectedTab == 'resolvidas') {
      filteredList = filteredList.where((o) => o.status == 'Resolvido').toList();
    }

    if (_sortBy == 'supported') {
      filteredList.sort((a, b) => b.supportsCount.compareTo(a.supportsCount));
    }

    return MobileContainer(
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          scrolledUnderElevation: 1,
          titleSpacing: 16,
          title: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.campaign_rounded, color: Colors.white, size: 22),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Relatos do Bairro',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      'Voz ativa da vizinhança',
                      style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            if (!isDesktopLayout(context)) ...[
              Stack(
                children: [
                  IconButton(
                    icon: const Icon(Icons.notifications_outlined, color: AppColors.textPrimary),
                    onPressed: () => context.push('/notificacoes'),
                  ),
                  if (widget.appState.unreadNotificationCount > 0)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        width: 9,
                        height: 9,
                        decoration: const BoxDecoration(
                          color: AppColors.secondary,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 8),
            ],
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(88),
            child: Column(
              children: [
                // Tabs Segmented
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceVariant,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.outline),
                  ),
                  child: Row(
                    children: [
                      _buildTabButton('recentes', 'Recentes (${widget.appState.occurrences.length})'),
                      _buildTabButton(
                        'minhas',
                        'Minhas (${widget.appState.occurrences.where((o) => o.authorName == widget.appState.user.name || o.authorName.contains('(Você)')).length})',
                      ),
                      _buildTabButton(
                        'resolvidas',
                        'Resolvidas (${widget.appState.occurrences.where((o) => o.status == 'Resolvido').length})',
                      ),
                    ],
                  ),
                ),

                // Sort row & simulate loading button
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      InkWell(
                        onTap: _triggerSkeletonSimulation,
                        borderRadius: BorderRadius.circular(6),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceVariant,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: AppColors.outline),
                          ),
                          child: const Row(
                            children: [
                              Icon(Icons.refresh, size: 13, color: AppColors.textSecondary),
                              SizedBox(width: 3),
                              Text(
                                'Atualizar',
                                style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerRight,
                          child: Container(
                            padding: const EdgeInsets.all(2),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceVariant,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              children: [
                                _buildSortChip('recent', 'Recentes'),
                                _buildSortChip('supported', 'Mais Apoiados'),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1, color: AppColors.outline),
              ],
            ),
          ),
        ),
        body: _isLoadingSkeleton
            ? _buildSkeletonList()
            : ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 82),
                itemCount: (_showOfflineBanner ? 1 : 0) + (filteredList.isEmpty ? 1 : filteredList.length),
                itemBuilder: (context, index) {
                  var currentIndex = index;
                  if (_showOfflineBanner) {
                    if (currentIndex == 0) {
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFEF3C7),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFFFCD34D)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.cloud_off, size: 18, color: AppColors.warning),
                            const SizedBox(width: 8),
                            const Expanded(
                              child: Text(
                                'Modo Offline: Novos relatos serão sincronizados quando houver rede.',
                                style: TextStyle(fontSize: 11, color: Color(0xFF78350F), fontWeight: FontWeight.w500),
                              ),
                            ),
                            IconButton(
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                              icon: const Icon(Icons.close, size: 16, color: Color(0xFF78350F)),
                              onPressed: () => setState(() => _showOfflineBanner = false),
                            ),
                          ],
                        ),
                      );
                    }
                    currentIndex--;
                  }

                  if (filteredList.isEmpty) {
                    return Container(
                      padding: const EdgeInsets.all(32),
                      alignment: Alignment.center,
                      child: Column(
                        children: [
                          const Icon(Icons.inbox_outlined, size: 48, color: AppColors.textSecondary),
                          const SizedBox(height: 12),
                          const Text(
                            'Nenhuma ocorrência nesta categoria.',
                            style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Seja o primeiro a relatar melhorias no seu bairro!',
                            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                          ),
                          const SizedBox(height: 16),
                          FilledButton.icon(
                            onPressed: () => context.push('/criar-ocorrencia'),
                            icon: const Icon(Icons.add, size: 18),
                            label: const Text('Nova Ocorrência'),
                          ),
                        ],
                      ),
                    );
                  }

                  return _buildOccurrenceCard(filteredList[currentIndex]);
                },
              ),
        floatingActionButton: FloatingActionButton(
          heroTag: 'feed_create_fab',
          onPressed: _showCreateFabOptions,
          backgroundColor: AppColors.secondary,
          elevation: 4,
          shape: const CircleBorder(),
          child: const Icon(Icons.add, color: Colors.white, size: 30),
        ),
        bottomNavigationBar: const AppBottomNav(currentIndex: 0),
      ),
    );
  }

  Widget _buildTabButton(String tabKey, String label) {
    final isSelected = _selectedTab == tabKey;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedTab = tabKey),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 6),
          decoration: BoxDecoration(
            color: isSelected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            boxShadow: isSelected
                ? const [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 4,
                      offset: Offset(0, 1),
                    )
                  ]
                : null,
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              color: isSelected ? AppColors.primary : AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSortChip(String sortKey, String label) {
    final isSelected = _sortBy == sortKey;
    return GestureDetector(
      onTap: () => setState(() => _sortBy = sortKey),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected ? AppColors.primary : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }

  Widget _buildOccurrenceCard(Occurrence occ) {
    Color badgeBg = AppColors.badgeYellowBg;
    Color badgeText = AppColors.badgeYellowText;

    if (occ.status == 'Em andamento') {
      badgeBg = AppColors.badgeBlueBg;
      badgeText = AppColors.badgeBlueText;
    } else if (occ.status == 'Resolvido' || occ.status == 'Publicado') {
      badgeBg = AppColors.badgeGreenBg;
      badgeText = AppColors.badgeGreenText;
    }

    final isMyReport = occ.authorName == widget.appState.user.name || occ.authorName.contains('(Você)');

    return GestureDetector(
      onTap: () => context.push('/ocorrencia/${occ.id}'),
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.outline),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Status badge & time
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                    decoration: BoxDecoration(
                      color: badgeBg,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      occ.status == 'Em análise' ? 'Em análise pela Prefeitura' : occ.status,
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: badgeText),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                Row(
                  children: [
                    Text(
                      occ.timeAgo,
                      style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                    ),
                    if (isMyReport) ...[
                      const SizedBox(width: 6),
                      IconButton(
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        icon: const Icon(Icons.delete_outline, size: 18, color: AppColors.error),
                        onPressed: () => _showDeleteConfirmation(occ),
                        tooltip: 'Excluir ocorrência',
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),

          // Illustrative image banner (if photos exist)
          if (occ.photoCount > 0)
            GestureDetector(
              onTap: () => context.push('/ocorrencia/${occ.id}'),
              child: Container(
                height: 160,
                width: double.infinity,
                margin: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.outline),
                ),
                child: Stack(
                  children: [
                    // Visual graphic representing the problem
                    Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            occ.category.contains('Iluminação')
                                ? Icons.lightbulb
                                : occ.category.contains('Água')
                                    ? Icons.water_drop
                                    : occ.category.contains('Entulho')
                                        ? Icons.delete_sweep
                                        : Icons.warning_amber_rounded,
                            size: 48,
                            color: AppColors.primary.withValues(alpha: 0.6),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            occ.category,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Photo count badge
                    Positioned(
                      top: 10,
                      right: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.7),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.photo_camera, size: 12, color: Colors.white),
                            const SizedBox(width: 4),
                            Text(
                              '${occ.photoCount} foto${occ.photoCount > 1 ? 's' : ''}',
                              style: const TextStyle(fontSize: 10, color: Colors.white, fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

          // Content info
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.pin_drop, size: 14, color: AppColors.secondary),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        '${occ.address} • ${occ.category}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                GestureDetector(
                  onTap: () => context.push('/ocorrencia/${occ.id}'),
                  child: Text(
                    occ.title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                      height: 1.25,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  occ.description,
                  style: const TextStyle(fontSize: 13, color: AppColors.textSecondary, height: 1.3),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),

          const Divider(height: 1, color: AppColors.outline),

          // Action bar (Apoiar, Comentar, Ver Detalhes / Rota)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Support button
                TextButton.icon(
                  onPressed: () => widget.appState.toggleSupport(occ.id),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  icon: Icon(
                    occ.isSupportedByMe ? Icons.favorite : Icons.favorite_border,
                    size: 16,
                    color: occ.isSupportedByMe ? AppColors.secondary : AppColors.textSecondary,
                  ),
                  label: Text(
                    '${occ.supportsCount}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: occ.isSupportedByMe ? AppColors.secondary : AppColors.textSecondary,
                    ),
                  ),
                ),

                // Comments count
                TextButton.icon(
                  onPressed: () => context.push('/ocorrencia/${occ.id}'),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  icon: const Icon(Icons.chat_bubble_outline, size: 15, color: AppColors.textSecondary),
                  label: Text(
                    '${occ.comments.length}',
                    style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                  ),
                ),

                // Button "Ver Detalhes"
                TextButton(
                  onPressed: () => context.push('/ocorrencia/${occ.id}'),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Row(
                    children: [
                      Text(
                        'Detalhes',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                      Icon(Icons.chevron_right, size: 16, color: AppColors.primary),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      ),
    );
  }

  Widget _buildSkeletonList() {
    return ListView.builder(
      itemCount: 3,
      padding: const EdgeInsets.all(16),
      itemBuilder: (ctx, i) => Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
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
                Container(width: 90, height: 16, color: Colors.black12),
                Container(width: 50, height: 14, color: Colors.black12),
              ],
            ),
            const SizedBox(height: 12),
            Container(height: 120, width: double.infinity, color: Colors.black12),
            const SizedBox(height: 12),
            Container(width: 140, height: 14, color: Colors.black12),
            const SizedBox(height: 8),
            Container(width: double.infinity, height: 18, color: Colors.black12),
            const SizedBox(height: 6),
            Container(width: 220, height: 14, color: Colors.black12),
          ],
        ),
      ),
    );
  }
}
