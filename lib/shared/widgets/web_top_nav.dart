import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/state/app_state.dart';
import '../../core/theme/app_theme.dart';

/// Barra de navegação superior exibida no layout web/desktop.
class WebTopNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onSelectBranch;
  final AppState appState;

  const WebTopNav({
    super.key,
    required this.currentIndex,
    required this.onSelectBranch,
    required this.appState,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      child: Container(
        height: 64,
        width: double.infinity,
        decoration: const BoxDecoration(
          border: Border(
            bottom: BorderSide(color: AppColors.outline, width: 1),
          ),
        ),
        alignment: Alignment.center,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              children: [
                InkWell(
                  onTap: () => onSelectBranch(0),
                  borderRadius: BorderRadius.circular(10),
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(9),
                          ),
                          child: const Icon(
                            Icons.location_city_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Text(
                          'News do Bairro',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                            letterSpacing: -0.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 24),
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _TopNavItem(
                          icon: Icons.campaign_outlined,
                          selectedIcon: Icons.campaign_rounded,
                          label: 'Relatos',
                          isSelected: currentIndex == 0,
                          onTap: () => onSelectBranch(0),
                        ),
                        const SizedBox(width: 6),
                        _TopNavItem(
                          icon: Icons.map_outlined,
                          selectedIcon: Icons.map_rounded,
                          label: 'Mapa',
                          isSelected: currentIndex == 1,
                          onTap: () => onSelectBranch(1),
                        ),
                        const SizedBox(width: 6),
                        _TopNavItem(
                          icon: Icons.how_to_vote_outlined,
                          selectedIcon: Icons.how_to_vote_rounded,
                          label: 'Enquetes',
                          isSelected: currentIndex == 2,
                          onTap: () => onSelectBranch(2),
                        ),
                        const SizedBox(width: 6),
                        _TopNavItem(
                          icon: Icons.emergency_outlined,
                          selectedIcon: Icons.emergency_rounded,
                          label: 'Úteis',
                          isSelected: currentIndex == 3,
                          selectedColor: AppColors.secondary,
                          onTap: () => onSelectBranch(3),
                        ),
                        const SizedBox(width: 6),
                        _TopNavItem(
                          icon: Icons.person_outline_rounded,
                          selectedIcon: Icons.person_rounded,
                          label: 'Perfil',
                          isSelected: currentIndex == 4,
                          onTap: () => onSelectBranch(4),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                ListenableBuilder(
                  listenable: appState,
                  builder: (context, _) {
                    final unread = appState.unreadNotificationCount;
                    return Stack(
                      clipBehavior: Clip.none,
                      children: [
                        IconButton(
                          tooltip: 'Notificações',
                          icon: const Icon(
                            Icons.notifications_outlined,
                            color: AppColors.textPrimary,
                          ),
                          onPressed: () => context.push('/notificacoes'),
                        ),
                        if (unread > 0)
                          Positioned(
                            top: 6,
                            right: 6,
                            child: IgnorePointer(
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 5,
                                  vertical: 1,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.secondary,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                constraints: const BoxConstraints(
                                  minWidth: 16,
                                  minHeight: 16,
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  unread > 9 ? '9+' : '$unread',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TopNavItem extends StatelessWidget {
  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final Color? selectedColor;

  const _TopNavItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.selectedColor,
  });

  @override
  Widget build(BuildContext context) {
    final activeColor = selectedColor ?? AppColors.primary;
    final color = isSelected ? activeColor : AppColors.textSecondary;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? activeColor.withValues(alpha: 0.10)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isSelected ? selectedIcon : icon,
              size: 19,
              color: color,
            ),
            const SizedBox(width: 7),
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
