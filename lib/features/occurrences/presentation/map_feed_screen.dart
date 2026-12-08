import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/state/app_state.dart';
import '../../../models/occurrence.dart';
import '../../../shared/widgets/app_bottom_nav.dart';
import '../../../shared/widgets/app_cancel_button.dart';
import '../../../shared/widgets/real_map_view.dart';
import '../../../shared/widgets/mobile_container.dart';

class MapFeedScreen extends StatefulWidget {
  final AppState appState;

  const MapFeedScreen({super.key, required this.appState});

  @override
  State<MapFeedScreen> createState() => _MapFeedScreenState();
}

class _MapFeedScreenState extends State<MapFeedScreen> {
  Occurrence? _selectedOccurrence;
  final TextEditingController _searchController = TextEditingController();
  double _radiusKm = 2.0;
  String _selectedCategoryFilter = 'Todos';

  @override
  void initState() {
    super.initState();
    // Pre-select first occurrence for initial preview
    if (widget.appState.occurrences.isNotEmpty) {
      _selectedOccurrence = widget.appState.occurrences.first;
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openFiltersSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.tune, color: AppColors.primary),
                      SizedBox(width: 8),
                      Text(
                        'Filtrar Marcadores do Mapa',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Text(
                'CATEGORIAS',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _buildFilterChip('Todos', setModalState),
                  _buildFilterChip('Buraco no Asfalto', setModalState),
                  _buildFilterChip('Iluminação Pública', setModalState),
                  _buildFilterChip('Entulho e Limpeza', setModalState),
                  _buildFilterChip('Vazamento de Água', setModalState),
                ],
              ),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'RAIO DE VISUALIZAÇÃO',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textSecondary),
                  ),
                  Text(
                    'Até ${_radiusKm.toInt()} km',
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.primary),
                  ),
                ],
              ),
              Slider(
                value: _radiusKm,
                min: 1.0,
                max: 10.0,
                divisions: 9,
                activeColor: AppColors.primary,
                onChanged: (val) {
                  setModalState(() => _radiusKm = val);
                  setState(() => _radiusKm = val);
                },
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: AppCancelButton(
                      onPressed: () {
                        setState(() {
                          _selectedCategoryFilter = 'Todos';
                          _radiusKm = 2.0;
                        });
                        Navigator.pop(ctx);
                      },
                      label: 'Limpar Filtros',
                      height: 42,
                      borderRadius: 10,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: () => Navigator.pop(ctx),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      child: const Text('Aplicar'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilterChip(String label, StateSetter setModalState) {
    final isSelected = _selectedCategoryFilter == label;
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (val) {
        setModalState(() => _selectedCategoryFilter = label);
        setState(() => _selectedCategoryFilter = label);
      },
      selectedColor: AppColors.primary,
      labelStyle: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: isSelected ? Colors.white : AppColors.textPrimary,
      ),
      backgroundColor: AppColors.surfaceVariant,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(color: isSelected ? AppColors.primary : AppColors.outline),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final query = _searchController.text.toLowerCase().trim();
    final occurrences = widget.appState.occurrences.where((o) {
      final matchesSearch = query.isEmpty ||
          o.title.toLowerCase().contains(query) ||
          o.address.toLowerCase().contains(query) ||
          o.category.toLowerCase().contains(query);
      final matchesCategory = _selectedCategoryFilter == 'Todos' ||
          o.category.toLowerCase().contains(_selectedCategoryFilter.toLowerCase());
      return matchesSearch && matchesCategory;
    }).toList();

    return MobileContainer(
      fullWidth: true,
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
                child: const Icon(Icons.location_on_rounded, color: Colors.white, size: 22),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Mapa do Bairro',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.primary),
                  ),
                  Text(
                    'Jardim das Flores • ${occurrences.length} alertas',
                    style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                  ),
                ],
              ),
            ],
          ),
          actions: [
            if (!isDesktopLayout(context)) ...[
              IconButton(
                icon: const Icon(Icons.notifications_outlined, color: AppColors.textPrimary),
                onPressed: () => context.push('/notificacoes'),
              ),
              const SizedBox(width: 8),
            ],
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(56),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
              child: Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 42,
                      child: TextField(
                        controller: _searchController,
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(
                          hintText: 'Buscar rua, praça ou problema...',
                          hintStyle: const TextStyle(fontSize: 13),
                          prefixIcon: const Icon(Icons.search, size: 20, color: AppColors.textSecondary),
                          contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 12),
                          filled: true,
                          fillColor: AppColors.background,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: const BorderSide(color: AppColors.outline),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: const BorderSide(color: AppColors.outline),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    height: 42,
                    width: 42,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceVariant,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.outline),
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.tune, color: AppColors.primary, size: 20),
                      onPressed: _openFiltersSheet,
                      tooltip: 'Filtrar mapa',
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        body: Stack(
          children: [
            // Interactive custom painted map
            RealMapView(
              occurrences: occurrences,
              selectedOccurrence: _selectedOccurrence,
              radiusKm: _radiusKm,
              onSelectOccurrence: (occ) {
                setState(() => _selectedOccurrence = occ);
              },
            ),

            // Top active filter indicator badge if filtered
            if (_selectedCategoryFilter != 'Todos')
              Positioned(
                top: 12,
                left: 16,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 4)],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _selectedCategoryFilter,
                        style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(width: 4),
                      GestureDetector(
                        onTap: () => setState(() => _selectedCategoryFilter = 'Todos'),
                        child: const Icon(Icons.close, size: 14, color: Colors.white),
                      ),
                    ],
                  ),
                ),
              ),

            // Floating Preview Card at Bottom
            if (_selectedOccurrence != null)
              Positioned(
                left: 16,
                right: 76, // Leave room for FAB
                bottom: 16,
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.outline),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 14,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: AppColors.surfaceVariant,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.outline),
                        ),
                        child: Icon(
                          _selectedOccurrence!.category.contains('Iluminação')
                              ? Icons.lightbulb
                              : _selectedOccurrence!.category.contains('Água')
                                  ? Icons.water_drop
                                  : Icons.warning_rounded,
                          color: AppColors.secondary,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: AppColors.badgeYellowBg,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    _selectedOccurrence!.status,
                                    style: const TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.badgeYellowText,
                                    ),
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () => setState(() => _selectedOccurrence = null),
                                  child: const Icon(Icons.close, size: 16, color: AppColors.textSecondary),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _selectedOccurrence!.title,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _selectedOccurrence!.address,
                              style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  '${_selectedOccurrence!.supportsCount} apoios',
                                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.primary),
                                ),
                                Row(
                                  children: [
                                    GestureDetector(
                                      onTap: () => context.push('/rota/${_selectedOccurrence!.id}'),
                                      child: const Row(
                                        children: [
                                          Icon(Icons.directions, size: 14, color: AppColors.primary),
                                          SizedBox(width: 2),
                                          Text(
                                            'Como Chegar',
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.primary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    GestureDetector(
                                      onTap: () => context.push('/ocorrencia/${_selectedOccurrence!.id}'),
                                      child: const Row(
                                        children: [
                                          Text(
                                            'Ver relato',
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.secondary,
                                            ),
                                          ),
                                          Icon(Icons.arrow_forward, size: 12, color: AppColors.secondary),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          heroTag: 'map_create_fab',
          onPressed: () => context.push('/criar-ocorrencia'),
          backgroundColor: AppColors.secondary,
          elevation: 4,
          shape: const CircleBorder(),
          child: const Icon(Icons.add, color: Colors.white, size: 30),
        ),
        bottomNavigationBar: const AppBottomNav(currentIndex: 1),
      ),
    );
  }
}
